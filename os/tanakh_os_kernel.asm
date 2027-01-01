; tanakh_os_kernel.asm
; TANAKH OS — Full Kernel (x86-64, NASM, macOS)
; Scheduler: 504 ticks, 8 tracks, pivots 0xE7/0x7E/0x99
; Memory: 768 bytes = 256 triads x 3 bytes
; ISA: 16 opcodes, registers PC, AR, DR, IR, FLAGS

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
    pc:             dq 0                ; PC (0..503)
    tick:           dq 0                ; current tick
    flags:          db 0                ; FLAGS (8 bits)
    ir:             db 0                ; IR (8 bits)
    opcode:         db 0                ; decoded opcode
    operand:        db 0                ; decoded operand

    ; Registers
    ar:             dq 0                ; AR (32-bit address)
    dr:             dq 0                ; DR (24-bit data)

    ; Memory: 768 bytes
    tanakh_seg:     times SECTOR_SIZE db 0

    ; Pivots
    pivot_e7:       db 0xE7
    pivot_7e:       db 0x7E
    pivot_99:       db 0x99

    ; Bus state
    bus_state:      db 0                ; 0=IDLE, 1=T0, 2=T1, 3=T2, 4=ACK
    bus_addr:       dq 0
    bus_data:       dq 0

    ; Counters
    read_count:     dq 0
    write_count:    dq 0
    reify_count:    dq 0
    irq_count:      dq 0
    error_count:    dq 0

    ; Exit code
    exit_code:      dq 0

; ============================================================
; BSS
; ============================================================
section .bss

    result:         resb 3
    stack:          resb 4096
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
    ; Initialize stack
    lea rsp, [rel stack_top]

    ; Initialize scheduler
    mov qword [rel pc], 0
    mov qword [rel tick], 0
    mov byte [rel flags], 0
    mov byte [rel ir], 0

    ; Initialize memory with test data
    call init_memory

    ; Run scheduler loop
    call scheduler_loop

    ; Exit
    mov rax, 0x2000001                  ; sys_exit
    mov rdi, [rel exit_code]
    syscall

; ============================================================
; init_memory: fill sector with test triads
; ============================================================
init_memory:
    lea rbx, [rel tanakh_seg]
    xor rcx, rcx
.init_loop:
    ; Triad i: S=i, P=i*2, O=i*3
    mov al, cl
    mov [rbx], al                       ; S
    mov al, cl
    shl al, 1
    mov [rbx + 1], al                   ; P
    mov al, cl
    imul eax, eax, 3
    mov [rbx + 2], al                   ; O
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
    ; Check pivots
    mov rax, [rel tick]
    cmp rax, PIVOT_E7
    je .pivot_e7
    cmp rax, PIVOT_7E
    je .pivot_7e
    cmp rax, PIVOT_99
    je .pivot_99

    ; Normal tick: fetch-decode-execute
    call fetch_decode_execute

    ; Increment tick
    inc qword [rel tick]
    mov rax, [rel tick]
    cmp rax, TICK_MAX
    jl .loop

    ret

.pivot_e7:
    ; IRQ0: context switch A -> B
    call irq_handler
    mov al, 0xE7
    mov [rel ir], al
    jmp .next_tick

.pivot_7e:
    ; IRQ1: context switch B -> C
    call irq_handler
    mov al, 0x7E
    mov [rel ir], al
    jmp .next_tick

.pivot_99:
    ; IRQ2: Mobius gluing, reset scheduler
    call irq_handler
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
; fetch_decode_execute: 1 tick
; ============================================================
fetch_decode_execute:
    ; Fetch: IR = memory[PC]
    lea rbx, [rel tanakh_seg]
    mov rax, [rel pc]
    mov cl, [rbx + rax]
    mov [rel ir], cl

    ; Decode: opcode = IR >> 4, operand = IR & 0x0F
    mov al, cl
    shr al, 4
    mov [rel opcode], al
    mov al, cl
    and al, 0x0F
    mov [rel operand], al

    ; Execute: dispatch by opcode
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
    ; READ: DR = memory[AR]
    lea rbx, [rel tanakh_seg]
    mov rax, [rel ar]
    mov cl, [rbx + rax]
    mov [rel dr], cl
    inc qword [rel read_count]
    ret

.op_write:
    ; WRITE: memory[AR] = DR
    lea rbx, [rel tanakh_seg]
    mov rax, [rel ar]
    mov cl, [rel dr]
    mov [rbx + rax], cl
    inc qword [rel write_count]
    ret

.op_inc_ar:
    ; INC_AR: AR += 3
    add qword [rel ar], TRIAD_SIZE
    ret

.op_jmp:
    ; JMP: PC = operand
    mov rax, [rel operand]
    mov [rel pc], rax
    ret

.op_irq:
    ; IRQ: raise interrupt
    call irq_handler
    inc qword [rel irq_count]
    ret

.op_reify:
    ; REIFY: sector -> node L+1
    call reify_sector
    inc qword [rel reify_count]
    ret

.op_invert:
    ; INVERT: !i
    xor byte [rel flags], 0x08          ; I flag
    ret

.op_halt:
    ; HALT: exit
    mov qword [rel exit_code], 0
    mov rax, 0x2000001
    xor rdi, rdi
    syscall

; ============================================================
; irq_handler: pivot interrupt
; ============================================================
irq_handler:
    ; Save context
    push rax
    push rbx
    push rcx
    push rdx

    ; Pivot handling: just increment IRQ count
    inc qword [rel irq_count]

    ; Restore context
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret

; ============================================================
; reify_sector: sector -> node L+1
; ============================================================
reify_sector:
    ; Compute node address: AR + 768
    mov rax, [rel ar]
    add rax, SECTOR_SIZE
    mov [rel ar], rax
    ret

; ============================================================
; bus_transfer: 3-cycle bus transfer
; ============================================================
bus_transfer:
    ; T0: S[7:0]
    mov byte [rel bus_state], 1
    mov al, [rel dr]
    mov [rel bus_data], al

    ; T1: P[7:0]
    mov byte [rel bus_state], 2
    mov al, [rel dr]
    shr al, 8
    mov [rel bus_data], al

    ; T2: O[7:0]
    mov byte [rel bus_state], 3
    mov al, [rel dr]
    shr al, 16
    mov [rel bus_data], al

    ; T3: ACK
    mov byte [rel bus_state], 4

    ; Return to IDLE
    mov byte [rel bus_state], 0
    ret