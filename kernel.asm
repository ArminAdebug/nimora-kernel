
bits 16
org 0x0000

mov ax, 0xB800
mov es, ax

mov word [es:0], 0xF048
mov word [es:2], 0xF065
mov word [es:4], 0xF06C
mov word [es:6], 0xF06C
mov word [es:8], 0xF06F
mov word [es:10], 0xF02C

hang:
    hlt
    jmp hang



times 510 - ($ - $$) db 0
