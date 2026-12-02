
bits 32
org 0x10000

start:
    mov ax, 0x10
    mov ds, ax
    mov es, ax

    mov edi, 0xB8000

    mov edx, 10

.loop:

    call get_key

    mov ecx, [cursor]

    mov word [edi + ecx * 2 + 0], 0x0F48
    mov word [edi + ecx * 2 + 2], 0x0F65
    mov word [edi + ecx * 2 + 4], 0x0F6C
    mov word [edi + ecx * 2 + 6], 0x0F6C
    mov word [edi + ecx * 2 + 8], 0x0F6F
    mov word [edi + ecx * 2 + 10], 0x0F21

    add ecx, 6
    mov [cursor], ecx

    dec edx
    test edx, edx
    jnz .loop

    jmp hang

; out key = eax
get_key:
    in al, 0x64
    test al, 1
    jz get_key

    test al, 0x20
    jnz get_key

    in al, 0x64
    movzx eax, al

    ret

hang:
    hlt
    jmp hang

cursor dq 0

times 512 - ($ - $$) db 0
