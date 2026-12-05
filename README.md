# UFCFWK-15-2 Operating Systems: Worksheet 1 (An Echo of Assembler) by Prachyo Priyodip (25051121)

## Overview

This repository contains 32-bit x86 NASM assembly programs developed and tested on the Linux server environment (`csctcloud.uwe.ac.uk`), linked against a C entry driver (`driver.c`) and the provided I/O routines in `asm_io.asm` and `asm_io.inc`. Rather than invoking raw Linux system calls directly, each assembly module exposes an `asm_main` function declared with the `cdecl` calling convention so `driver.c` can invoke it and return its exit status to the operating system.

The project is organized with source files under `src/`, automated build targets in a root-level `Makefile`, and technical documentation in this `README.md`.

<img width="844" height="541" alt="image" src="https://github.com/user-attachments/assets/c2b11382-9cef-4d01-aa65-b1ba98feaf43" />


---

## Task 1: Assembler Fundamentals and `asm_io` Integration

### Calling Convention and `asm_io` Mechanics

`driver.c` declares `asm_main` using `__attribute__((cdecl))` so that stack frame management and return registers match standard 32-bit x86 C conventions. Inside `asm_main`, `enter 0, 0` and `leave` establish and tear down the base pointer (`EBP`) stack frame, while `pusha` and `popa` preserve all general-purpose registers across execution before returning `0` in `EAX`.

The routines in `asm_io.asm` (`read_int`, `print_int`, `print_string`, `read_char`, and `print_nl`) wrap standard C library functions (`scanf`, `printf`, and `getchar`), passing and returning 32-bit values via `EAX`. Because `read_int` and `print_int` operate on 32-bit signed integers (`%i`), inputs or sums outside the range `-2,147,483,648` to `2,147,483,647` wrap around due to 32-bit two's complement overflow.

### `task1.asm` (Global Memory Addition)

Two 32-bit integers (`dd`) are defined in the initialized `.data` segment (`num1` and `num2`). At runtime, `num1` is loaded into `EAX`, `num2` is added directly from memory into `EAX`, and `print_int` prints the resulting sum from `EAX` followed by a newline via `print_nl`.

```asm
mov eax, [num1]
add eax, [num2]
call print_int
call print_nl
```

<img width="853" height="559" alt="image" src="https://github.com/user-attachments/assets/c9849842-9376-486c-a0d4-6d96b48510e8" />
<img width="626" height="38" alt="image" src="https://github.com/user-attachments/assets/59b5d876-2c21-4bf9-ac56-b42da1f50afb" />


### `task1_2.asm` (Interactive Integer Input and Addition)

`task1_2.asm` prompts the user for two integers using `print_string` and `read_int`, storing each 32-bit result in uninitialized `.bss` storage (`resd 1`). After summing both integers in `EAX`, the sum is temporarily saved in `EBX` so `EAX` can hold the address of the output prompt for `print_string`, before moving the sum back into `EAX` for `print_int`.

```asm
mov eax, [first_num]
add eax, [second_num]

mov ebx, eax
mov eax, result_msg
call print_string
mov eax, ebx
call print_int
call print_nl
```

<img width="821" height="575" alt="image" src="https://github.com/user-attachments/assets/a363c250-785f-4011-9988-6cca449e8631" />
<img width="653" height="135" alt="image" src="https://github.com/user-attachments/assets/1ec88b84-9635-4d43-9b58-623a49e1fdcd" />


---

## Task 2: Conditionals, Loops, and Arrays in Assembler

Control flow in x86 assembly is constructed from `cmp` instructions, which update processor status flags (`ZF`, `SF`, `OF`) without altering operands, paired with signed conditional jump instructions (`jle`, `jge`, `jl`, `jg`).

### `task2_welcome.asm` (Input Validation and Counted Loop)

This program reads a user's name character-by-character via `read_char` into a bounded `.bss` byte buffer (`resb`) terminated with a null byte (`0`) for `print_string`. Leading and trailing newline (`10`) and carriage-return (`13`) characters are skipped or flushed so the buffer captures only valid characters without overflowing its allocated capacity.

After reading the repeat count with `read_int`, the program enforces that the value is strictly greater than `50` and strictly less than `100`, branching to an error message if either condition fails. When valid, `ECX` controls the `loop` instruction while `push ecx` and `pop ecx` protect the loop counter across I/O calls.

```asm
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
```

<img width="862" height="580" alt="image" src="https://github.com/user-attachments/assets/a7b912a5-3012-4df0-872c-d03e5955c22e" />
<img width="695" height="180" alt="image" src="https://github.com/user-attachments/assets/f484932c-e5e2-492c-a9f2-971f66e6c647" />
<img width="662" height="139" alt="image" src="https://github.com/user-attachments/assets/54b9c0ba-8c88-4a57-b0af-5246b1eb89ba" />



```

### `task2_sum100.asm` (100-Element Array Initialization and Summation)

A 100-element 32-bit integer array is allocated in `.bss` (`arr resd 100`). Using `ECX` as the zero-based index register, the first loop populates each element with values `1` through `100` using scaled-index addressing (`[arr + ecx * 4]`, accounting for 4 bytes per `dd` integer). A second loop iterates across all 100 elements to accumulate the total (`5050`) in `EAX` before printing the result.

```asm
mov ecx, 0
mov eax, 0
.sum_loop:
    cmp ecx, ARR_LEN
    jge .sum_done
    add eax, [arr + ecx * 4]
    inc ecx
    jmp .sum_loop
```

<img width="866" height="653" alt="image" src="https://github.com/user-attachments/assets/5bd9fc37-aa0b-4730-9f7d-d66cbc9789f4" />
<img width="665" height="34" alt="image" src="https://github.com/user-attachments/assets/1ffe664d-c754-4c7e-8f23-ae05ea1c6454" />

```

### `task2_range.asm` (Sub-Range Validation and Partial Sum)

Extending the `1..100` array, `task2_range.asm` prompts for a start and end position and validates that `1 <= start <= end <= 100`. If the range is valid, both bounds are decremented (`dec`) from 1-based user positions into 0-based array indices, and the summation loop accumulates only the elements within that slice.

```asm
cmp eax, 1
jl .bad_range
cmp ebx, ARR_LEN
jg .bad_range
cmp eax, ebx
jg .bad_range
```

<img width="893" height="837" alt="image" src="https://github.com/user-attachments/assets/ce1b8956-3b8b-4c70-a613-846a5f6b756d" />
<img width="720" height="206" alt="image" src="https://github.com/user-attachments/assets/ec286840-030c-41b3-add3-67099f44a3a3" />



---

## Task 3: Automated Building with `make`

Building multiple 32-bit assembly executables manually requires assembling each `.asm` file into an ELF object file (`nasm -f elf`), compiling `driver.c` (`gcc -m32 -c`), and linking the resulting `.o` files (`gcc -m32`). The root `Makefile` automates this workflow through explicit targets, prerequisites, and recipes so `make` recompiles only files whose dependencies have changed.

```makefile
all: $(TARGETS)

$(SRCDIR)/%.o: $(SRCDIR)/%.asm $(SRCDIR)/asm_io.inc
	$(NASM) $(NASMFLAGS) -I$(SRCDIR)/ $< -o $@

clean:
	rm -f $(SRCDIR)/*.o $(TARGETS)
```

Running `make` executes the default `all` target to produce all task binaries in `src/`, whereas `make clean` deletes intermediate object files and compiled executables.

<img width="851" height="798" alt="image" src="https://github.com/user-attachments/assets/e8e39d37-18a3-468d-90df-d28033a83462" />
<img width="788" height="507" alt="image" src="https://github.com/user-attachments/assets/e35344e1-1c64-4788-935f-6cf6ded11652" />

```
