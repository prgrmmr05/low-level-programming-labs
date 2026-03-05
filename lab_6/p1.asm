
; P1.ASM - Создание файла и запись подстроки
PUBLIC P1_PROC

DATASG SEGMENT PARA PUBLIC 'DATA'
    P1_FNAME    DB 50, 0, 50 DUP(0)
    P1_PROMPT   DB 'P1: Enter filename to create: $'
DATASG ENDS

CODESG SEGMENT PARA PUBLIC 'CODE'
    ASSUME CS:CODESG, DS:DATASG

P1_PROC PROC FAR
    PUSH DS
    PUSH SI
    PUSH DI
    PUSH CX ; Сохраним длину строки
    PUSH DX ; Сохраним указатель на данные (SUB_STR из Main)
    
    MOV AH, 09h
    LEA DX, P1_PROMPT
    INT 21h

    ; Ввод имени файла
    MOV AH, 0Ah
    LEA DX, P1_FNAME
    INT 21h
    
    ; ASCIIZ преобразование (замена CR на 0)
    MOV BL, [P1_FNAME+1] ; Длина
    XOR BH, BH
    MOV [P1_FNAME+2+BX], 0

    ; Создание файла (3Ch)
    MOV AH, 3Ch
    MOV CX, 0          ; Атрибуты (обычный)
    LEA DX, [P1_FNAME+2]
    INT 21h
    JC P1_ERROR        ; Если ошибка (CF=1)

    MOV BX, AX 

    ; Запись в файл (40h)
    ; Восстанавливаем указатель на данные из стека в DX, длину в CX
    POP DX 
    POP CX 
    
    MOV AH, 40h
    INT 21h
    JC P1_CLOSE_ERR

    ; Закрытие файла (3Eh)
    MOV AH, 3Eh
    INT 21h
    
    MOV AX, 0000h      ; Код успеха 0
    JMP P1_EXIT

P1_CLOSE_ERR:
    PUSH AX            ; Сохранить код ошибки записи
    MOV AH, 3Eh        ; Попытаться закрыть
    INT 21h
    POP AX             ; Вернуть код ошибки
    JMP P1_EXIT_NO_POP

P1_ERROR:
    ; Стек надо выровнять, так как мы не делали POP DX/CX
    ADD SP, 4 
    ; Код ошибки уже в AX
    
P1_EXIT_NO_POP:
    JMP P1_RET

P1_EXIT:
P1_RET:
    POP DI
    POP SI
    POP DS
    RET
P1_PROC ENDP
CODESG ENDS
END