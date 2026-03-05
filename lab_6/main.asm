; MAIN.ASM
EXTRN P1_PROC:FAR
EXTRN P2_PROC:FAR
EXTRN P3_PROC:FAR
EXTRN P4_PROC:FAR
EXTRN P5_PROC:FAR

STACKSG SEGMENT PARA STACK 'STACK'
    DB 512 DUP(?)
STACKSG ENDS

DATASG SEGMENT PARA PUBLIC 'DATA'
    ; Буфер ввода основной строки
    INPUT_STR   DB 21, 0, 22 DUP(0)
    
    ; Буферы данных
    SUB_STR     DB 20 DUP(0) ; Подстрока (P1)
    REM_STR     DB 20 DUP(0) ; Остаток (P3)
    REPLACE_CHAR DB ?        ; Символ замены (P4)

    ; Сообщения
    MSG_INPUT   DB 'Enter string (20 chars): $'
    MSG_ERROR   DB 0Dh, 0Ah, 'Error: Length must be 20!', 0Dh, 0Ah, '$'
    MSG_MENU    DB 0Dh, 0Ah, 'F1-Exit, F2-Create, F3-Read, F4-Append, F5-Rename, F6-Delete', 0Dh, 0Ah, '$'
    MSG_DONE    DB 'Operation complete. Code: $'
    
    HEX_TABLE   DB '0123456789ABCDEF'
DATASG ENDS

CODESG SEGMENT PARA PUBLIC 'CODE'
    ASSUME CS:CODESG, DS:DATASG, SS:STACKSG

START PROC FAR
    MOV AX, DATASG
    MOV DS, AX

INPUT_LOOP:
    ; Очистка и запрос
    MOV AX, 0003h
    INT 10h
    
    MOV AH, 09h
    LEA DX, MSG_INPUT
    INT 21h

    MOV AH, 0Ah
    LEA DX, INPUT_STR
    INT 21h

    MOV AL, [INPUT_STR+1]
    CMP AL, 20
    JE PROCESS_DATA
    
    MOV AH, 09h
    LEA DX, MSG_ERROR
    INT 21h
    MOV AH, 00h
    INT 16h
    JMP INPUT_LOOP

PROCESS_DATA:
    ; -----------------------------------------------------------
    ; 1. Формирование SUB_STR
    ; -----------------------------------------------------------
    LEA SI, [INPUT_STR+2] ; Данные
    LEA DI, SUB_STR
    
    ; Индексы (с 0): 4, 6, 8, 10, 12, 14, 16
    MOV CX, 7
    MOV BX, 4
FILL_SUB:
    MOV AL, [SI+BX]
    MOV [DI], AL
    INC DI
    ADD BX, 2
    LOOP FILL_SUB
    MOV BYTE PTR [DI], '$'

    ; Сохраняем символ для замены (P4) - первый символ подстроки
    MOV AL, [SUB_STR]
    MOV REPLACE_CHAR, AL

    ; -----------------------------------------------------------
    ; 2. Формирование REM_STR
    ; Все символы с 1 по 20, КРОМЕ 5, 7, 9, 11, 13, 15, 17
    ; -----------------------------------------------------------
    LEA DI, REM_STR
    XOR BX, BX       ; Счетчик цикла (от 0 до 19)
    MOV CX, 20       ; Всего 20 символов

FILL_REM_LOOP:
    ; AX = Текущий индекс (1-based) = BX + 1
    MOV AX, BX
    INC AX

    ; Проверка: нужно ли пропускать этот индекс?
    ; Условие пропуска: (Index >= 5) И (Index <= 17) И (Index НЕЧЕТНЫЙ)
    
    CMP AX, 5
    JL ADD_CHAR      ; Если < 5, берем
    
    CMP AX, 17
    JG ADD_CHAR      ; Если > 17, берем
    
    TEST AX, 1       ; Проверка на нечетность (ZF=0 если нечет)
    JNZ SKIP_CHAR    ; Если нечетное (в диапазоне 5-17), пропускаем

ADD_CHAR:
    MOV DL, [SI+BX]  ; Берем символ из исходной строки
    MOV [DI], DL     ; Пишем в остаток
    INC DI

SKIP_CHAR:
    INC BX
    LOOP FILL_REM_LOOP
    
    MOV BYTE PTR [DI], '$'

    ; -----------------------------------------------------------
    ; Основной цикл меню
    ; -----------------------------------------------------------
MENU_LOOP:
    MOV AX, 0003h ; Очистка экрана
    INT 10h

    MOV AH, 09h
    LEA DX, MSG_MENU
    INT 21h

    MOV AH, 00h
    INT 16h

    CMP AH, 3Bh ; F1
    JE EXIT_PROG
    CMP AH, 3Ch ; F2 (P1)
    JE CALL_P1
    CMP AH, 3Dh ; F3 (P2)
    JE CALL_P2
    CMP AH, 3Eh ; F4 (P3)
    JE CALL_P3
    CMP AH, 3Fh ; F5 (P4)
    JE CALL_P4
    CMP AH, 40h ; F6 (P5)
    JE CALL_P5
    
    JMP MENU_LOOP

CALL_P1:
    LEA DX, SUB_STR
    MOV CX, 7 
    CALL P1_PROC
    JMP POST_CALL

CALL_P2:
    CALL P2_PROC
    JMP POST_CALL

CALL_P3:
    LEA DX, REM_STR
    MOV CX, 13 
    CALL P3_PROC
    JMP POST_CALL

CALL_P4:
    MOV AL, REPLACE_CHAR
    CALL P4_PROC
    JMP POST_CALL

CALL_P5:
    CALL P5_PROC
    JMP POST_CALL

POST_CALL:
    PUSH AX ; Сохранить код возврата
    ; Установка курсора вниз экрана
    ; Чтобы сообщение не затерло вывод P2
    MOV AH, 02h
    MOV BH, 00h
    MOV DH, 23  ; Строка 23
    MOV DL, 0   ; Столбец 0
    INT 10h

    MOV AH, 09h
    LEA DX, MSG_DONE
    INT 21h
    
    POP AX
    CALL PRINT_HEX_WORD
    
    MOV AH, 00h ; Пауза
    INT 16h
    JMP MENU_LOOP

EXIT_PROG:
    MOV AX, 4C00h
    INT 21h
START ENDP

PRINT_HEX_WORD PROC NEAR
    PUSH AX
    MOV AL, AH
    CALL PRINT_HEX_BYTE
    POP AX
    CALL PRINT_HEX_BYTE
    RET
PRINT_HEX_WORD ENDP

PRINT_HEX_BYTE PROC NEAR
    PUSH AX
    PUSH BX
    LEA BX, HEX_TABLE
    PUSH AX
    SHR AL, 4
    XLAT
    MOV DL, AL
    MOV AH, 02h
    INT 21h
    POP AX
    AND AL, 0Fh
    XLAT
    MOV DL, AL
    MOV AH, 02h
    INT 21h
    POP BX
    POP AX
    RET
PRINT_HEX_BYTE ENDP

CODESG ENDS
END START