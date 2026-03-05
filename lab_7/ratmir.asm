format PE console
entry start

include 'win32ax.inc'

section '.data' data readable writeable

; --- Текст приветствия ---
msg_welcome db '--------------------------------------------------', 13, 10
            db 'Variant 7: Y = ((X / a) + (X * b) - c) %% d', 13, 10
            db 'Default parameters: a=2, c=500, d=5', 13, 10
            db 'Parameter b is entered by user.', 13, 10
            db '--------------------------------------------------', 13, 10, 0

; --- Сообщения для ввода ---
msg_input_x db 'Enter integer X (not 0): ', 0
msg_input_b db 'Enter parameter b (integer): ', 0
    
msg_error_fmt db 'Error: Invalid input! Only integer allowed.',13,10,0
msg_error_zero db 'Error: X cannot be 0!',13,10,0

msg_result db 13,10,'Formula: Y = ((%d / %d) + (%d * %d) - %d) %% %d',13,10
           db 'Result Y = %d', 13,10,0

msg_pause db 13,10,'Press any key to exit...',0

; Буфер ввода
input_buf rb 128
end_ptr dd ?

; Переменные
x_val dd ?
b_val dd ?

; Константы
a_val dd 2
c_val dd 500
d_val dd 5

res_Y dd ?

section '.code' code readable executable

start:

    cinvoke printf, msg_welcome

; ---------------------------------------------
; ВВОД X
; ---------------------------------------------
input_x_loop:
    cinvoke printf, msg_input_x
    cinvoke gets, input_buf

    cmp byte [input_buf], 0
    je input_x_error

    cinvoke strtol, input_buf, end_ptr, 10
    mov ebx, [end_ptr]
    cmp byte [ebx], 0
    jne input_x_error

    cmp eax, 0
    je input_x_zero

    mov [x_val], eax
    jmp input_b_loop

input_x_error:
    cinvoke printf, msg_error_fmt
    jmp input_x_loop

input_x_zero:
    cinvoke printf, msg_error_zero
    jmp input_x_loop

; ---------------------------------------------
; ВВОД b
; ---------------------------------------------
input_b_loop:
    cinvoke printf, msg_input_b
    cinvoke gets, input_buf

    cmp byte [input_buf], 0
    je input_b_error

    cinvoke strtol, input_buf, end_ptr, 10
    mov ebx, [end_ptr]
    cmp byte [ebx], 0
    jne input_b_error

    mov [b_val], eax
    jmp calculate

input_b_error:
    cinvoke printf, msg_error_fmt
    jmp input_b_loop

; ---------------------------------------------
; ВЫЧИСЛЕНИЕ
; Y = ((X / a) + (X * b) - c) % d
; ---------------------------------------------
calculate:

    ; -------- q = X / a --------
    mov eax, [x_val]
    cdq
    idiv [a_val] ; EAX = q
    mov esi, eax ; q в ESI

    ; -------- mult = X * b --------
    mov eax, [x_val]
    imul [b_val] ; EAX = X*b
    mov edi, eax ; mult в EDI

    ; -------- sum = q + mult - c --------
    mov eax, esi
    add eax, edi
    sub eax, [c_val] ; EAX = sum
    mov ebx, eax     ; EBX = sum

    ; -------- Y = sum % d --------
    mov eax, ebx
    cdq
    idiv [d_val]     ; остаток в EDX
    mov [res_Y], edx

    ; ---------------------------------------------
    ; ВЫВОД РЕЗУЛЬТАТА
    ; ---------------------------------------------
    cinvoke printf, msg_result, [x_val], [a_val], [x_val], [b_val], [c_val], [d_val], [res_Y]

    cinvoke printf, msg_pause
    cinvoke _getch

    invoke ExitProcess, 0


section '.idata' import data readable writeable
    library kernel32, 'KERNEL32.DLL',\
            msvcrt,   'MSVCRT.DLL'

    import kernel32,\
           ExitProcess, 'ExitProcess'

    import msvcrt,\
           printf, 'printf',\
           gets,   'gets',\
           strtol, 'strtol',\
           _getch, '_getch'
