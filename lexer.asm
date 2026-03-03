section .data
    msg_phase  db "TOKEN: PHASE", 0xA
    len_phase  equ $ - msg_phase
    msg_lbrace db "TOKEN: L_BRACE", 0xA
    len_lbrace equ $ - msg_lbrace
    msg_rbrace db "TOKEN: R_BRACE", 0xA
    len_rbrace equ $ - msg_rbrace
    msg_semi   db "TOKEN: SEMICOLON", 0xA
    len_semi   equ $ - msg_semi
    msg_name   db "TOKEN: NAME", 0xA
    len_name   equ $ - msg_name
    msg_num    db "TOKEN: NUMBER", 0xA
    len_num    equ $ - msg_num
    msg_eq     db "TOKEN: EQUALS", 0xA
    len_eq     equ $ - msg_eq

section .text
    global _start

_start:
    ; ... (File opening/reading logic) ...
    ; Ensure RAX (bytes read) is moved to R9 immediately
    mov r9, rax 

lexer_start:
    mov rsi, buffer     
    mov rcx, r9          

lexer_loop:
    ; FIX: Use test for unsigned counter
    test rcx, rcx        
    jz .done            
    mov al, [rsi]        

    ; --- Whitespace ---
    cmp al, ' '         
    je .skip_char
    cmp al, 0x9          
    je .skip_char
    cmp al, 0xA          
    je .skip_char

    ; --- Structural Symbols ---
    cmp al, '{'
    je .found_lbrace
    cmp al, '}'
    je .found_rbrace
    cmp al, ';'
    je .found_semi
    cmp al, '='
    je .found_equals

    ; --- Keywords ---
    cmp al, 'p'
    je .check_phase

    ; --- Numbers ---
    cmp al, '0'
    jl .check_name
    cmp al, '9'
    jle .found_number

.check_name:
    cmp al, 'A'
    jl .try_lower
    cmp al, 'Z'
    jle .found_name

.try_lower:
    cmp al, 'a'
    jl .skip_char
    cmp al, 'z'
    jle .found_name
    jmp .skip_char

.check_phase:
    ; Peek forward to verify "phase"
    cmp byte [rsi+1], 'h'
    jne .check_name
    cmp byte [rsi+2], 'a'
    jne .check_name
    cmp byte [rsi+3], 's'
    jne .check_name
    cmp byte [rsi+4], 'e'
    jne .check_name

    ; FIX: Word boundary check (ensure it's not "phase123")
    mov bl, [rsi+5]
    cmp bl, '0'
    jl .is_phase_keyword ; If char < '0', it's likely a boundary (space/brace)
    cmp bl, 'z'
    jle .check_name      ; If it's alphanumeric, treat whole thing as a NAME

.is_phase_keyword:
    push rsi             
    push rcx            
    mov rax, 1           
    mov rdi, 1          
    mov rsi, msg_phase
    mov rdx, len_phase
    syscall
    pop rcx
    pop rsi
    add rsi, 5           
    sub rcx, 5           
    jmp lexer_loop

.found_number:
    inc rsi
    dec rcx
    jz .num_finished
    mov al, [rsi]
    cmp al, '0'
    jl .num_finished
    cmp al, '9'
    jle .found_number

.num_finished:
    push rsi
    push rcx
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_num
    mov rdx, len_num
    syscall
    pop rcx
    pop rsi
    ; FIX: Already advanced to non-digit, just loop
    jmp lexer_loop

.found_name:
    inc rsi
    dec rcx
    jz .name_finished
    mov al, [rsi]
    cmp al, 'A'
    jl .name_try_lower
    cmp al, 'Z'
    jle .found_name

.name_try_lower:
    cmp al, 'a'
    jl .name_finished
    cmp al, 'z'
    jle .found_name

.name_finished:
    push rsi
    push rcx
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_name
    mov rdx, len_name
    syscall
    pop rcx
    pop rsi
    ; FIX: Pointer is already at the first non-name char, just loop
    jmp lexer_loop

.found_lbrace:
    push rsi
    push rcx
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_lbrace
    mov rdx, len_lbrace
    syscall
    pop rcx
    pop rsi
    inc rsi
    dec rcx
    jmp lexer_loop

.found_rbrace:
    push rsi
    push rcx
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_rbrace
    mov rdx, len_rbrace
    syscall
    pop rcx
    pop rsi
    inc rsi
    dec rcx
    jmp lexer_loop

.found_semi:
    push rsi
    push rcx
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_semi
    mov rdx, len_semi
    syscall
    pop rcx
    pop rsi
    inc rsi
    dec rcx
    jmp lexer_loop

.found_equals:
    push rsi
    push rcx
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_eq
    mov rdx, len_eq
    syscall
    pop rcx
    pop rsi
    inc rsi
    dec rcx
    jmp lexer_loop

.skip_char:
    inc rsi
    dec rcx
    jmp lexer_loop

.done:
    mov rax, 60
    xor rdi, rdi
    syscall
