; tanakh_os_kernel.asm
; TANAKH OS — Extended Kernel (x86-64, NASM, macOS)
; Scheduler: 504 ticks, 8 tracks, pivots 0xE7/0x7E/0x99
; Memory: hierarchical L0-L3 (253^L nodes)
; Syscalls: 16 opcodes (ISA)
; Context switch: PC, AR, DR, FLAGS

; ============================================================
; Constants
; ============================================================
%define SECTOR_SIZE     768
%define TRIAD_SIZE      3
%define TRIAD_COUNT     256
%define TICK_MAX        504
%define PIVOT_E7        168
%define PIVOT_7E        336
%define PIVOT_99        504

; Hierarchy
%define L0_CAPACITY     253
%define L1_CAPACITY     64009
%define L2_CAPACITY     16194277
%define L3_CAPACITY     4097152081

; Opcodes
%define OP_NOP          0x0
%define OP_READ         0x1
%define OP_WRITE        0x2
%define OP_INC_AR       0x3
%define OP_JMP          0x4
%define OP_IRQ          0x5
%define OP_REIFY        0x6
%define OP_INVERT       0x7
%define OP_LOAD         0x8
%define OP_STORE        0x9
%define OP_CMP          0xA
%define OP_BRANCH       0xB
%define OP_SCAN         0xC
%define OP_HALT         0xD
%define OP_RESET        0xE
%define OP_DATA         0xF

; ============================================================
; Data
; ============================================================
section .data

    ; Scheduler
    pc:             dq 0
    tick:           dq 0
    flags:          db 0
    ir:             db 0
    opcode:         db 0
    operand:        db 0

    ; Registers
    ar:             dq 0
    dr:             dq 0

    ; Memory: L0 sector
    tanakh_seg:     times SECTOR_SIZE db 0

    ; Hierarchy: L1 table
    l1_sectors:     times 4*SECTOR_SIZE db 0
    l1_count:       dq 0

    ; Pivots
    pivot_e7:       db 0xE7
    pivot_7e:       db 0x7E
    pivot_99:       db 0x99

    ; Bus state
    bus_state:      db 0
    bus_addr:       dq 0
    bus_data:       dq 0

    ; Counters
    read_count:     dq 0
    write_count:    dq 0
    reify_count:    dq 0
    irq_count:      dq 0
    error_count:    dq 0
    context_switch_count: dq 0

    ; Context
    ctx_pc:         dq 0
    ctx_ar:         dq 0
    ctx_dr:         dq 0
    ctx_flags:      db 0

    ; Exit code
    exit_code:      dq 0

; ============================================================
; BSS
; ============================================================
section .bss

    result:         resb 3
    stack:          resb 8192
    stack_top:

; ============================================================
; Text
; ============================================================
section .text
    global _start

; ============================================================
; _start: entry point
; ============================================================
_start:
    lea rsp, [rel stack_top]

    mov qword [rel pc], 0
    mov qword [rel tick], 0
    mov byte [rel flags], 0
    mov byte [rel ir], 0

    call init_memory
    call scheduler_loop

    mov rax, 0x2000001
    mov rdi, [rel exit_code]
    syscall

; ============================================================
; init_memory: fill sector with test triads
; ============================================================
init_memory:
    lea rbx, [rel tanakh_seg]
    xor rcx, rcx
.init_loop:
    mov al, cl
    mov [rbx], al
    mov al, cl
    shl al, 1
    mov [rbx + 1], al
    mov al, cl
    imul eax, eax, 3
    mov [rbx + 2], al
    add rbx, TRIAD_SIZE
    inc rcx
    cmp rcx, TRIAD_COUNT
    jl .init_loop
    ret

; ============================================================
; scheduler_loop: 504 ticks
; ============================================================
scheduler_loop:
    mov qword [rel tick], 0
.loop:
    mov rax, [rel tick]
    cmp rax, PIVOT_E7
    je .pivot_e7
    cmp rax, PIVOT_7E
    je .pivot_7e
    cmp rax, PIVOT_99
    je .pivot_99

    call fetch_decode_execute

    inc qword [rel tick]
    mov rax, [rel tick]
    cmp rax, TICK_MAX
    jl .loop
    ret

.pivot_e7:
    call context_switch
    mov al, 0xE7
    mov [rel ir], al
    jmp .next_tick

.pivot_7e:
    call context_switch
    mov al, 0x7E
    mov [rel ir], al
    jmp .next_tick

.pivot_99:
    call context_switch
    mov al, 0x99
    mov [rel ir], al
    mov qword [rel tick], 0
    jmp .loop

.next_tick:
    inc qword [rel tick]
    mov rax, [rel tick]
    cmp rax, TICK_MAX
    jl .loop
    ret

; ============================================================
; context_switch: save/restore context
; ============================================================
context_switch:
    mov rax, [rel pc]
    mov [rel ctx_pc], rax
    mov rax, [rel ar]
    mov [rel ctx_ar], rax
    mov rax, [rel dr]
    mov [rel ctx_dr], rax
    mov al, [rel flags]
    mov [rel ctx_flags], al

    inc qword [rel context_switch_count]

    mov qword [rel pc], 0
    ret

; ============================================================
; fetch_decode_execute: 1 tick
; ============================================================
fetch_decode_execute:
    lea rbx, [rel tanakh_seg]
    mov rax, [rel pc]
    mov cl, [rbx + rax]
    mov [rel ir], cl

    mov al, cl
    shr al, 4
    mov [rel opcode], al
    mov al, cl
    and al, 0x0F
    mov [rel operand], al

    mov al, [rel opcode]
    cmp al, OP_NOP
    je .op_nop
    cmp al, OP_READ
    je .op_read
    cmp al, OP_WRITE
    je .op_write
    cmp al, OP_INC_AR
    je .op_inc_ar
    cmp al, OP_JMP
    je .op_jmp
    cmp al, OP_IRQ
    je .op_irq
    cmp al, OP_REIFY
    je .op_reify
    cmp al, OP_INVERT
    je .op_invert
    cmp al, OP_HALT
    je .op_halt
    jmp .op_nop

.op_nop:
    ret

.op_read:
    lea rbx, [rel tanakh_seg]
    mov rax, [rel ar]
    mov cl, [rbx + rax]
    mov [rel dr], cl
    inc qword [rel read_count]
    ret

.op_write:
    lea rbx, [rel tanakh_seg]
    mov rax, [rel ar]
    mov cl, [rel dr]
    mov [rbx + rax], cl
    inc qword [rel write_count]
    ret

.op_inc_ar:
    add qword [rel ar], TRIAD_SIZE
    ret

.op_jmp:
    mov rax, [rel operand]
    mov [rel pc], rax
    ret

.op_irq:
    call irq_handler
    inc qword [rel irq_count]
    ret

.op_reify:
    call reify_sector
    inc qword [rel reify_count]
    ret

.op_invert:
    xor byte [rel flags], 0x08
    ret

.op_halt:
    mov qword [rel exit_code], 0
    mov rax, 0x2000001
    xor rdi, rdi
    syscall

; ============================================================
; irq_handler
; ============================================================
irq_handler:
    push rax
    push rbx
    push rcx
    push rdx
    inc qword [rel irq_count]
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret

; ============================================================
; reify_sector
; ============================================================
reify_sector:
    mov rax, [rel ar]
    add rax, SECTOR_SIZE
    mov [rel ar], rax
    inc qword [rel l1_count]
    ret

; ============================================================
; bus_transfer
; ============================================================
bus_transfer:
    mov byte [rel bus_state], 1
    mov al, [rel dr]
    mov [rel bus_data], al

    mov byte [rel bus_state], 2
    mov al, [rel dr]
    shr al, 8
    mov [rel bus_data], al

    mov byte [rel bus_state], 3
    mov al, [rel dr]
    shr al, 16
    mov [rel bus_data], al

    mov byte [rel bus_state], 4
    mov byte [rel bus_state], 0
    ret

; ============================================================
; syscall_handler
; ============================================================
syscall_handler:
    mov al, [rel opcode]
    cmp al, OP_NOP
    je .sc_nop
    cmp al, OP_READ
    je .sc_read
    cmp al, OP_WRITE
    je .sc_write
    cmp al, OP_INC_AR
    je .sc_inc_ar
    cmp al, OP_JMP
    je .sc_jmp
    cmp al, OP_IRQ
    je .sc_irq
    cmp al, OP_REIFY
    je .sc_reify
    cmp al, OP_INVERT
    je .sc_invert
    cmp al, OP_HALT
    je .sc_halt
    ret

.sc_nop:
    ret
.sc_read:
    call fetch_decode_execute.op_read
    ret
.sc_write:
    call fetch_decode_execute.op_write
    ret
.sc_inc_ar:
    call fetch_decode_execute.op_inc_ar
    ret
.sc_jmp:
    call fetch_decode_execute.op_jmp
    ret
.sc_irq:
    call fetch_decode_execute.op_irq
    ret
.sc_reify:
    call fetch_decode_execute.op_reify
    ret
.sc_invert:
    call fetch_decode_execute.op_invert
    ret
.sc_halt:
    call fetch_decode_execute.op_halt
    ret
; ============================================================
; hierarchical_addr: L0 -> L3
; ============================================================
hierarchical_addr:
    xor rax, rax
    xor r8, r8
.hier_loop:
    cmp r8, rcx
    jge .hier_done
    imul rax, rax, 253
    mov r9, [rdx + r8*8]
    add rax, r9
    inc r8
    jmp .hier_loop
.hier_done:
    ret
; ============================================================
; Network stack (from tanakh_net.asm)
; ============================================================
%include "tanakh_net.asm"
; Shell
%include "tanakh_shell.asm"
