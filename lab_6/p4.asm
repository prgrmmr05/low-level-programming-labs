; P4.ASM - Переименование
; Задание: 1-й символ нового имени заменить на символ из задания
PUBLIC P4_PROC

DATASG SEGMENT PARA PUBLIC 'DATA'
    OLD_NAME    DB 50, 0, 50 DUP(0)
    NEW_NAME    DB 50, 0, 50 DUP(0)
    P4_MSG1     DB 'P4: Enter OLD filename: $'
    P4_MSG2     DB 0Dh, 0Ah, 'P4: Enter NEW filename: $'
DATASG ENDS

CODESG SEGMENT PARA PUBLIC 'CODE'
    ASSUME CS:CODESG, DS:DATASG

P4_PROC PROC FAR
    PUSH DS
    PUSH AX ; Сохраним переданный символ замены (в AL)

    ; Ввод старого имени
    MOV AH, 09h
    LEA DX, P4_MSG1
    INT 21h

    MOV AH, 0Ah
    LEA DX, OLD_NAME
    INT 21h
    
    MOV BL, [OLD_NAME+1]
    XOR BH, BH
    MOV [OLD_NAME+2+BX], 0

    ; Ввод нового имени
    MOV AH, 09h
    LEA DX, P4_MSG2
    INT 21h

    MOV AH, 0Ah
    LEA DX, NEW_NAME
    INT 21h
    
    MOV BL, [NEW_NAME+1]
    XOR BH, BH
    MOV [NEW_NAME+2+BX], 0

    ; Заменить 1-й символ NEW_NAME на символ из AL (лежащий в стеке)
    POP AX ; Восстановим AL (REPLACE_CHAR)
    
    ; Проверим, что имя не пустое
    CMP [NEW_NAME+1], 0
    JE P4_SKIP_MOD
    
    ; [NEW_NAME+2] - это первый символ строки
    MOV [NEW_NAME+2], AL
    
P4_SKIP_MOD:
    ; Переименование (56h)
    ; DS:DX = Старое имя
    ; ES:DI = Новое имя (но тут все в одном сегменте DS, так что ES=DS)
    PUSH DS
    POP ES
    
    LEA DX, [OLD_NAME+2]
    LEA DI, [NEW_NAME+2]
    
    MOV AH, 56h
    INT 21h
    JC P4_RET ; Если ошибка, код в AX
    
    MOV AX, 0 ; Успех

P4_RET:
    POP DS
    RET
P4_PROC ENDP
CODESG ENDS
END