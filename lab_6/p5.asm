; P5.ASM - Удаление файла
PUBLIC P5_PROC

DATASG SEGMENT PARA PUBLIC 'DATA'
    P5_FNAME    DB 50, 0, 50 DUP(0)
    P5_PROMPT   DB 'P5: Enter filename to delete: $'
DATASG ENDS

CODESG SEGMENT PARA PUBLIC 'CODE'
    ASSUME CS:CODESG, DS:DATASG

P5_PROC PROC FAR
    PUSH DS

    MOV AH, 09h
    LEA DX, P5_PROMPT
    INT 21h

    MOV AH, 0Ah
    LEA DX, P5_FNAME
    INT 21h

    MOV BL, [P5_FNAME+1]
    XOR BH, BH
    MOV [P5_FNAME+2+BX], 0

    ; Удаление (41h)
    MOV AH, 41h
    LEA DX, [P5_FNAME+2]
    INT 21h
    JC P5_ERR
    
    MOV AX, 0
    JMP P5_RET

P5_ERR:
    ; Код ошибки уже в AX
P5_RET:
    POP DS
    RET
P5_PROC ENDP
CODESG ENDS
END