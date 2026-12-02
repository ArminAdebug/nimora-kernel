qemu run command: qemu-system-i386 -drive format=raw,file=build\os.img,if=floppy
make vdi virtual box: VBoxManage convertfromraw "build\os.img" "build\os.vdi" --format VDI
