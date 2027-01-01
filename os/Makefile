# TANAKH OS Makefile
# macOS x86-64, NASM

NASM = nasm
LD = ld
SDK = $(shell xcrun --show-sdk-path)

TARGET = tanakh_os
ASM = tanakh_os_kernel.asm
OBJ = $(ASM:.asm=.o)

all: $(TARGET)

$(OBJ): $(ASM)
	$(NASM) -f macho64 $(ASM) -o $(OBJ)

$(TARGET): $(OBJ)
	$(LD) -macosx_version_min 11.0 -o $(TARGET) $(OBJ) -e _start -lSystem -syslibroot $(SDK)

clean:
	rm -f $(OBJ) $(TARGET)

run: $(TARGET)
	./$(TARGET)
	echo "exit code: $$?"

.PHONY: all clean run