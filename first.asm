default rel

extern GetStdHandle
extern WriteFile
extern ExitProcess

section .data
    msg db "hello world!", 13, 10, 0
    len equ $-msg

    stdOut dq -11

section .bss
    written resd 1


section .text

    sub rsp, 40
    mov rcx, [stdOut]
    call GetStdHandle

    mov rcx, rax
    lea rdx, [msg]
    mov r8, len
    lea r9, [written]
    mov qword [rsp+32], 0

    call WriteFile
    add rsp, 40

    xor ecx, ecx
    call ExitProcess


