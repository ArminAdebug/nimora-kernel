; =============================================================================
; config.inc - constants shared by boot.asm and kernel.asm
;
; Both files %include this one, so the numbers can never get out of sync.
; =============================================================================

KERNEL_ADDR     equ 0x10000             ; physical address where the kernel is loaded and run
KERNEL_SEG      equ KERNEL_ADDR >> 4    ; same address as a real-mode segment (0x1000:0x0000)
KERNEL_SECTORS  equ 16                  ; kernel size on disk: 16 sectors * 512 bytes = 8 KB
