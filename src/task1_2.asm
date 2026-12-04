%include "asm_io.inc"

segment .data
    prompt1 db "Enter first integer: ", 0
    prompt2 db "Enter second integer: ", 0
    result_msg db "Sum: ", 0

segment .bss
    first_num resd 1
    second_num resd 1

segment .text
    global asm_main

asm_main:
    enter 0, 0
    pusha

    mov eax, prompt1
    call print_string
    call read_int
    mov [first_num], eax

    mov eax, prompt2
    call print_string
    call read_int
    mov [second_num], eax

    mov eax, [first_num]
    add eax, [second_num]

    mov ebx, eax
    mov eax, result_msg
    call print_string
    mov eax, ebx
    call print_int
    call print_nl

    popa
    mov eax, 0
    leave
    ret