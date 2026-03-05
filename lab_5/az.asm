.model tiny
.code
org 100h

; --- КОНСТАНТЫ ОКНА (20x20 - левый нижний угол на экране 80x25) ---
; Начало окна: row = 25 - 20 = 5, col = 0
; R_START_BYTE = (5*80 + 0) * 2 = 800
R_START_BYTE equ 800
WINDOW_WORDS_PER_ROW equ 20 ; ширина окна в словах
WINDOW_ROWS equ 20          ; высота окна

; --- КОНСТАНТЫ ТЕКСТА (в правом верхнем углу окна) ---
; Внутри окна: top row = 0, расположение справа: start_col = 20 - 15 = 5
; T_START_BYTE = R_START_BYTE + (0*80 + 5) * 2 = R_START_BYTE + 10 = 810
T_START_BYTE equ R_START_BYTE + (0*80 + 5) * 2  ; = 810

start:
    ; 1. Ввод строки (DOS)
    mov ah, 09h
    lea dx, prompt_msg
    int 21h

    mov ah, 0Ah
    lea dx, input_buffer
    int 21h
    call new_line

    ; 2. Проверка длины строки (должно быть ровно 20)
    mov al, [input_buffer+1]
    cmp al, 20
    jne length_error

    ; 3. Установка текстового режима 80x25
    mov ax, 0003h
    int 10h

    ; 4. Рисование окна 20x20 в левом нижнем углу (по строкам)
    mov ax, 0B800h
    mov es, ax

    mov di, R_START_BYTE      ; начало окна
    mov cx, WINDOW_ROWS       ; число строк (20)

draw_row_loop:
    push cx                   ; сохранить число оставшихся строк
    mov cx, WINDOW_WORDS_PER_ROW
    mov ax, 1720h             ; атрибут(17h) в старшем байте, пробел (20h) в младшем
    rep stosw                 ; записать 20 слов в текущей строке
    pop cx
    add di, (80 - WINDOW_WORDS_PER_ROW) * 2  ; перейти к началу следующей строки
    dec cx
    jnz draw_row_loop

    ; 5. Вывод подстроки (15 символов) — в правом верхнем углу окна
    lea si, [input_buffer + 7]   ; указатель на исходную подстроку (как в оригинале)
    mov cx, 15                   ; 15 символов
    mov di, T_START_BYTE
    mov ah, 0Ah                  ; начальный атрибут (светло-зелёный)
print_substring:
    mov al, [si]
    stosw
    inc si
    inc ah
    cmp ah, 10h
    jb attr_ok
    mov ah, 0Ah
attr_ok:
    loop print_substring

    ; 6. Ожидание F1
    call new_line

wait_f1:
    mov ah, 00h
    int 16h
    cmp ah, 3Bh      ; F1 scancode = 3Bh
    je exit_program
    jmp wait_f1

; --- ОБРАБОТКА ОШИБОК И ВЫХОД ---
length_error:
    call new_line
    mov ah, 09h
    lea dx, err_len_msg
    int 21h
    mov ah, 00h
    int 16h
    jmp exit_program

exit_program:
    mov ax, 4C00h
    int 21h

; --- ПРОЦЕДУРЫ ---
new_line proc
    mov ah, 02h
    mov dl, 0Dh
    int 21h
    mov dl, 0Ah
    int 21h
    ret
new_line endp

; --- ДАННЫЕ ---
prompt_msg  db 'Enter exactly 20 characters: $'
err_len_msg db 'Error: Need exactly 20 chars! Press any key...$'

input_buffer db 21, 0, 22 dup(0)

end start
