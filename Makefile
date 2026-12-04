NASM = nasm
NASMFLAGS = -f elf
CC = gcc
CFLAGS = -m32 -Wall -Wextra

SRCDIR = src
TARGETS = $(SRCDIR)/task1 $(SRCDIR)/task1_2 $(SRCDIR)/task2_welcome $(SRCDIR)/task2_sum100 $(SRCDIR)/task2_range
COMMON_OBJS = $(SRCDIR)/driver.o $(SRCDIR)/asm_io.o

.PHONY: all clean

all: $(TARGETS)

$(SRCDIR)/asm_io.o: $(SRCDIR)/asm_io.asm $(SRCDIR)/asm_io.inc
	$(NASM) $(NASMFLAGS) $< -o $@

$(SRCDIR)/driver.o: $(SRCDIR)/driver.c
	$(CC) $(CFLAGS) -c $< -o $@

$(SRCDIR)/%.o: $(SRCDIR)/%.asm $(SRCDIR)/asm_io.inc
	$(NASM) $(NASMFLAGS) -I$(SRCDIR)/ $< -o $@

$(SRCDIR)/task1: $(SRCDIR)/task1.o $(COMMON_OBJS)
	$(CC) $(CFLAGS) $^ -o $@

$(SRCDIR)/task1_2: $(SRCDIR)/task1_2.o $(COMMON_OBJS)
	$(CC) $(CFLAGS) $^ -o $@

$(SRCDIR)/task2_welcome: $(SRCDIR)/task2_welcome.o $(COMMON_OBJS)
	$(CC) $(CFLAGS) $^ -o $@

$(SRCDIR)/task2_sum100: $(SRCDIR)/task2_sum100.o $(COMMON_OBJS)
	$(CC) $(CFLAGS) $^ -o $@

$(SRCDIR)/task2_range: $(SRCDIR)/task2_range.o $(COMMON_OBJS)
	$(CC) $(CFLAGS) $^ -o $@

clean:
	rm -f $(SRCDIR)/*.o $(TARGETS)