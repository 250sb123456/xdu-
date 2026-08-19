MY_STACK SEGMENT PARA 'STACK' 
    DB 100 DUP(0)
MY_STACK ENDS

MY_DATA SEGMENT PARA 'DATA'
    ; PCI 卡基地址存储
    IO_base_address DW 0                 ; PCI 卡 I/O 基地址（16 位足够）
    
    ; 提示信息
    pcicardnotfind DB 0DH,0AH,'PCI card not found or address error!',0DH,0AH,'$'
    GOOD DB 0DH,0AH,'Program Executing Successfully!',0DH,0AH,'$'
    
    ; 硬件地址定义
    LS8255   DW 0000H                    ; 8255 端口 A 地址
    LS8255W  DW 0003H                    ; 8255 控制端口地址
    
    ; 灯效模式数据
    LIGHT_PATTERN DB 0E7H, 0DBH, 0BDH, 07EH  ; 流水灯序列
    PATTERN_LEN   EQU $-LIGHT_PATTERN        ; 自动计算模式长度
    
    ; 延时常数
    DELAY_SET EQU 0FFFH
MY_DATA ENDS

MY_CODE SEGMENT PARA 'CODE'
    ASSUME CS:MY_CODE, DS:MY_DATA, SS:MY_STACK

MAIN:
    ; 初始化段寄存器
    MOV AX, MY_DATA
    MOV DS, AX
    MOV SS, AX
    
    ; 查找 PCI 卡并获取基地址
    CALL FINDPCI
    
    ; 计算 8255 实际地址
    MOV CX, IO_base_address
    ADD LS8255, CX
    ADD LS8255W, CX
    
    ; 初始化 8255 工作模式
    MOV DX, LS8255W
    MOV AL, 80H                          ; 控制字：A/B/C 口方式 0 输出
    OUT DX, AL
    
    ; 显示开始执行信息
    MOV DX, OFFSET GOOD
    MOV AH, 09H
    INT 21H
    
    ; 主循环 - 流水灯效果
MAIN_LOOP:
    LEA SI, LIGHT_PATTERN                ; 灯效模式首地址
    MOV CX, PATTERN_LEN                  ; 模式数量
    
OUTPUT_LOOP:
    ; 输出当前灯效模式
    MOV AL, [SI]
    MOV DX, LS8255
    OUT DX, AL
    
    ; 延时和按键检测
    CALL DELAY
    CALL BREAK
    
    ; 下一个模式
    INC SI
    LOOP OUTPUT_LOOP
    
    ; 重复循环
    JMP MAIN_LOOP

; 延时子程序
DELAY PROC NEAR
    PUSH DX
    PUSH CX
    MOV DX, DELAY_SET
    
D1: 
    MOV CX, 0FFFFH
D2: 
    DEC CX
    JNZ D2
    DEC DX
    JNZ D1
    
    POP CX
    POP DX
    RET
DELAY ENDP

; 按键检测子程序 - 有按键则退出
BREAK PROC NEAR
    PUSH AX
    PUSH DX
    MOV AH, 06H                          ; 直接控制台 I/O
    MOV DL, 0FFH                         ; 输入状态请求
    INT 21H
    JE RETURN                            ; 无输入则返回
    
    MOV AX, 4C00H                        ; 有输入则退出程序
    INT 21H
    
RETURN: 
    POP DX
    POP AX
    RET
BREAK ENDP

; PCI 卡查找子程序
FINDPCI PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    
    ; 设置起始搜索地址
    MOV BX, 8000H                        ; 从设备 8000H 开始搜索
    
SEARCH_LOOP:
    ; 检查是否搜索完所有设备
    CMP BX, 8100H
    JAE NOT_FOUND
    
    ; 构造配置地址
    MOV DX, 0CF8H                        ; 配置地址端口
    MOV AX, BX
    OR  AX, 8000H                        ; 设置使能位
    OUT DX, AX
    
    ; 读取设备 ID
    MOV DX, 0CFCH                        ; 配置数据端口
    IN  AX, DX
    
    ; 检查是否为目标设备 (简化版，实际应根据具体设备 ID)
    CMP AX, 0FFFFH                       ; 空设备检查
    JE  NEXT_DEVICE
    
    ; 假设找到有效设备，读取基地址寄存器 1
    MOV DX, 0CF8H
    MOV AX, BX
    ADD AX, 10H                          ; 基地址寄存器 1 偏移
    OR  AX, 8000H
    OUT DX, AX
    
    ; 读取基地址
    MOV DX, 0CFCH
    IN  AX, DX
    
    ; 保存基地址（简化处理）
    MOV IO_base_address, AX
    JMP FOUND
    
NEXT_DEVICE:
    ADD BX, 100H                         ; 下一个设备
    JMP SEARCH_LOOP
    
NOT_FOUND:
    ; 显示未找到设备信息
    MOV DX, OFFSET pcicardnotfind
    MOV AH, 09H
    INT 21H
    
    MOV AX, 4C00H                        ; 退出程序
    INT 21H
    
FOUND: 
    POP DX
    POP CX
    POP BX
    POP AX
    RET
FINDPCI ENDP

MY_CODE ENDS
    END MAIN

