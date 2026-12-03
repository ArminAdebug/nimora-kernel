%include "include\config.inc"

bits 32 ; protected mode 32 bits
org KERNEL_ADDR

start:
    mov ax, 0x10
    mov ds, ax
    mov es, ax

    mov edi, 0xB8000

.loop:

    call get_key

    mov ecx, [cursor]

    mov ah, [COLOR]

    mov word [edi + ecx * 2], ax


    add ecx, 1
    mov [cursor], ecx


    jmp .loop

; out key = ax
get_key:
    in al, 0x64

    test al, 1
    jz get_key

    test al, 0x20
    jnz get_key

    in al, 0x60
    test al, 0x80
    jnz get_key

    movzx ebx, al

    cmp ebx, 0x3F ; 0x3F: tables max address
    ja get_key

    movzx ax, byte [PS2_set1_table + ebx]

    ret

hang:
    hlt
    jmp hang

cursor dq 0

COLOR db 0x0F ; black background with white text



PS2_set1_table:
    db 0, 0, "1", "2", "3", "4", "5", "6"
    db "7", "8", "9", "0", "-", "=", 0, 0

    db "q", "w", "e", "r", "t", "y", "u", "i"
    db "o", "p", "[", "]", 0, 0, "a", "s"

    db "d", "f", "g", "h", "j", "k", "l", ";"
    db "'", "`", 0, "\", "z", "x", "c", "v"

    db "b", "n", "m", ",", ".", "/", 0, "*"
    db 0, " ", 0, 0, 0, 0, 0, 0


times 512 - ($ - $$) db 0
