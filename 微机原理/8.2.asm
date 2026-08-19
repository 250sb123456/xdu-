DATA SEGMENT
BUF DB 5, -2, 10, -8, 3, 0, -5, 7, 1, -1  ; 定义10个有符号字节数据
COUNT EQU 10                               ; 数据个数
DATA ENDS

CODE SEGMENT
ASSUME CS:CODE, DS:DATA
START:  
MOV AX, DATA
MOV DS, AX                  ; 设置数据段

MOV CX, COUNT-1             ; 外层循环次数（n-1）
OUTER_LOOP:
MOV DX, CX                  ; 保存外层循环计数
MOV SI, OFFSET BUF          ; 获取数组首地址

INNER_LOOP:
MOV AL, [SI]                ; 取前一个元素
MOV BL, [SI+1]              ; 取后一个元素
CMP AL, BL                  ; 比较两个元素
JLE NO_SWAP                 ; 如果AL <= BL，不需要交换

; 交换两个元素
MOV [SI], BL
MOV [SI+1], AL
NO_SWAP:  
INC SI                      ; 移动到下一对元素
LOOP INNER_LOOP             ; 内层循环

MOV CX, DX                  ; 恢复外层循环计数
LOOP OUTER_LOOP             ; 外层循环

; 输出排序后的数组
MOV SI, OFFSET BUF          ; 重新指向数组首地址
MOV CX, COUNT               ; 设置输出元素个数
PRINT_LOOP:
MOV AL, [SI]                ; 取当前元素
CALL PRINT_NUMBER           ; 调用输出子程序
INC SI                      ; 指向下一个元素
LOOP PRINT_LOOP

MOV AH, 4CH                 ; 程序结束
INT 21H

; 输出有符号字节数字的子程序
PRINT_NUMBER PROC
PUSH AX
PUSH BX
PUSH CX
PUSH DX

TEST AL, AL                 ; 测试数字正负
JNS POSITIVE                ; 如果为正数，跳转

; 输出负号
PUSH AX
MOV DL, '-'
MOV AH, 02H
INT 21H
POP AX

NEG AL                      ; 取补码得到绝对值
POSITIVE:  
MOV BL, 10                  ; 用于除法的基数
XOR CX, CX                  ; 清空计数器（数字位数）

CONVERT_LOOP:
XOR AH, AH                  ; 清空AH
DIV BL                      ; AL/BL，商在AL，余数在AH
PUSH AX                     ; 保存余数
INC CX                      ; 位数加1
TEST AL, AL                 ; 检查商是否为0
JNZ CONVERT_LOOP            ; 不为0则继续

; 输出数字
OUTPUT_LOOP:
POP DX                      ; 取出数字
MOV DL, DH                  ; 将余数移到DL
ADD DL, '0'                 ; 转换为ASCII码
MOV AH, 02H                 ; 字符输出功能
INT 21H                     ; 输出字符
LOOP OUTPUT_LOOP

; 输出空格分隔符
MOV DL, ' '
MOV AH, 02H
INT 21H

POP DX
POP CX
POP BX
POP AX
RET
PRINT_NUMBER ENDP

CODE ENDS
END START

