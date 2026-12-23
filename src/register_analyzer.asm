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

    xor eax, eax
    pop rbx
    pop rbp
    ret