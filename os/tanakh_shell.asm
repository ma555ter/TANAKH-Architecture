; tanakh_shell.asm
; TANAKH OS — Shell (x86-64, NASM, macOS)
; Commands: help, read, write, inc, reify, invert, stats, exit

; ============================================================
; Constants
; ============================================================
%define CMD_BUF_SIZE    64
%define CMD_MAX_LEN     63

; macOS syscalls
%define SYS_READ        0x2000003
%define SYS_WRITE       0x2000004
%define SYS_EXIT        0x2000001

; ============================================================
; Data
; ============================================================
section .data

    ; Command buffer
    cmd_buf:        times CMD_BUF_SIZE db 0
    cmd_len:        dq 0

    ; Messages
    msg_prompt:     db "tanakh> ", 0
    msg_prompt_len: equ $ - msg_prompt

    msg_help:       db "Commands: help, read, write, inc, reify, invert, stats, exit", 10, 0
    msg_help_len:   equ $ - msg_help

    msg_unknown:    db "Unknown command", 10, 0
    msg_unknown_len: equ $ - msg_unknown

    msg_read:       db "READ: DR = memory[AR]", 10, 0
    msg_read_len:   equ $ - msg_read

    msg_write:      db "WRITE: memory[AR] = DR", 10, 0
    msg_write_len:  equ $ - msg_write

    msg_inc:        db "INC_AR: AR += 3", 10, 0
    msg_inc_len:    equ $ - msg_inc

    msg_reify:      db "REIFY: sector -> node L+1", 10, 0
    msg_reify_len:  equ $ - msg_reify

    msg_invert:     db "INVERT: !i", 10, 0
    msg_invert_len: equ $ - msg_invert

    msg_stats:      db "STATS: read/write/reify/irq/error", 10, 0
    msg_stats_len:  equ $ - msg_stats

    msg_bye:        db "Bye", 10, 0
    msg_bye_len:    equ $ - msg_bye

    ; Command names
    cmd_help:       db "help", 0
    cmd_read:       db "read", 0
    cmd_write:      db "write", 0
    cmd_inc:        db "inc", 0
    cmd_reify:      db "reify", 0
    cmd_invert:     db "invert", 0
    cmd_stats:      db "stats", 0
    cmd_exit:       db "exit", 0

; ============================================================
; Text
; ============================================================
section .text

; ============================================================
; shell_init: initialize shell
; ============================================================
shell_init:
    mov qword [rel cmd_len], 0
    ret

; ============================================================
; shell_loop: main loop
; ============================================================
shell_loop:
    ; Print prompt
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel msg_prompt]
    mov rdx, msg_prompt_len
    syscall

    ; Read command
    mov rax, SYS_READ
    mov rdi, 0
    lea rsi, [rel cmd_buf]
    mov rdx, CMD_MAX_LEN
    syscall

    ; Store length
    mov [rel cmd_len], rax

    ; Strip newline
    call strip_newline

    ; Parse and execute
    call execute_command

    ; Check exit
    call is_exit
    test rax, rax
    jnz .done

    jmp shell_loop

.done:
    ret

; ============================================================
; strip_newline: remove trailing newline
; ============================================================
strip_newline:
    mov rcx, [rel cmd_len]
    test rcx, rcx
    jz .done
    dec rcx
    lea rbx, [rel cmd_buf]
    cmp byte [rbx + rcx], 10
    jne .done
    mov byte [rbx + rcx], 0
    mov [rel cmd_len], rcx
.done:
    ret

; ============================================================
; execute_command: parse and execute
; ============================================================
execute_command:
    ; Compare with known commands
    lea rsi, [rel cmd_buf]

    ; help
    lea rdi, [rel cmd_help]
    call strcmp
    test rax, rax
    jz .do_help

    ; read
    lea rdi, [rel cmd_read]
    call strcmp
    test rax, rax
    jz .do_read

    ; write
    lea rdi, [rel cmd_write]
    call strcmp
    test rax, rax
    jz .do_write

    ; inc
    lea rdi, [rel cmd_inc]
    call strcmp
    test rax, rax
    jz .do_inc

    ; reify
    lea rdi, [rel cmd_reify]
    call strcmp
    test rax, rax
    jz .do_reify

    ; invert
    lea rdi, [rel cmd_invert]
    call strcmp
    test rax, rax
    jz .do_invert

    ; stats
    lea rdi, [rel cmd_stats]
    call strcmp
    test rax, rax
    jz .do_stats

    ; exit
    lea rdi, [rel cmd_exit]
    call strcmp
    test rax, rax
    jz .do_exit

    ; unknown
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel msg_unknown]
    mov rdx, msg_unknown_len
    syscall
    ret

.do_help:
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel msg_help]
    mov rdx, msg_help_len
    syscall
    ret

.do_read:
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel msg_read]
    mov rdx, msg_read_len
    syscall
    ret

.do_write:
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel msg_write]
    mov rdx, msg_write_len
    syscall
    ret

.do_inc:
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel msg_inc]
    mov rdx, msg_inc_len
    syscall
    ret

.do_reify:
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel msg_reify]
    mov rdx, msg_reify_len
    syscall
    ret

.do_invert:
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel msg_invert]
    mov rdx, msg_invert_len
    syscall
    ret

.do_stats:
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel msg_stats]
    mov rdx, msg_stats_len
    syscall
    ret

.do_exit:
    mov rax, SYS_WRITE
    mov rdi, 1
    lea rsi, [rel msg_bye]
    mov rdx, msg_bye_len
    syscall
    mov rax, SYS_EXIT
    xor rdi, rdi
    syscall

; ============================================================
; strcmp: compare two null-terminated strings
; Input: rsi = s1, rdi = s2
; Output: rax = 0 (equal), 1 (not equal)
; ============================================================
strcmp:
    xor rcx, rcx
.loop:
    mov al, [rsi + rcx]
    mov bl, [rdi + rcx]
    cmp al, bl
    jne .not_equal
    test al, al
    jz .equal
    inc rcx
    jmp .loop
.equal:
    xor rax, rax
    ret
.not_equal:
    mov rax, 1
    ret

; ============================================================
; is_exit: check if command is "exit"
; ============================================================
is_exit:
    lea rsi, [rel cmd_buf]
    lea rdi, [rel cmd_exit]
    call strcmp
    ret