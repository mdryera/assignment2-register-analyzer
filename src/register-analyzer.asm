bits 64
default rel

section .data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234
    numbers dq 10, 20, 30, 40, 50
    bit_a db 0x3C
    bit_b db 0x0F

section .bss
    initial_a   resq 1
    after_byte  resq 1
    original    resq 1
    after_al    resq 1
    after_ax    resq 1
    after_eax   resq 1
    direct_first    resq 1
    indirect_first  resq 1
    indexed_third   resq 1
    indexed_fourth  resq 1
    second          resq 1
    third           resq 1
    fifth           resq 1
    zero_result      resq 1
    borrow_result    resw 1
    overflow_result  resb 1
    and_result resb 1
    or_result  resb 1
    xor_result resb 1
    not_result resb 1    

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
    
    mov rbx, [value_b]
    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234

    mov rax, [numbers]
    mov [direct_first], rax

    lea rbx, [numbers]
    mov rax, [rbx]
    mov [indirect_first], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [indexed_third], rax

    mov rcx, 3
    mov rax, [rbx + rcx*8]
    mov [indexed_fourth], rax

    mov rax, [rbx + 8]
    mov [second], rax

    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]
    mov [third], rax

    mov rax, [rbx + rcx*8 + 24]
    mov [fifth], rax

    mov rax, 25
    sub rax, 25
    mov [zero_result], rax

    mov ax, 3
    sub ax, 5
    mov [borrow_result], ax

    mov al, 127
    add al, 1
    mov [overflow_result], al

    mov al, [bit_a]
    and al, [bit_b]
    mov [and_result], al

    mov al, [bit_a]
    or al, [bit_b]
    mov [or_result], al

    mov al, [bit_a]
    xor al, [bit_b]
    mov [xor_result], al

    mov al, [bit_a]
    not al
    mov [not_result], al

    xor eax, eax
    pop rbx
    pop rbp
    ret