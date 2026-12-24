# SPDX-License-Identifier: MIT
#
# Build fallback for environments without SCons/Clang.
# Defaults match the grandpplte layout; override on the command line:
#   make AARCH32_BASE=0x40008000 AARCH64_BASE=0x40100000

AARCH32_BASE ?= 0x40004000
AARCH64_BASE ?= 0x40008000
CROSS_COMPILE ?= arm-linux-gnueabihf-
CC := $(CROSS_COMPILE)gcc
LD := $(CROSS_COMPILE)ld
OBJCOPY := $(CROSS_COMPILE)objcopy
PYTHON ?= python3

CFLAGS = -marm -mcpu=cortex-a53 -nostdlib -ffreestanding -fno-pic -fno-pie \
	-DAARCH64_BASE=$(AARCH64_BASE)
LDFLAGS = -nostdlib -Ttext=$(AARCH32_BASE) --build-id=none

all: bootshim

main.o: main.S
	$(CC) $(CFLAGS) -c -o $@ $<

bootshim.elf: main.o
	$(LD) $(LDFLAGS) -o $@ $<

bootshim.bin: bootshim.elf
	$(OBJCOPY) -O binary $< $@

bootshim: bootshim.bin
	$(PYTHON) -c 'import sys; data = open(sys.argv[1], "rb").read(); pad = int(sys.argv[3], 0) - int(sys.argv[2], 0) - len(data); sys.exit("distance between aarch32 and aarch64 bases too small") if pad < 0 else None; open(sys.argv[4], "wb").write(data + b"\0" * pad)' $< $(AARCH32_BASE) $(AARCH64_BASE) $@

clean:
	rm -f main.o bootshim.elf bootshim.bin bootshim

.PHONY: all clean
