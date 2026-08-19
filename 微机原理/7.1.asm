 DATA SEGMENT
    STRING1 DB 'S= $'      ; 定义字符串，用于输出结果前缀
DATA ENDS

CODE SEGMENT
    ASSUME CS:CODE, DS:DATA
START:
    MOV AX, DATA           ; 初始化数据段
    MOV DS, AX
    
    MOV AX, 2              ; AX = 2 (初始值)
    MOV BX, AX             ; BX = AX = 2
    INC BX                 ; BX = 3 (第一个乘数)
    MOV CX, 15             ; CX = 15 (循环次数)
    MOV DX, 1              ; DX = 1 (累加和初始值)

FOR:                       ; 循环开始
    IMUL BL                ; AX = AL * BL (有符号乘法)
    CMP AL, 200            ; 比较 AL 与 200
    JA OUTSIDE             ; 如果 AL > 200，跳转到 OUTSIDE
    
    ADD DX, AX             ; DX = DX + AX (累加结果)
    MOV AX, DX             ; AX = DX (这行似乎有问题，会破坏 AX 值)
    MOV AX, BX             ; AX = BX (恢复 AX 为当前乘数)
    INC BX                 ; BX = BX + 1 (下一个乘数)
    LOOP FOR               ; CX 减 1，如果 CX≠0 则继续循环

OUTSIDE:
    MOV AX, DX             ; AX = DX (将累加和存入 AX)
    PUSH AX                ; 保存 AX 值到堆栈
    
    LEA DX, STRING1        ; 加载字符串地址
    MOV AH, 09H            ; DOS 功能号：显示字符串
    INT 21H                ; 调用 DOS 中断
    
    POP AX                 ; 恢复 AX 值
    CALL PRINT             ; 调用打印子程序
    
    MOV AX, 4C00H          ; DOS 功能号：程序退出
    INT 21H                ; 调用 DOS 中断

; 回车换行子程序
CRLF:
    PUSH AX                ; 保存 AX
    PUSH DX                ; 保存 DX
    
    MOV DL, 0AH            ; 换行符
    MOV AH, 2H             ; DOS 功能号：字符输出
    INT 21H                ; 调用 DOS 中断
    
    MOV DL, 0DH            ; 回车符
    MOV AH, 2H             ; DOS 功能号：字符输出
    INT 21H                ; 调用 DOS 中断
    
    POP DX                 ; 恢复 DX
    POP AX                 ; 恢复 AX
    RET                    ; 返回

; 数字打印子程序
PRINT:
    PUSH AX                ; 保存 AX
    MOV CX, 0              ; CX = 0 (数字位数计数器)
    MOV BX, 10             ; BX = 10 (除数)

DISP1:                    ; 数字分解循环
    MOV DX, 0              ; DX = 0 (清零高位)
    DIV BX                 ; AX = AX / 10, DX = 余数
    PUSH DX                ; 保存余数(当前位数)
    INC CX                 ; 位数计数器加 1
    OR AX, AX              ; 检查 AX 是否为 0
    JNE DISP1              ; 如果 AX≠0，继续分解

DISP2:                    ; 数字输出循环
    MOV AH, 2              ; DOS 功能号：字符输出
    POP DX                 ; 弹出当前位数
    ADD DL, 30H            ; 转换为 ASCII 字符
    INT 21H                ; 调用 DOS 中断
    LOOP DISP2             ; 循环输出所有位数
    
    POP AX                 ; 恢复 AX
    RET                    ; 返回

CODE ENDS
END START