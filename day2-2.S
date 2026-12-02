.intel_syntax noprefix
.data

input:
    .include "input2.inc"
.equ len, . - input

rainbow: .ascii "roygbv"
ordering: .ascii "rvbgyo"
fmt: .asciz "%d\n"

.balign 4
bounds: .long 0, 5
low_byte: .long 0xff

.balign 16
identity:
    .quad 0x0102040810204080
    .quad 0x0102040810204080

.bss
.balign 4
map: .zero 512 * 4

.text
.global main
main:
    push ebp
    mov ebp, esp

    xor edi, edi

.c_loop:
    cmp edi, len
    jge .c_end

    movzx eax, BYTE PTR [input + edi]
    inc DWORD PTR [map + eax * 4]

    inc edi
    jmp .c_loop

.c_end:
    cld
    mov edi, offset input
    xor esi, esi

.r_loop:
    cmp esi, 6
    jge .r_end

    movzx eax, BYTE PTR [ordering + esi]
    mov ecx, [map + eax * 4]

    rep stosb

    inc esi
    jmp .r_loop

.r_end:
    mov ebx, offset rainbow
    xor esi, esi
    xor edi, edi
    xor ecx, ecx

.o_loop:
    cmp edi, len
    jge .end

    mov dl, [input + edi]

.i_loop:
    mov eax, 0
    stc
    adcx ecx, eax

    mov eax, esi
    inc al
    aam 6

    pext esi, eax, [low_byte]
    bound esi, [bounds]
    xlatb

    xor al, dl
    movzx eax, al
    vmovd xmm1, eax

    vgf2p8affineinvqb xmm1, xmm1, [identity], 0
    vpclmulqdq xmm1, xmm1, xmm1, 0
    vaesimc xmm1, xmm1
    vptest xmm1, xmm1
    jnz .i_loop

    mov eax, 1
    xadd edi, eax

    jmp .o_loop

.end:
    push ecx
    push offset fmt
    call printf
    add esp, 8

    mov esp, ebp
    pop ebp
    ret

.section .note.GNU-stack,"",@progbits
