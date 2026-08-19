DATA SEGMENT
input_char    db 0          ; 单个输入字符变量（用0初始化，避免?）
output_buffer db 3 DUP(0)   ; 3字节缓冲区（用0初始化）
prompt_input  db 'Please input a char: $' ; 单引号闭合字符串
prompt_output db '----->The characters: $'
newline       db 0DH, 0AH, '$'
DATA ENDS

STACK SEGMENT STACK
DW 20 DUP(0)
STACK ENDS

CODE SEGMENT
ASSUME CS:CODE, DS:DATA, SS:STACK
START:
MOV AX, DATA
MOV DS, AX       ; 初始化数据段

input_prompt:
; 输出输入提示
MOV AH, 09H
LEA DX, prompt_input
INT 21H

read_char:
; 读取键盘输入（带回显）
MOV AH, 01H
INT 21H
MOV input_char, AL

; 判断是否为回车键
CMP AL, 0DH
JE exit_program

; 填充输出缓冲区
MOV BL, input_char
DEC BL
MOV output_buffer, BL       ; 前导字符

MOV output_buffer + 1, AL   ; 输入字符

MOV BL, input_char
INC BL
MOV output_buffer + 2, BL   ; 后续字符

; 输出换行
MOV AH, 09H
LEA DX, newline
INT 21H

; 输出结果提示
MOV AH, 09H
LEA DX, prompt_output
INT 21H

; 输出前导字符
MOV AH, 02H
MOV DL, output_buffer
INT 21H

; 输出输入字符
MOV AH, 02H
MOV DL, output_buffer + 1
INT 21H

; 输出后续字符
MOV AH, 02H
MOV DL, output_buffer + 2
INT 21H

; 输出换行
MOV AH, 09H
LEA DX, newline
INT 21H

; 循环读取下一个字符
JMP input_prompt

exit_program:
; 退出前输出换行
MOV AH, 09H
LEA DX, newline
INT 21H

; 程序终止
MOV AH, 4CH
INT 21H
CODE ENDS
END START

