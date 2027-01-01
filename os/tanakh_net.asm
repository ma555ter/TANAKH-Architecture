; tanakh_net.asm
; TANAKH OS — Network Stack (x86-64, NASM, macOS)
; Bus: 3 cycles, 24 bits, 8 signals
; Packet: S (source), P (type), O (data)

; ============================================================
; Constants
; ============================================================
%define NET_BUF_SIZE    256
%define NET_PKT_SIZE    3
%define NET_MAX_PKTS    16

; Packet types
%define PKT_DATA        0x01
%define PKT_ACK         0x02
%define PKT_SYN         0x03
%define PKT_FIN         0x04
%define PKT_ERROR       0xFF

; Bus states
%define BUS_IDLE        0
%define BUS_T0          1
%define BUS_T1          2
%define BUS_T2          3
%define BUS_ACK         4

; ============================================================
; Data
; ============================================================
section .data

    ; Network buffer: 16 packets x 3 bytes
    net_buf:        times NET_MAX_PKTS*NET_PKT_SIZE db 0
    net_count:      dq 0

    ; Current packet
    pkt_S:          db 0
    pkt_P:          db 0
    pkt_O:          db 0

    ; Bus state
    net_bus_state:      db BUS_IDLE
    net_bus_addr:       dq 0
    net_bus_data:       dq 0

    ; Counters
    tx_count:       dq 0
    rx_count:       dq 0
    net_error_count:    dq 0

; ============================================================
; Text
; ============================================================
section .text

; ============================================================
; net_init: initialize network stack
; ============================================================
net_init:
    mov qword [rel net_count], 0
    mov qword [rel tx_count], 0
    mov qword [rel rx_count], 0
    mov qword [rel net_error_count], 0
    mov byte [rel net_bus_state], BUS_IDLE
    ret

; ============================================================
; net_send: send packet (S, P, O)
; Input: al = S, ah = P, dl = O
; Output: rax = 0 (success) or -1 (error)
; ============================================================
net_send:
    ; Store packet
    mov [rel pkt_S], al
    mov [rel pkt_P], ah
    mov [rel pkt_O], dl

    ; Check buffer space
    mov rax, [rel net_count]
    cmp rax, NET_MAX_PKTS
    jge .error

    ; Write to buffer
    lea rbx, [rel net_buf]
    imul rax, rax, NET_PKT_SIZE
    add rbx, rax
    mov al, [rel pkt_S]
    mov [rbx], al
    mov al, [rel pkt_P]
    mov [rbx + 1], al
    mov al, [rel pkt_O]
    mov [rbx + 2], al

    ; Increment count
    inc qword [rel net_count]
    inc qword [rel tx_count]

    ; Bus transfer (3 cycles)
    call net_bus_transfer

    xor rax, rax
    ret

.error:
    inc qword [rel net_error_count]
    mov rax, -1
    ret

; ============================================================
; net_recv: receive packet
; Output: al = S, ah = P, dl = O
;         rax = 0 (success) or -1 (empty)
; ============================================================
net_recv:
    mov rax, [rel net_count]
    test rax, rax
    jz .empty

    ; Read from buffer
    lea rbx, [rel net_buf]
    mov al, [rbx]
    mov ah, [rbx + 1]
    mov dl, [rbx + 2]

    ; Shift buffer
    mov rcx, [rel net_count]
    dec rcx
    mov [rel net_count], rcx

    ; Increment rx count
    inc qword [rel rx_count]

    xor rax, rax
    ret

.empty:
    mov rax, -1
    ret

; ============================================================
; net_bus_transfer: 3-cycle bus transfer
; ============================================================
net_bus_transfer:
    ; T0: S[7:0]
    mov byte [rel net_bus_state], BUS_T0
    mov al, [rel pkt_S]
    mov [rel net_bus_data], al

    ; T1: P[7:0]
    mov byte [rel net_bus_state], BUS_T1
    mov al, [rel pkt_P]
    mov [rel net_bus_data], al

    ; T2: O[7:0]
    mov byte [rel net_bus_state], BUS_T2
    mov al, [rel pkt_O]
    mov [rel net_bus_data], al

    ; T3: ACK
    mov byte [rel net_bus_state], BUS_ACK

    ; Return to IDLE
    mov byte [rel net_bus_state], BUS_IDLE
    ret

; ============================================================
; net_stats: print statistics (simplified)
; ============================================================
net_stats:
    ; Just return counts in registers
    mov rax, [rel tx_count]
    mov rbx, [rel rx_count]
    mov rcx, [rel net_error_count]
    ret

; ============================================================
; net_loopback: send and receive in loopback
; ============================================================
net_loopback:
    ; Send packet
    mov al, 0x01
    mov ah, PKT_DATA
    mov dl, 0x42
    call net_send

    ; Receive packet
    call net_recv

    ret