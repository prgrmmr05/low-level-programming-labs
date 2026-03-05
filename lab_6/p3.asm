; P3.ASM
PUBLIC P3_PROC

DATASG SEGMENT PARA PUBLIC 'DATA'
    P3_FNAME    DB 50, 0, 50 DUP(0)
    P3_PROMPT   DB 'P3: Enter filename to append: $'
DATASG ENDS

CODESG SEGMENT PARA PUBLIC 'CODE'
    ASSUME CS:CODESG, DS:DATASG

P3_PROC PROC FAR
    PUSH DS
    PUSH CX 
    PUSH DX 

    MOV AH, 09h
    LEA DX, P3_PROMPT
    INT 21h

    MOV AH, 0Ah
    LEA DX, P3_FNAME
    INT 21h

    MOV BL, [P3_FNAME+1]
    XOR BH, BH
    MOV [P3_FNAME+2+BX], 0

    MOV AH, 3Dh
    MOV AL, 2 ; Read/Write
    LEA DX, [P3_FNAME+2]
    INT 21h
    JC P3_ERR

    MOV BX, AX 


    MOV AH, 42h
    MOV AL, 2
    MOV CX, 0
    MOV DX, 0
    INT 21h
    
    POP DX ; Адрес REM_STR
    POP CX ; Длина (13)
    
    MOV AH, 40h
    INT 21h
    
    MOV AH, 3Eh
    INT 21h
    
    MOV AX, 0
    JMP P3_RET

P3_ERR:
    ADD SP, 4 
P3_RET:
    POP DS
    RET
P3_PROC ENDP
CODESG ENDS
END