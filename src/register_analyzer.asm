bits 64
default rel

section .data
    value_a           dq    100
    value_b           dq    250
    value_c           dq    500
    byte_data         db    0x3A
    word_data         dw    0x1234
    numbers           dq    10, 20, 30, 40, 50
    bit_a             db    0x3C
    bit_b             db    0x0F

section .bss
    initial_a         resq  1
    after_byte        resq  1
    original          resq  1
    after_al          resq  1
    after_ax          resq  1
    after_eax         resq  1
    direct_first      resq  1
    indirect_first    resq  1
    indexed_third     resq  1
    indexed_fourth    resq  1
    second            resq  1
    third             resq  1
    fifth             resq  1
    zero_result       resq  1
    borrow_result     resw  1
    overflow_result   resb  1
    and_result        resb  1
    or_result         resb  1
    xor_result        resb  1
    not_result        resb  1

section .text
global main

main:
    push rbp                        ; Save the caller's frame pointer.
    mov rbp, rsp
    push rbx                        ; Preserve RBX because main changes it.

    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov [initial_a], rax            ; Save 100 before writing to AL.

    mov al, [byte_data]             ; Replace only the low byte of RAX.
    mov dx, [word_data]             ; DX changes the low 16 bits of RDX.
    mov [after_byte], rax

    mov rax, 0x123456789ABCDEF0     ; Use the same initial pattern for all four register families.
    mov rbx, rax
    mov rcx, rax
    mov rdx, rax
    mov [original], rax

    mov al, 0x55                    ; Keep the upper 56 bits.
    mov bl, al
    mov cl, al
    mov dl, al
    mov [after_al], rax

    mov ax, 0x1122                  ; Replace the low word and keep the upper 48 bits.
    mov bx, ax
    mov cx, ax
    mov dx, ax
    mov [after_ax], rax

    mov eax, 0xAABBCCDD             ; A 32-bit write clears the upper 32 bits of RAX.
    mov ebx, eax
    mov ecx, eax
    mov edx, eax
    mov [after_eax], rax

    mov rbx, [value_b]
    mov rax, rbx                    ; Register source: copy the value held in RBX.
    mov rcx, 100                    ; Immediate source: the constant is part of the instruction.
    mov rdx, 0x1234

    mov rax, [numbers]              ; Read the first qword using the array label.
    mov [direct_first], rax

    lea rbx, [numbers]              ; LEA calculates the base address without reading an element.
    mov rax, [rbx]                  ; Read the first element through the pointer.
    mov [indirect_first], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8]          ; Each qword occupies 8 bytes. Index 2 gives offset 16.
    mov [indexed_third], rax

    mov rcx, 3
    mov rax, [rbx + rcx*8]          ; Index 3 gives offset 24.
    mov [indexed_fourth], rax

    mov rax, [rbx + 8]              ; A fixed displacement of 8 selects the second element.
    mov [second], rax

    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]      ; 1 * 8 + 8 = 16 bytes from the base.
    mov [third], rax

    mov rax, [rbx + rcx*8 + 24]     ; 1 * 8 + 24 = 32 bytes from the base.
    mov [fifth], rax

    mov rax, 25
    sub rax, 25                     ; Equal operands set ZF. Inspect flags at the next MOV.
    mov [zero_result], rax

    mov ax, 3
    sub ax, 5                       ; 16-bit borrow sets CF. Bit 15 of 0xFFFE sets SF.
    mov [borrow_result], ax

    mov al, 127
    add al, 1                       ; Signed byte overflow sets OF. Unsigned 128 fits.
    mov [overflow_result], al

    mov al, [bit_a]                 ; Reload A before each operation to keep the tests independent.
    and al, [bit_b]                 ; Keep bits set in both bytes.
    mov [and_result], al

    mov al, [bit_a]
    or al, [bit_b]                  ; Keep bits set in either byte.
    mov [or_result], al

    mov al, [bit_a]
    xor al, [bit_b]                 ; Keep bits that differ.
    mov [xor_result], al

    mov al, [bit_a]
    not al                          ; Invert all eight bits without changing flags.
    mov [not_result], al

    xor eax, eax                    ; Return zero after inspecting the saved results.
    pop rbx
    pop rbp
    ret
