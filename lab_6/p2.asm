; P2.ASM - Чтение файла и вывод в центр (С ГРАФИКОЙ)
PUBLIC P2_PROC

DATASG SEGMENT PARA PUBLIC 'DATA'
    P2_FNAME    DB 50, 0, 50 DUP(0)
    P2_BUF      DB 81 DUP(0) ; Инициализируем нулями
    P2_PROMPT   DB 'P2: Enter filename to read: $'
    P2_EMPTY    DB 'File is empty!$'
    P2_HANDLE   DW ?
DATASG ENDS

CODESG SEGMENT PARA PUBLIC 'CODE'
    ASSUME CS:CODESG, DS:DATASG

P2_PROC PROC FAR
    PUSH DS
    PUSH ES
    
    ; Настройка ES=DS для работы со строками
    PUSH DS
    POP ES

    ; Очистка перед вводом
    MOV AX, 0003h 
    INT 10h

    MOV AH, 09h
    LEA DX, P2_PROMPT
    INT 21h

    MOV AH, 0Ah
    LEA DX, P2_FNAME
    INT 21h

    ; ASCIIZ
    MOV BL, [P2_FNAME+1]
    XOR BH, BH
    MOV [P2_FNAME+2+BX], 0

    ; --- Открытие файла ---
    MOV AH, 3Dh
    MOV AL, 0
    LEA DX, [P2_FNAME+2]
    INT 21h
    
    JNC P2_OPEN_OK     ; Если нет ошибки, идем дальше
    JMP P2_ERR

P2_OPEN_OK:
    MOV P2_HANDLE, AX

    ; --- Чтение файла ---
    MOV AH, 3Fh
    MOV BX, P2_HANDLE
    MOV CX, 80
    LEA DX, P2_BUF
    INT 21h
    JC P2_CLOSE_ERR    ; Ошибка чтения

    MOV CX, AX         ; CX = количество прочитанных байт
    
    ; Сразу закрываем файл
    PUSH CX            ; Сохраняем длину перед закрытием (AX может испортиться)
    MOV AH, 3Eh
    MOV BX, P2_HANDLE
    INT 21h
    POP CX             ; Восстанавливаем длину

    ; Проверка на пустоту
    CMP CX, 0
    JE P2_SHOW_EMPTY

    ; Сохраняем длину перед графикой ===
    ; INT 10h испортит регистр CX, поэтому прячем длину в стек
    PUSH CX 
    
    ; 1. Очистка фона (Серый на черном)
    MOV AX, 0600h   
    MOV BH, 07h     
    MOV CX, 0000h
    MOV DX, 184Fh
    INT 10h

    ; 2. Рисуем синее окно по центру
    MOV AH, 06h
    MOV AL, 0
    MOV BH, 1Eh     ; Желтый на синем
    MOV CH, 10      ; Верх
    MOV CL, 10      ; Лево
    MOV DH, 14      ; Низ
    MOV DL, 70      ; Право
    INT 10h

    ; === ВАЖНО: Восстанавливаем длину для расчетов ===
    POP CX 
    PUSH CX ; И сразу кладем обратно, так как она нужна для LOOP

    ; 3. Расчет позиции текста (Центрирование)
    ; Центр окна Y = 12
    ; Центр X = (80 - Length) / 2
    MOV AX, 80
    SUB AX, CX      ; AX = 80 - Длина
    SHR AX, 1       ; AX = AX / 2
    
    MOV DL, AL      ; Столбец (X)
    MOV DH, 12      ; Строка (Y)

    LEA SI, P2_BUF  ; Начало буфера с текстом

    ; --- Цикл вывода ---
    ; Длина строки лежит на вершине стека (PUSH CX выше)
    POP CX          ; Забираем длину в CX для счетчика LOOP

P2_PRINT_LOOP:
    PUSH CX         ; Сохраняем счетчик цикла (INT 10h может его портить)
    
    ; Установка курсора
    MOV AH, 02h
    MOV BH, 00h     ; Страница 0
    INT 10h         ; DX уже настроен (DH=Str, DL=Col)

    ; Вывод символа
    MOV AL, [SI]    ; Берем символ
    MOV AH, 09h     ; Функция вывода символа с атрибутом
    MOV BL, 1Eh     ; Атрибут (Желтый на синем)
    MOV CX, 1       ; Количество повторов = 1
    INT 10h

    ; Подготовка следующего шага
    INC SI          ; Следующий символ в буфере
    INC DL          ; Следующая колонка на экране
    
    POP CX          ; Восстанавливаем счетчик цикла
    LOOP P2_PRINT_LOOP

    MOV AX, 0       ; Код успеха
    JMP P2_EXIT

P2_SHOW_EMPTY:
    MOV AH, 09h
    LEA DX, P2_EMPTY
    INT 21h
    MOV AX, 0
    JMP P2_EXIT

P2_CLOSE_ERR:
    ; Если ошибка чтения, пробуем закрыть файл и выйти
    MOV AH, 3Eh
    MOV BX, P2_HANDLE
    INT 21h
    JMP P2_ERR

P2_ERR:
    ; Сюда попадаем, если была ошибка открытия или чтения
    ; AX уже содержит код ошибки DOS
    ; Просто выходим
    
P2_EXIT:
    POP ES
    POP DS
    RET
P2_PROC ENDP
CODESG ENDS
END