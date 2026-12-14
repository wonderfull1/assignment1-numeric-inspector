default rel

section .data
    ; Part A: Initialized variables of different sizes
    byte_value      db 0x2A
    word_value      dw 0x1234
    dword_value     dd 0x12345678
    qword_value     dq 0x1122334455667788
    first_number    dq 125
    second_number   dq 8
    signed_number   dq -37

    ; Constant declaration (compile-time symbol)
    MULTIPLIER      equ 3

section .bss
    ; Part B (Task 2): Uninitialized memory for transferred values
    stored_byte     resq 1
    stored_word     resq 1
    stored_dword    resq 1
    stored_qword    resq 1
    stored_first    resq 1
    stored_second   resq 1

    ; Part C: Uninitialized memory for arithmetic results
    add_result      resq 1
    sub_result      resq 1
    mul_result      resq 1
    div_quotient    resq 1
    div_remainder   resq 1
    signed_result   resq 1

section .text
    global main

main:
    push rbp
    mov rbp, rsp                        ; For correct debugging in SASM

    ; Part B - Task 1: Load values from memory into registers
    movzx rax, byte [byte_value]        ; 8-bit -> 64-bit zero extension (42 / 0x2A)
    movzx rcx, word [word_value]        ; 16-bit -> 64-bit zero extension (4660 / 0x1234)
    mov   edx, dword [dword_value]      ; 32-bit -> 64-bit auto zero extension (0x12345678)
    mov   r8,  qword [qword_value]      ; 64-bit load (0x1122334455667788)
    mov   r9,  qword [first_number]     ; 64-bit load (125)
    mov   r10, qword [second_number]    ; 64-bit load (8)
    mov   r11, MULTIPLIER               ; Immediate constant load (3)

    ; Part B - Task 2: Store register values into .bss memory
    mov [stored_byte],   rax
    mov [stored_word],   rcx
    mov [stored_dword],  rdx
    mov [stored_qword],  r8
    mov [stored_first],  r9
    mov [stored_second], r10

    ; Part C: Basic Arithmetic Operations
    ; 1. Addition: 125 + 8 = 133
    mov rax, qword [first_number]
    add rax, qword [second_number]
    mov [add_result], rax

    ; 2. Subtraction: 125 - 8 = 117
    mov rax, qword [first_number]
    sub rax, qword [second_number]
    mov [sub_result], rax

    ; 3. Multiplication: 125 * 8 = 1000
    mov  rax, qword [first_number]
    imul rax, qword [second_number]
    mov  [mul_result], rax

    ; 4. Unsigned Division: 125 / 8 -> Quotient = 15, Remainder = 5
    xor rdx, rdx                        ; Clear upper 64 bits of RDX:RAX
    mov rax, qword [first_number]       ; Dividend = 125
    mov rcx, qword [second_number]      ; Divisor = 8
    div rcx                             ; RAX = quotient (15), RDX = remainder (5)
    mov [div_quotient],  rax
    mov [div_remainder], rdx

    ; 5. Signed Addition: -37 + 8 = -29 (0xFFFFFFFFFFFFFFE3)
    mov rax, qword [signed_number]
    add rax, qword [second_number]
    mov [signed_result], rax

    ; Clean exit (return 0)
    xor rax, rax
    pop rbp
    ret
    