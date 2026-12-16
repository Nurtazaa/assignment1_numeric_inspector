default rel

MULTIPLIER      equ 3

section .data
    byte_value      db 0x2A
    word_value      dw 0x1234
    dword_value     dd 0x12345678
    qword_value     dq 0x1122334455667788
    first_number    dq 125
    second_number   dq 8
    signed_number   dq -37

section .bss
    byte_copy           resq 1
    word_copy           resq 1
    dword_copy          resq 1
    qword_copy          resq 1
    first_copy          resq 1
    second_copy         resq 1

    sum_result          resq 1
    difference_result   resq 1
    product_result      resq 1
    quotient_result     resq 1
    remainder_result    resq 1
    signed_result       resq 1
    scaled_result       resq 1

section .text
global main

main:
    movzx   rax, byte [byte_value]      ; fill the remaining bytes of RAX with zeros
    movzx   rcx, word [word_value]
    mov     edx, dword [dword_value]    ; upper half of RDX becomes zero
    mov     r8,  qword [qword_value]
    mov     r9,  qword [first_number]
    mov     r10, qword [second_number]

    mov     [byte_copy],   rax          ; save copies to memory
    mov     [word_copy],   rcx
    mov     [dword_copy],  rdx
    mov     [qword_copy],  r8
    mov     [first_copy],  r9
    mov     [second_copy], r10

arithmetic:
    mov     rax, r9
    add     rax, r10                    ; 125 + 8 = 133
    mov     [sum_result], rax           ; save the answer to memory

    mov     rax, r9
    sub     rax, r10                    ; 125 - 8 = 117
    mov     [difference_result], rax

    mov     rax, r9
    imul    rax, r10                    ; 125 * 8 = 1000
    mov     [product_result], rax

    mov     rax, r9
    xor     edx, edx                    ; clear RDX so no old value is left
    div     r10                         ; RAX = 15, remainder RDX = 5
    mov     [quotient_result], rax
    mov     [remainder_result], rdx

    mov     r11, [signed_number]
    add     r11, r10                    ; -37 + 8 = -29
    mov     [signed_result], r11

    imul    rcx, r9, MULTIPLIER         ; 125 * 3 = 375
    mov     [scaled_result], rcx

finish:
    xor     eax, eax
    ret
