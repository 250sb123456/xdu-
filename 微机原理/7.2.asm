DATA SEGMENT
    STRING0 DB 'PLEASE INPUT A NUMBER: $'   ; 提示输入数字的字符串
    STRING1 DB 'INLEGAL CHARACTER! $'       ; 非法字符提示字符串  
    STRING2 DB 'RESULT OF N! = $'           ; 结果显示前缀字符串
DATA ENDS

CODE SEGMENT
    ASSUME CS:CODE, DS:DATA                 ; 指定段寄存器对应的段
    
START:
    MOV AX, DATA                            ; 初始化数据段
    MOV DS, AX
    
    LEA DX, STRING0                         ; 显示输入提示
    MOV AH, 09H
    INT 21H
    
    MOV AH, 01H                             ; 等待用户输入一个字符
    INT 21H
    CALL CRLF                               ; 调用换行函数
    
    CMP AL, 38H                             ; 比较输入字符与'8'
    JA INLEGAL                              ; 如果大于'8'，跳转到非法处理
    
    CMP AL, 30H                             ; 比较输入字符与'0'
    JB INLEGAL                              ; 如果小于'0'，跳转到非法处理
    JE PART01                               ; 如果等于'0'，跳转到特殊情况处理
    
    CMP AL, 31H                             ; 比较输入字符与'1'
    JE PART01                               ; 如果等于'1'，跳转到特殊情况处理
    
    SUB AL, 30H                             ; 将 ASCII 码转换为数值
    MOV CX, 0                               ; 清空 CX
    MOV CL, AL                              ; 将输入数值存入 CL 作为循环计数器
    DEC CL                                  ; 计数器减 1（因为从 2 开始乘）
    
    MOV AX, 1                               ; 初始化累乘结果为 1
    MOV BX, 2                               ; 从 2 开始乘
    MOV DX, 0                               ; 清空 DX（用于乘法高位）

MUL:
    IMUL BX                                 ; 有符号乘法 AX = AX * BX
    MOV DX, AX                              ; 保存结果到 DX
    INC BX                                  ; BX 加 1，准备乘下一个数
    LOOP MUL                                ; 循环直到 CX=0
    
    PUSH DX                                 ; 保存结果到堆栈
    
    LEA DX, STRING2                         ; 显示结果提示
    MOV AH, 09H
    INT 21H
    
    POP AX                                  ; 从堆栈恢复结果到 AX
    CALL PRINT                              ; 调用打印函数显示结果

TAIL:
    MOV AX, 4C00H                           ; 程序结束
    INT 21H

PART01:                                     ; 处理 0! 和 1! 的情况
    LEA DX, STRING2                         ; 显示结果提示
    MOV AH, 09H
    INT 21H
    
    MOV AX, 1                               ; 0! = 1, 1! = 1
    CALL PRINT                              ; 调用打印函数显示结果
    JMP TAIL                                ; 跳转到程序结束

INLEGAL:                                    ; 非法输入处理
    LEA DX, STRING1                         ; 显示非法字符提示
    MOV AH, 09H
    INT 21H
    JMP TAIL                                ; 跳转到程序结束

; 打印数字子程序（将AX中的数字以十进制显示）
PRINT:
    PUSH AX                                 ; 保存 AX
    MOV CX, 0                               ; 计数器清零
    MOV BX, 10                              ; 除数为 10

DISP1:                                      ; 循环将数字各位压入堆栈
    MOV DX, 0                               ; 清空 DX
    DIV BX                                  ; AX 除以 10，商在 AX，余数在 DX
    PUSH DX                                 ; 将余数压栈
    INC CX                                  ; 计数器加 1
    OR AX, AX                               ; 检查商是否为 0
    JNE DISP1                               ; 不为 0 则继续循环

DISP2:                                      ; 循环从堆栈弹出并显示各位数字
    MOV AH, 2                               ; 设置显示字符功能
    POP DX                                  ; 弹出数字
    ADD DL, 30H                             ; 转换为 ASCII 码
    INT 21H                                 ; 显示字符
    LOOP DISP2                              ; 循环直到 CX=0
    
    POP AX                                  ; 恢复 AX
    RET                                     ; 返回

; 换行子程序
CRLF:
    PUSH AX                                 ; 保存寄存器
    PUSH DX
    
    MOV DL, 0AH                             ; 换行符
    MOV AH, 2H                              ; 显示字符功能
    INT 21H
    
    MOV DL, 0DH                             ; 回车符
    MOV AH, 2H
    INT 21H
    
    POP DX                                  ; 恢复寄存器
    POP AX
    RET                                     ; 返回

CODE ENDS
END START