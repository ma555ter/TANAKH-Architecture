; tanakh_segment_macos.asm
; TANAKH Architecture — Minimal Segment (x86-64, NASM, macOS)
; Sector: 768 bytes = 256 triads x 3 bytes
; Addressing: Addr = base + 3*i
; Tombstone: C_i <- 0x000000

section .data
    tanakh_seg: times 768 db 0
    test_S: db 0x10
    test_P: db 0x20
    test_O: db 0x30

section .bss
    result: resb 3

section .text
    global _start

_start:
    ; WRITE triad 10
    lea rbx, [rel tanakh_seg]
    add rbx, 30
    mov al, [rel test_S]
    mov [rbx], al
    mov al, [rel test_P]
    mov [rbx + 1], al
    mov al, [rel test_O]
    mov [rbx + 2], al

    ; READ triad 10
    lea rbx, [rel tanakh_seg]
    add rbx, 30
    mov al, [rbx]
    mov [rel result], al
    mov al, [rbx + 1]
    mov [rel result + 1], al
    mov al, [rbx + 2]
    mov [rel result + 2], al

    ; TOMBSTONE
    lea rbx, [rel tanakh_seg]
    add rbx, 30
    mov byte [rbx], 0
    mov byte [rbx + 1], 0
    mov byte [rbx + 2], 0

    ; Exit (macOS syscall)
    mov rax, 0x2000001         ; sys_exit
    xor rdi, rdi
    syscall
