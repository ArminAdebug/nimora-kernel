SHELL := cmd.exe
NASM = nasm
BUILD_DIR = debug

.PHONY: all

all: $(BUILD_DIR)/os.img

$(BUILD_DIR):
	mkdir $(BUILD_DIR)

$(BUILD_DIR)/boot.bin: boot.asm include/config.inc | $(BUILD_DIR)
	$(NASM) -f bin boot.asm -o $@

$(BUILD_DIR)/kernel.bin: source/kernel.asm include/config.inc | $(BUILD_DIR)
	$(NASM) -f bin -Iinclude/ -Isource/ source/kernel.asm -o $@

$(BUILD_DIR)/os.img: $(BUILD_DIR)/boot.bin $(BUILD_DIR)/kernel.bin
	copy /b debug\boot.bin+debug\kernel.bin debug\os.img
