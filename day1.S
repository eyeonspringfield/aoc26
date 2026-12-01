.intel_syntax noprefix
.data

input:
    .include "input.inc"
.equ len, (. - input) / 4

fmt: .asciz "%d\n"

.bss
.balign 4
map: .zero 1000 * 4

.text
.global main
main:
    push ebp
    mov ebp, esp

    xor ebx, ebx

.cloop:
    cmp ebx, len
    jge .cend

    mov eax, input[ebx * 4]
    inc DWORD PTR [map + eax * 4]
    inc ebx
    jmp .cloop

.cend:
    mov eax, 1
    mov edi, 3
    mov esi, 1

.mouter:
    cmp esi, len
    jg .mend

    xor ebx, ebx

.minner:
    cmp ebx, 1000
    jge .n_val

    cmp [map + ebx * 4], esi
    jne .n_key

    imul eax, ebx
    dec edi
    jz .mend

.n_key:
    inc ebx
    jmp .minner

.n_val:
    inc esi
    jmp .mouter

.mend:
    push eax
    push offset fmt
    call printf
    add esp, 8

    mov esp, ebp
    pop ebp
    ret

.section .note.GNU-stack,"",@progbits
