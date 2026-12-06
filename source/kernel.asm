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

    call write_key

    jmp .loop

%include "source\keyboard.asm"

; input = cursor : location, color : text and background color, ax : ascii key | escape sequense
write_key:

    mov si, ax
    mov ecx, [cursor]

    push ebx
    push edx
    push si

    mov ah, [COLOR]

    xor ebx, ebx

.check:

    ;lea edx, [jump_table+ebx*2]

    ;cmp si, [special_keys+ebx*2]
    ;je .found

    ;add ebx, 1

    ;cmp ebx, 5
    ;js .check

    test ax, ax
    jz write_key_done

    mov word [edi + ecx * 2], ax
    inc ecx

    jmp write_key_done

.found:
    jmp edx

KEY_BACKSPACE_case:
    sub ecx, 2

    mov word [edi + ecx * 2], ' '
    add ecx, 1

    jmp write_key_done

KEY_TAB_case:

    push edx

    xor edx, edx
    mov edx, TAB_SIZE

.loop:

    mov word [edi + ecx * 2], ' '
    inc ecx
    dec edx
    test edx, edx
    jnz .loop

    pop edx

    jmp write_key_done


KEY_ENTER_case:

    add ecx, 160 ; new line

    jmp write_key_done

KEY_ESCAPE_case:

    ;TODO: shutdown kernel by Escape

    jmp write_key_done

KEY_DEL_case:

    ;TODO: add delete and shift buffer back

    jmp write_key_done

write_key_done:
    pop ebx
    pop edx

    mov [cursor], ecx

    ret

special_keys:
    dd KEY_BACKSPACE, KEY_TAB, KEY_ENTER, KEY_ESCAPE, KEY_DEL

jump_table:
    dd KEY_BACKSPACE_case, KEY_TAB_case, KEY_ENTER_case, KEY_ESCAPE_case, KEY_DEL_case



cursor dd 0

COLOR db 0x0F ; black background with white text



times 512 - ($ - $$) db 0
