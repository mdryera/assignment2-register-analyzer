bits 64
default rel

section .data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

section .bss
    initial_a   resq 1
    after_byte  resq 1
    original    resq 1
    after_al    resq 1
    after_ax    resq 1
    after_eax   resq 1

section .text
global main

main:
    push rbp
    mov rbp, rsp
    push rbx

    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov [initial_a], rax

    mov al, [byte_data]
    mov dx, [word_data]
    mov [after_byte], rax

    mov rax, 0x123456789ABCDEF0
    mov rbx, rax
    mov rcx, rax
    mov rdx, rax
    mov [original], rax

    mov al, 0x55
    mov bl, al
    mov cl, al
    mov dl, al
    mov [after_al], rax

    mov ax, 0x1122
    mov bx, ax
    mov cx, ax
    mov dx, ax
    mov [after_ax], rax

    mov eax, 0xAABBCCDD
    mov ebx, eax
    mov ecx, eax
    mov edx, eax
    mov [after_eax], rax        

    xor eax, eax
    pop rbx
    pop rbp
    ret