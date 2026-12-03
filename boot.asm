; =============================================================================
; boot.asm - stage 1 bootloader (exactly 512 bytes: the "boot sector")
;
; The BIOS reads sector 1 of the disk into memory at 0x0000:0x7C00 and jumps
; there, but only if the last two bytes of that sector are 0x55 0xAA.
;
; What this file does:
;   1. sets up the segment registers and a stack
;   2. loads the kernel (disk sectors 2..17) into memory at 0x10000
;   3. enables the A20 line (so memory above 1 MB can be used later)
;   4. switches the CPU from 16-bit real mode to 32-bit protected mode
;   5. jumps to the kernel
; =============================================================================

bits 16                         ; the CPU starts in 16-bit real mode
org 0x7C00                      ; the BIOS puts us at 0x7C00, so addresses are relative to it

%include "include\config.inc"

CODE_SEL    equ 0x08            ; selector of the code segment (2nd GDT entry)
DATA_SEL    equ 0x10            ; selector of the data segment (3rd GDT entry)

; -----------------------------------------------------------------------------
; Real mode (16-bit)
; -----------------------------------------------------------------------------
start:
    jmp 0x0000:.normalize_cs    ; some BIOSes enter at 07C0:0000 - force CS = 0
.normalize_cs:
    cli                         ; no interrupts while we change SS:SP
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00              ; the stack grows downward from just below this code
    sti
    mov [boot_drive], dl        ; the BIOS passes the boot drive number in DL: save it

    mov si, msg_boot
    call print16

    ; ---- load the kernel with BIOS int 13h, function 02h (read sectors, CHS) ----
    mov ax, KERNEL_SEG
    mov es, ax                  ; ES:BX = destination = 0x1000:0x0000 = physical 0x10000
    mov di, 3                   ; number of attempts
.read_retry:
    xor bx, bx
    mov ah, 0x02                ; function: read sectors
    mov al, KERNEL_SECTORS      ; how many sectors to read
    mov ch, 0                   ; cylinder 0
    mov cl, 2                   ; sector 2 (CHS sectors start at 1, and sector 1 is this file)
    mov dh, 0                   ; head 0
    mov dl, [boot_drive]        ; which drive
    int 0x13
    jnc .read_ok                ; carry flag clear = success
    xor ah, ah                  ; function 00h: reset the disk system, then try again
    mov dl, [boot_drive]
    int 0x13
    dec di
    jnz .read_retry
    mov si, msg_disk_error
    call print16
    jmp halt16
.read_ok:

    ; ---- enable the A20 line (fast method, system control port 0x92) ----
    in al, 0x92
    or al, 0x02                 ; bit 1 = A20 enable
    and al, 0xFE                ; bit 0 = fast reset: make sure we do NOT set it
    out 0x92, al

    ; ---- switch to protected mode ----
    cli                         ; no BIOS interrupts from here on
    lgdt [gdt_descriptor]       ; tell the CPU where the GDT is
    mov eax, cr0
    or eax, 1                   ; CR0 bit 0 = PE (protection enable)
    mov cr0, eax
    jmp CODE_SEL:protected_entry ; far jump: loads CS with the 32-bit code segment

; -----------------------------------------------------------------------------
; Helpers (16-bit)
; -----------------------------------------------------------------------------
print16:                        ; in: SI = address of a zero-terminated string
    mov bx, 0x0007              ; BH = page 0, BL = color (only used in graphics modes)
.next_char:
    lodsb                       ; AL = [DS:SI], SI = SI + 1
    test al, al                 ; reached the terminating zero?
    jz .done
    mov ah, 0x0E                ; BIOS function: teletype output (print AL, advance cursor)
    int 0x10
    jmp .next_char
.done:
    ret

halt16:
    cli
.loop:
    hlt
    jmp .loop

; -----------------------------------------------------------------------------
; Data
; -----------------------------------------------------------------------------
boot_drive:     db 0
msg_boot:       db "Booting...", 0x0D, 0x0A, 0
msg_disk_error: db "Disk read error!", 0x0D, 0x0A, 0

; -----------------------------------------------------------------------------
; GDT (Global Descriptor Table): 3 entries of 8 bytes each
; "Flat model": both segments start at 0 and cover all 4 GB, so an address
; in the code is just the real physical address.
; -----------------------------------------------------------------------------
gdt_start:
    dq 0                        ; entry 0: null descriptor (required by the CPU)

    ; entry 1 (selector 0x08): code segment
    dw 0xFFFF                   ; limit, bits 0-15
    dw 0x0000                   ; base, bits 0-15
    db 0x00                     ; base, bits 16-23
    db 10011010b                ; access: present, ring 0, code/data segment, executable, readable
    db 11001111b                ; flags: 4 KB granularity, 32-bit | limit, bits 16-19 = 0xF
    db 0x00                     ; base, bits 24-31

    ; entry 2 (selector 0x10): data segment
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 10010010b                ; access: present, ring 0, code/data segment, data, writable
    db 11001111b
    db 0x00
gdt_end:

gdt_descriptor:                 ; the 6-byte operand of lgdt
    dw gdt_end - gdt_start - 1  ; size of the GDT minus 1
    dd gdt_start                ; linear address of the GDT

; -----------------------------------------------------------------------------
; Protected mode (32-bit)
; -----------------------------------------------------------------------------
bits 32
protected_entry:
    mov ax, DATA_SEL            ; load all data segment registers with the data selector
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov esp, 0x90000            ; new stack, grows downward from 0x90000 (free RAM)

    mov eax, KERNEL_ADDR
    jmp eax                     ; hand control to the kernel

; -----------------------------------------------------------------------------
; Padding and boot signature
; -----------------------------------------------------------------------------
times 510 - ($ - $$) db 0       ; fill up to 510 bytes (assembler error if the code is too big)
dw 0xAA55                       ; boot signature, stored in the file as 55 AA
