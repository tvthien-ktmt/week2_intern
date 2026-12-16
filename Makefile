CROSS = riscv64-unknown-elf-
CC = $(CROSS)gcc
OBJDUMP = $(CROSS)objdump
SIZE = $(CROSS)size

COMMON_CFLAGS = -g3 -O0 -Wall -Wextra \
                -ffreestanding -fno-builtin \
                -fno-pic -fno-pie -fno-stack-protector \
                -fno-common -msmall-data-limit=0 \
                -mno-relax -mcmodel=medany

COMMON_LDFLAGS = -nostdlib \
                 -Wl,-T,linker.ld \
                 -Wl,--no-relax \
                 -Wl,--build-id=none

.PHONY: all rv32 rv64 disasm size clean

all: rv32 rv64

rv32: build/rv32i/demo.elf

rv64: build/rv64i/demo.elf

build/rv32i/demo.elf: src/start.S src/asm_add.S src/main.c linker.ld
	mkdir -p build/rv32i
	$(CC) $(COMMON_CFLAGS) -march=rv32i -mabi=ilp32 \
		$(COMMON_LDFLAGS) -Wl,-Map,build/rv32i/demo.map \
		src/start.S src/asm_add.S src/main.c -o $@

build/rv64i/demo.elf: src/start.S src/asm_add.S src/main.c linker.ld
	mkdir -p build/rv64i
	$(CC) $(COMMON_CFLAGS) -march=rv64i -mabi=lp64 \
		$(COMMON_LDFLAGS) -Wl,-Map,build/rv64i/demo.map \
		src/start.S src/asm_add.S src/main.c -o $@

build/rv32i/demo.dump: build/rv32i/demo.elf
	$(OBJDUMP) -d -S $< > $@

build/rv64i/demo.dump: build/rv64i/demo.elf
	$(OBJDUMP) -d -S $< > $@

disasm: build/rv32i/demo.dump build/rv64i/demo.dump

size: build/rv32i/demo.elf build/rv64i/demo.elf
	$(SIZE) build/rv32i/demo.elf build/rv64i/demo.elf

clean:
	rm -rf build/rv32i build/rv64i
