# UFCFWK-15-2 Operating Systems: Worksheet 1 (An Echo of Assembler)

## Overview

This repository contains 32-bit x86 NASM assembly programs developed and tested on the Linux server environment (`csctcloud.uwe.ac.uk`), linked against a C entry driver (`driver.c`) and the provided I/O routines in `asm_io.asm` and `asm_io.inc`. Rather than invoking raw Linux system calls directly, each assembly module exposes an `asm_main` function declared with the `cdecl` calling convention so `driver.c` can invoke it and return its exit status to the operating system.

The project is organized with source files under `src/`, automated build targets in a root-level `Makefile`, and technical documentation in this `README.md`.

### Screenshot: Repository Structure and Environment Setup
* **What to capture:** A screenshot of your terminal in the repository root (`ls -la` and `ls -la src/`) showing `README.md`, `Makefile`, `asm_io.inc`, `asm_io.asm`, `driver.c`, and all task `.asm` files.

```text
[INSERT SCREENSHOT HERE: Repository Structure and Environment Setup]
```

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

### Screenshot: Task 1 (`task1`) Execution
* **What to capture:** A screenshot showing the `.data` and `.text` sections of `task1.asm` alongside the terminal output of running `./src/task1`.

```text
[INSERT SCREENSHOT HERE: Task 1 Global Addition Output]
```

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

### Screenshot: Task 1.2 (`task1_2`) Execution and 32-Bit Limit Test
* **What to capture:** A screenshot of the input/addition logic in `task1_2.asm` and terminal runs showing both normal integer addition and boundary behavior near `2147483647`.

```text
[INSERT SCREENSHOT HERE: Task 1.2 Interactive Addition Output]
```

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

### Screenshot: Task 2 (`task2_welcome`) Validation and Loop Output
* **What to capture:** A screenshot showing the conditional jump block in `task2_welcome.asm` and terminal runs testing an invalid count (such as `50` or `100`) and a valid count (such as `52`).

```text
[INSERT SCREENSHOT HERE: Task 2 Welcome Validation and Loop Output]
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

### Screenshot: Task 2 (`task2_sum100`) Execution
* **What to capture:** A screenshot showing the scaled-index loop in `task2_sum100.asm` and the terminal output displaying `Sum of 1..100: 5050`.

```text
[INSERT SCREENSHOT HERE: Task 2 Sum 100 Output]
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

### Screenshot: Task 2 (`task2_range`) Valid and Invalid Range Tests
* **What to capture:** A screenshot showing the range validation instructions in `task2_range.asm` and terminal runs for both a valid range (for example `1` to `10` giving `55`) and an invalid range (for example `20` to `10`).

```text
[INSERT SCREENSHOT HERE: Task 2 Range Sum Output]
```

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

### Screenshot: `make` and `make clean` Execution
* **What to capture:** A screenshot showing the rules in `Makefile` alongside terminal output from running `make` and `make clean`.

```text
[INSERT SCREENSHOT HERE: Make Build and Clean Output]
```