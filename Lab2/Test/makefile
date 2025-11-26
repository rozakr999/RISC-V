CC = riscv32-unknown-elf-gcc
OBJDUMP = riscv32-unknown-elf-objdump
LD_SCRIPT = cse4372_riscv.ld
CFLAGS = -march=rv32i -mabi=ilp32 -nostdlib

TARGET = test
SRC = test.s

all: $(TARGET)

$(TARGET): $(SRC)
	$(CC) -o $(TARGET) $(SRC) $(CFLAGS) -T$(LD_SCRIPT)
	$(OBJDUMP) -dr $(TARGET)

clean:
	rm -f $(TARGET)