%include "asm_io.inc"

%define MAX_NAME 63

segment .data
    name_prompt db "Enter your name: ", 0
    count_prompt db "Enter how many times to print welcome (> 50 and < 100): ", 0
    err_msg db "Error: count must be greater than 50 and less than 100.", 10, 0
    hello_msg db "Welcome, ", 0

segment .bss
    user_name resb MAX_NAME + 1
    count_val resd 1

segment .text
    global asm_main

asm_main:
    enter 0, 0
    pusha

    mov eax, name_prompt
    call print_string

    mov edi, user_name
    mov ecx, MAX_NAME

.skip_leading_nl:
    call read_char
    cmp eax, 10
    je .skip_leading_nl
    cmp eax, 13
    je .skip_leading_nl
    cmp eax, -1
    je .done_name

.store_char:
    cmp eax, 10
    je .done_name
    cmp eax, 13
    je .next_char
    cmp eax, -1
    je .done_name
    mov [edi], al
    inc edi
    dec ecx
    jz .flush_rest

.next_char:
    call read_char
    jmp .store_char

.flush_rest:
    call read_char
    cmp eax, 10
    je .done_name
    cmp eax, -1
    je .done_name
    jmp .flush_rest

.done_name:
    mov byte [edi], 0

    mov eax, count_prompt
    call print_string
    call read_int
    mov [count_val], eax

    mov eax, [count_val]
    cmp eax, 50
    jle .invalid_count
    cmp eax, 100
    jge .invalid_count

    mov ecx, eax
.print_loop:
    push ecx
    mov eax, hello_msg
    call print_string
    mov eax, user_name
    call print_string
    call print_nl
    pop ecx
    loop .print_loop
    jmp .done

.invalid_count:
    mov eax, err_msg
    call print_string

.done:
    popa
    mov eax, 0
    leave
    ret