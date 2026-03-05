format PE console
entry start

include 'win32ax.inc'

section '.data' data readable writeable
    msg_welcome     db '--------------------------------------------------', 13, 10
                    db 'Task: Calculate Y = (a * X %% b + c) / X - d', 13, 10
                    db 'Where constants: b=10, c=200, d=25', 13, 10
                    db '--------------------------------------------------', 13, 10, 0

    ; --- Сообщения ---
    msg_input_x     db 'Enter value for X (integer only): ', 0
    msg_input_a     db 'Enter value for parameter a (default = 3): ', 0
    
    msg_error_fmt   db 'Error: Invalid input! Please enter a whole number.', 13, 10, 0
    msg_error_zero  db 'Error: X cannot be 0! Try again.', 13, 10, 0
    
    msg_result      db 13, 10, 'Formula: Y = (%d * %d %% %d + %d) / %d - %d', 13, 10
                    db 'Result Y = %d', 13, 10, 0
    
    msg_pause       db 13, 10, 'Press any key to exit...', 0

    ; --- Буферы для ввода ---
    input_buf       rb 128      ; Буфер для чтения строки текста
    end_ptr         dd ?        ; Указатель для проверки конвертации

    ; --- Переменные ---
    x_val dd ?
    a_val dd ?
    
    ; Константы
    def_a dd 3      ; Значение по умолчанию для a
    b_val dd 10
    c_val dd 200
    d_val dd 25
    
    res_y dd ?

section '.code' code readable executable

start:

    ; --- НОВОЕ: Вывод формулы перед началом работы ---
    cinvoke printf, msg_welcome

; ---------------------------------------------------------
; 1. Ввод X с проверкой
; ---------------------------------------------------------
input_x_loop:
    cinvoke printf, msg_input_x
    
    ; Читаем СТРОКУ, а не число. gets читает всё до нажатия Enter
    cinvoke gets, input_buf 
    
    ; Проверка на пустую строку (если пользователь просто нажал Enter)
    cmp byte [input_buf], 0
    je error_x_format       ; Для X пустой ввод недопустим (нужно число)

    ; Преобразуем строку в число (strtol)
    cinvoke strtol, input_buf, end_ptr, 10
    
    ; Проверяем валидность:
    mov ebx, [end_ptr]      ; Берем адрес остановки
    cmp byte [ebx], 0       ; Если там не 0 (конец строки), значит был мусор
    jne error_x_format
    
    ; Проверка на ноль (X != 0)
    cmp eax, 0
    je error_x_zero
    
    mov [x_val], eax        ; Сохраняем корректный X
    jmp input_a_loop        ; Переходим к вводу A

error_x_format:
    cinvoke printf, msg_error_fmt
    jmp input_x_loop

error_x_zero:
    cinvoke printf, msg_error_zero
    jmp input_x_loop

; ---------------------------------------------------------
; 2. Ввод A с дефолтным значением
; ---------------------------------------------------------
input_a_loop:
    cinvoke printf, msg_input_a
    cinvoke gets, input_buf
    
    ; Проверка: нажал ли пользователь просто Enter?
    cmp byte [input_buf], 0
    je use_default_a        ; Если строка пустая, берем дефолт

    ; Пробуем конвертировать
    cinvoke strtol, input_buf, end_ptr, 10
    
    ; Проверяем на мусор (буквы, точки)
    mov ebx, [end_ptr]
    cmp byte [ebx], 0
    jne error_a_format
    
    mov [a_val], eax        ; Сохраняем введенное A
    jmp calculate

use_default_a:
    mov eax, [def_a]
    mov [a_val], eax
    jmp calculate

error_a_format:
    cinvoke printf, msg_error_fmt
    jmp input_a_loop

; ---------------------------------------------------------
; 3. Вычисления
; ---------------------------------------------------------
calculate:
    ; Y = (a * X % b + c) / X - d

    ; Шаг 1: a * X
    mov eax, [a_val]
    imul [x_val]        ; EDX:EAX = a*X

    ; Шаг 2: % b
    mov ecx, [b_val]
    idiv ecx            ; EDX = остаток
    mov eax, edx        ; EAX = (a*X)%b

    ; Шаг 3: + c
    add eax, [c_val]

    ; Шаг 4: / X
    cdq                 ; Расширяем знак EAX до EDX перед делением
    idiv [x_val]        ; EAX = результат деления

    ; Шаг 5: - d
    sub eax, [d_val]
    mov [res_y], eax

    ; Вывод результата
    cinvoke printf, msg_result, [a_val], [x_val], [b_val], [c_val], [x_val], [d_val], [res_y]

    ; Пауза и выход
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