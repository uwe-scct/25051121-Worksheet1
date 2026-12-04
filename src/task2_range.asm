%include "asm_io.inc"

%define ARR_LEN 100

segment .data
    start_prompt db "Enter start (1-100): ", 0
    end_prompt db "Enter end (1-100): ", 0
    err_range db "Error: invalid range (must satisfy 1 <= start <= end <= 100).", 10, 0
    range_sum_msg db "Range sum: ", 0

segment .bss
    arr resd ARR_LEN
    start_val resd 1
    end_val resd 1

segment .text
    global asm_main

asm_main:
    enter 0, 0
    pusha

    mov ecx, 0
.init_loop:
    cmp ecx, ARR_LEN
    jge .init_done
    mov eax, ecx
    inc eax
    mov [arr + ecx * 4], eax
    inc ecx
    jmp .init_loop

.init_done:
    mov eax, start_prompt
    call print_string
    call read_int
    mov [start_val], eax

    mov eax, end_prompt
    call print_string
    call read_int
    mov [end_val], eax

    mov eax, [start_val]
    mov ebx, [end_val]

    cmp eax, 1
    jl .bad_range
    cmp ebx, ARR_LEN
    jg .bad_range
    cmp eax, ebx
    jg .bad_range

    dec eax
    dec ebx
    mov ecx, eax
    mov edx, 0

.sum_range_loop:
    cmp ecx, ebx
    jg .sum_range_done
    add edx, [arr + ecx * 4]
    inc ecx
    jmp .sum_range_loop

.sum_range_done:
    mov eax, range_sum_msg
    call print_string
    mov eax, edx
    call print_int
    call print_nl
    jmp .done

.bad_range:
    mov eax, err_range
    call print_string

.done:
    popa
    mov eax, 0
    leave
    ret