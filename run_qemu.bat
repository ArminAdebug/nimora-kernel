@echo off

qemu-system-i386 -m 256 -drive format=raw,file="debug\os.img",if=floppy -d guest_errors
