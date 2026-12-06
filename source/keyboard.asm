;%define KEY_BACKSPACE  0x08
;%define KEY_TAB        0x09
;%define KEY_ENTER      0x0D
;%define KEY_ESCAPE     0x1B
;%define KEY_DEL        0x7F

%define KEY_BACKSPACE  0x41
%define KEY_TAB        0x42
%define KEY_ENTER      0x43
%define KEY_ESCAPE     0x44
%define KEY_DEL        0x45
;TODO: add arrows to move


%define TAB_SIZE 4

;TODO: add escape sequence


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

PS2_set1_table:
    db 0, KEY_ESCAPE, "1", "2", "3", "4", "5", "6"
    db "7", "8", "9", "0", "-", "=", KEY_BACKSPACE, KEY_TAB

    db "q", "w", "e", "r", "t", "y", "u", "i"
    db "o", "p", "[", "]", KEY_ENTER, 0, "a", "s"

    db "d", "f", "g", "h", "j", "k", "l", ";"
    db "'", "`", 0, "\", "z", "x", "c", "v"

    db "b", "n", "m", ",", ".", "/", 0, "*"
    db 0, " ", 0, 0, 0, 0, 0, 0
