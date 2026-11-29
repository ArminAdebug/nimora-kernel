; =============================================================================
; kernel.asm - first 32-bit kernel: clears the screen and prints "Hello, World!"
;
; boot.asm loads this file at 0x10000 and jumps to its first byte, so the
; entry point (kernel_main) must stay at the very top of the file.
;
; There is no operating system and no BIOS here, so there is no WriteFile or
; printf. The screen is "memory-mapped": the VGA card shows whatever bytes
; are stored at physical address 0xB8000, as 80 columns x 25 rows of cells.
; Each cell is 2 bytes:
;       byte 0 = ASCII code of the character
;       byte 1 = color (high 4 bits = background, low 4 bits = foreground)
; Printing = writing bytes to that memory.
; =============================================================================

%include "config.inc"

bits 32
org KERNEL_ADDR

VGA_TEXT_BASE   equ 0xB8000             ; start of VGA text-mode video memory
VGA_COLS        equ 80
VGA_ROWS        equ 25
BYTES_PER_ROW   equ VGA_COLS * 2        ; 2 bytes per cell

COLOR_NORMAL    equ 0x07                ; light gray on black
COLOR_TITLE     equ 0x1F                ; white on blue
COLOR_GREEN     equ 0x0A                ; light green on black

; -----------------------------------------------------------------------------
; Entry point
; -----------------------------------------------------------------------------
kernel_main:
    cld                                 ; string instructions (lodsb, stosw) go forward
    call clear_screen

    mov esi, msg_hello                  ; ESI = which string
    mov edi, VGA_TEXT_BASE + 0 * BYTES_PER_ROW  ; EDI = where: row 0, column 0
    mov ah, COLOR_TITLE                 ; AH = color
    call print_string

    mov esi, msg_mode
    mov edi, VGA_TEXT_BASE + 2 * BYTES_PER_ROW  ; row 2
    mov ah, COLOR_GREEN
    call print_string

    mov esi, msg_info
    mov edi, VGA_TEXT_BASE + 3 * BYTES_PER_ROW  ; row 3
    mov ah, COLOR_NORMAL
    call print_string

.hang:                                  ; nothing left to do: stop the CPU forever
    cli
    hlt
    jmp .hang

; -----------------------------------------------------------------------------
; clear_screen: fills the whole screen with spaces (light gray on black)
; -----------------------------------------------------------------------------
clear_screen:
    mov edi, VGA_TEXT_BASE
    mov ax, 0x0720                      ; AL = 0x20 (space), AH = 0x07 (color)
    mov ecx, VGA_COLS * VGA_ROWS        ; number of cells
    rep stosw                           ; [EDI] = AX, EDI += 2, repeated ECX times
    ret

; -----------------------------------------------------------------------------
; print_string: writes a zero-terminated string into video memory
;   in: ESI = address of the string
;       EDI = address of the first target cell in video memory
;       AH  = color attribute
; -----------------------------------------------------------------------------
print_string:
.next_char:
    lodsb                               ; AL = [ESI], ESI += 1
    test al, al                         ; terminating zero?
    jz .done
    stosw                               ; [EDI] = AX (AL = char, AH = color), EDI += 2
    jmp .next_char
.done:
    ret

; -----------------------------------------------------------------------------
; Data
; -----------------------------------------------------------------------------
msg_hello:  db "Hello, World!", 0
msg_mode:   db "My first kernel is running in 32-bit protected mode.", 0
msg_info:   db "This text was written straight into video memory at 0xB8000.", 0

; -----------------------------------------------------------------------------
; Padding: the file must be exactly KERNEL_SECTORS * 512 bytes, because
; boot.asm reads that many sectors. (Assembler error if the kernel grows
; beyond it: raise KERNEL_SECTORS in config.inc.)
; -----------------------------------------------------------------------------
times KERNEL_SECTORS * 512 - ($ - $$) db 0
