DATA SEGMENT
    STRING0 DB 'PLEASE INPUT A STRING: $'          ; 提示用户输入字符串
    STRING1 DB 'NUMBER OF ALPHABET: $'             ; 显示字母数量的提示
    STRING2 DB 'NUMBER OF NUMBER: $'               ; 显示数字数量的提示
    STRING3 DB 'NUMBER OF OTHER CHARACTER: $'      ; 显示其他字符数量的提示
    NUM_ALPH DB 0                                  ; 存储字母计数
    NUM_NUM  DB 0                                  ; 存储数字计数
    NUM_CHAR DB 0                                  ; 存储其他字符计数
DATA ENDS

CODE SEGMENT
    ASSUME CS:CODE, DS:DATA                        ; 指定代码段和数据段
    
START:
    MOV AX, DATA                                   ; 初始化数据段寄存器
    MOV DS, AX
    
    LEA SI, NUM_ALPH                               ; SI 指向计数变量起始地址
    LEA DX, STRING0                                ; 显示输入提示
    MOV AH, 09H                                    ; DOS 显示字符串功能
    INT 21H
    
    MOV CX, 40                                     ; 设置最大输入字符数

INPUT:
    MOV AH, 01H                                    ; DOS 字符输入功能
    INT 21H
    
    CMP AL, 0DH                                    ; 检查是否为回车键(结束输入)
    JE PRINTF_NUM                                  ; 如果是回车，跳转到输出结果
    
    CMP AL, 48                                     ; 比较 ASCII 码'0'
    JB ADD_CHAR                                    ; 小于'0'，跳转到其他字符处理
    
    CMP AL, 58                                     ; 比较 ASCII 码'9'+1
    JB ADD_NUM                                     ; 在'0'-'9'之间，跳转到数字处理
    
    CMP AL, 65                                     ; 比较 ASCII 码'A'
    JB ADD_CHAR                                    ; 小于'A'，跳转到其他字符处理
    
    CMP AL, 91                                     ; 比较 ASCII 码'Z'+1
    JB ADD_ALPH                                    ; 在'A'-'Z'之间，跳转到字母处理
    
    CMP AL, 97                                     ; 比较 ASCII 码'a'
    JB ADD_CHAR                                    ; 小于'a'，跳转到其他字符处理
    
    CMP AL, 123                                    ; 比较 ASCII 码'z'+1
    JB ADD_ALPH                                    ; 在'a'-'z'之间，跳转到字母处理
    
    JMP ADD_CHAR                                   ; 其他情况，跳转到其他字符处理

INSIDE:
    LOOP INPUT                                     ; 继续输入循环

PRINTF_NUM:
    CALL CRLF                                      ; 换行
    CALL CRLF
    
    LEA DX, STRING1                                ; 显示字母数量提示
    MOV AH, 09H
    INT 21H
    MOV AL, [SI]                                   ; 获取字母计数
    MOV AH, 0                                      ; 清零 AH
    CALL PRINT                                     ; 调用数字打印子程序
    
    CALL CRLF                                      ; 换行
    CALL CRLF
    
    LEA DX, STRING2                                ; 显示数字数量提示
    MOV AH, 09H
    INT 21H
    MOV AL, [SI+1]                                 ; 获取数字计数
    MOV AH, 0
    CALL PRINT                                     ; 调用数字打印子程序
    
    CALL CRLF                                      ; 换行
    CALL CRLF
    
    LEA DX, STRING3                                ; 显示其他字符数量提示
    MOV AH, 09H
    INT 21H
    MOV AL, [SI+2]                                 ; 获取其他字符计数
    MOV AH, 0
    CALL PRINT                                     ; 调用数字打印子程序

TAIL:
    MOV AX, 4C00H                                  ; 程序结束，返回 DOS
    INT 21H

; 换行子程序
CRLF:
    PUSH AX                                        ; 保存寄存器
    PUSH DX
    
    MOV DL, 0AH                                    ; 换行符
    MOV AH, 2H                                     ; DOS 字符输出功能
    INT 21H
    
    MOV DL, 0DH                                    ; 回车符
    MOV AH, 2H
    INT 21H
    
    POP DX                                         ; 恢复寄存器
    POP AX
    RET

; 数字打印子程序(将 AL 中的数字以十进制形式显示)
PRINT:
    PUSH AX                                        ; 保存 AX
    MOV CX, 0                                      ; 计数器清零
    MOV BX, 10                                     ; 除数为 10

DISP1:
    MOV DX, 0                                      ; 清零 DX
    DIV BX                                         ; AX 除以 10，商在 AX，余数在 DX
    PUSH DX                                        ; 保存余数(数字位)
    INC CX                                         ; 位数计数加 1
    OR AX, AX                                      ; 检查商是否为 0
    JNE DISP1                                      ; 不为 0 则继续除

DISP2:
    MOV AH, 2                                      ; DOS 字符输出功能
    POP DX                                         ; 弹出数字位
    ADD DL, 30H                                    ; 转换为 ASCII 码
    INT 21H                                        ; 显示字符
    LOOP DISP2                                     ; 循环显示所有数字位
    
    POP AX                                         ; 恢复 AX
    RET

; 字母计数增加子程序
ADD_ALPH:
    PUSH DX                                        ; 保存 DX
    MOV DL, [SI]                                   ; 获取当前字母计数
    INC DL                                         ; 计数加 1
    MOV [SI], DL                                   ; 存回计数变量
    POP DX                                         ; 恢复 DX
    JMP INSIDE                                     ; 跳回输入循环

; 数字计数增加子程序
ADD_NUM:
    PUSH DX                                        ; 保存 DX
    MOV DL, [SI+1]                                 ; 获取当前数字计数
    INC DL                                         ; 计数加 1
    MOV [SI+1], DL                                 ; 存回计数变量
    POP DX                                         ; 恢复 DX
    JMP INSIDE                                     ; 跳回输入循环

; 其他字符计数增加子程序
ADD_CHAR:
    PUSH DX                                        ; 保存 DX
    MOV DL, [SI+2]                                 ; 获取当前其他字符计数
    INC DL                                         ; 计数加 1
    MOV [SI+2], DL                                 ; 存回计数变量
    POP DX                                         ; 恢复 DX
    JMP INSIDE                                     ; 跳回输入循环

CODE ENDS
END START