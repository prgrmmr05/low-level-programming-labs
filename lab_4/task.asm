.model tiny
.code
org 100h

start:
    ; Выводим приглашение к вводу
    mov ah, 09h
    lea dx, prompt_msg
    int 21h
    
    ; Вводим строку из 20 символов
    mov ah, 0Ah
    lea dx, input_buffer
    int 21h
    
    ; Проверяем длину введенной строки
    mov al, input_buffer + 1
    cmp al, 20
    jz length_ok
    
    ; Ошибка длины
    mov ah, 09h
    lea dx, length_error_msg
    int 21h
    mov ax, 4C00h
    int 21h

length_ok:
    ; Выводим перевод строки
    call new_line

main_loop:
    ; Ждем нажатия клавиши
    mov ah, 00h
    int 16h
    
    ; Проверяем нажата ли F1
    cmp ah, 3Bh
    jnz not_f1
    mov ax, 4C00h
    int 21h

not_f1:
    ; Сохраняем коды
    mov scan_code, ah
    mov ascii_code, al
    
    ; Выводим scan code
    mov ah, 09h
    lea dx, scan_msg
    int 21h
    mov al, scan_code
    mov ah, 0
    call print_decimal
    
    ; Выводим ASCII code  
    mov ah, 09h
    lea dx, ascii_msg
    int 21h
    mov al, ascii_code
    mov ah, 0
    call print_decimal
    
    ; Новая строка
    call new_line
    
    ; Анализируем строку - счетчик
    mov count, 0
    mov si, offset input_buffer + 2  ; Начало строки (после байта длины)
    add si, 4                        ; Переходим к 5-му символу (индекс 4)
    mov cx, 7
    
count_loop:
    mov al, [si]          ; Берем символ из строки
    cmp al, scan_code     ; Сравниваем ASCII символа с SCAN-кодом клавиши
    jae skip_inc
    inc count
skip_inc:
    add si, 2             ; Переходим через 1 символ
    loop count_loop
    
    ; Выводим количество
    mov ah, 09h
    lea dx, count_msg
    int 21h
    mov al, count
    mov ah, 0
    call print_decimal
    call new_line
    
    ; Если count = 0, пропускаем вывод символов
    cmp count, 0
    jz no_chars
    
    ; Заголовок для символов
    mov ah, 09h
    lea dx, chars_codes_msg
    int 21h
    call new_line
    
    ; Выводим символы и коды
    mov si, offset input_buffer + 2  ; Начало строки
    add si, 4                        ; 5-й символ
    mov cx, 7
    
chars_loop:
    mov al, [si]
    cmp al, scan_code
    jae skip_char
    
    ; Выводим символ
    mov dl, al
    mov ah, 02h
    int 21h
    
    ; Выводим разделитель
    mov dl, ' '
    int 21h
    mov dl, '-'
    int 21h  
    mov dl, ' '
    int 21h
    
    ; Выводим ASCII-код символа
    mov al, [si]
    mov ah, 0
    call print_decimal
    call new_line
    
skip_char:
    add si, 2
    loop chars_loop
    jmp end_chars
    
no_chars:
    ; Сообщение что нет подходящих символов
    mov ah, 09h
    lea dx, no_chars_msg
    int 21h
    call new_line
    
end_chars:
    call new_line
    jmp main_loop

; Процедура вывода числа 0-255
print_decimal proc
    push bx
    push cx
    
    mov bl, al      ; Сохраняем число
    
    ; Сотни
    mov al, bl
    mov ah, 0
    mov cl, 100
    div cl
    mov ch, ah      ; Сохраняем остаток
    
    cmp al, 0
    jz no_hundreds
    add al, '0'
    mov dl, al
    mov ah, 02h
    int 21h
    jmp do_tens
    
no_hundreds:
    ; Пропускаем нулевые сотни
    
do_tens:
    ; Десятки
    mov al, ch
    mov ah, 0
    mov cl, 10
    div cl
    
    cmp al, 0
    jz no_tens
    add al, '0'
    mov dl, al
    mov ah, 02h
    int 21h
    
no_tens:
    ; Единицы
    mov al, ch
    mov ah, 0
    mov cl, 10
    div cl
    mov al, ah
    add al, '0'
    mov dl, al
    mov ah, 02h
    int 21h
    
    pop cx
    pop bx
    ret
print_decimal endp

; Новая строка
new_line proc
    mov ah, 02h
    mov dl, 0Dh
    int 21h
    mov dl, 0Ah
    int 21h
    ret
new_line endp

; Данные
prompt_msg db 'Enter a string of 20 characters: $'
length_error_msg db 0Dh,0Ah,'Error: Need exactly 20 chars!',0Dh,0Ah,'$'
scan_msg db 'Scan code: $'
ascii_msg db ' ASCII: $'
count_msg db 'Count (ASCII < Scan): $'
chars_codes_msg db 'Chars and codes:$'
no_chars_msg db 'No characters with ASCII < Scan code$'

input_buffer db 21, 0, 21 dup(0)  ; Буфер: макс.длина, факт.длина, данные
scan_code db 0
ascii_code db 0  
count db 0

end start