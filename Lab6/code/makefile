PROGRAM = test
MEM = ram.mem
TEMP_MEM = temp.mem
CONVERT_SCRIPT = convert.py
ASSEMBLY = $(PROGRAM).s

CROSS_COMPILE = riscv32-unknown-elf-
GCC = $(CROSS_COMPILE)gcc
OBJCOPY = $(CROSS_COMPILE)objcopy

GCC_FLAGS = -march=rv32i -mabi=ilp32 -nostdlib -Tcse4372_riscv.ld
OBJCOPY_MEM_FLAGS = -O verilog

$(MEM): $(ASSEMBLY)
	$(GCC) $(GCC_FLAGS) -o $(PROGRAM) $(ASSEMBLY)
	$(OBJCOPY) $(OBJCOPY_MEM_FLAGS) $(PROGRAM) $(TEMP_MEM)
	python3 $(CONVERT_SCRIPT) $(TEMP_MEM) $(MEM)  # Run the conversion script
	rm -f $(PROGRAM) $(TEMP_MEM)

clean:
	rm -f $(MEM)
