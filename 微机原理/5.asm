my_stack segment stack                ; 定义栈段，标记为 stack 类型
    db 256 dup(0)                     ; 分配 256 字节的栈空间，初始化为 0
my_stack ends

data segment
    prompt        db 'Enter a decimal number (Q to quit): $'
    error_prompt  db 'Invalid input! Please enter a valid number.$'
    new_line      db 0Dh, 0Ah, '$'
    msg_binary    db 'Binary: $'
    buffer        db 10, 0, 10 dup(0) ; 输入缓冲区，最大 5 位数字 + 1 位结束符
data ends

code segment
    assume cs:code, ds:data, ss:my_stack

start:
    mov ax, data
    mov ds, ax

input_loop:
    ; 提示用户输入
    lea dx, prompt
    mov ah, 09h
    int 21h

    ; 读取输入字符
    lea dx, buffer
    mov ah, 0Ah                     ; 读取字符串
    int 21h

    mov ah, 09h
    lea dx, new_line
    int 21h

    ; 检查是否输入了 'Q' 或 'q'，退出程序
    lea si, [buffer + 2]            ; buffer 的第一个字符
    mov al, [si]                    ; 读取第一个字符
    cmp al, 'Q'
    je end_program
    cmp al, 'q'
    je end_program

    ; 检查输入是否为有效数字
    lea si, [buffer + 2]            ; buffer 的第二个字节是数字输入的开始
    call validate_input
    cmp ax, 0           ; 替代jz，显式判断AX是否为0
    je input_loop

    ; 将输入的十进制数转换为整数
    lea si, [buffer + 2]
    call str_to_dec

    ; 将十进制数转换为二进制并显示
    call print_binary

    ; 换行
    mov ah, 09h
    lea dx, new_line
    int 21h

    ; 跳回输入循环
    jmp input_loop

end_program:
    ; 程序结束
    mov ah, 4Ch
    int 21h

; 输入验证子程序，检查输入是否为数字
validate_input:
    lea si, [buffer + 2]            ; 指向缓冲区中用户输入的第一个字符
    mov cl, buffer[1]               ; 获取输入的字符数量          
    mov ch, 0               ; 关键：清零CH，使CX=实际输入长度 
    
validate_loop:         
    mov al, [si]                    ; 读取当前字符
    cmp al, 0Dh             ; 关键：判断回车（输入结束符）
    je validate_end                 ; 如果到达结束符，跳转到有效输入处理
    cmp al, '0'                     ; 检查是否小于 '0'
    jl invalid_input                ; 如果小于 '0'，跳转到无效输入处理
    cmp al, '9'                     ; 检查是否大于 '9'
    jg invalid_input                ; 如果大于 '9'，跳转到无效输入处理
    inc si                          ; 检查下一个字符         
    loop validate_loop              ; 循环检查剩余字符

validate_end:
    mov ax, 1                       ; 输入有效
    ret                             ; 返回

invalid_input:
    ; 输出换行
    lea dx, new_line
    mov ah, 09h
    int 21h

    ; 显示错误提示信息
    lea dx, error_prompt            ; 加载 "WRONG INPUT!" 字符串的地址
    mov ah, 09h                     ; 显示字符串功能号
    int 21h

    ; 输出换行
    lea dx, new_line
    mov ah, 09h
    int 21h

    xor ax, ax          ; 关键：设置AX=0，使jz input_loop生效
    ret                 ; 关键：返回而非直接jmp input_loop

; 将字符串转换为十进制数
str_to_dec:
    xor bx, bx
    xor ax, ax                      ; 清空 ax
    lea si, buffer+2                ; 跳过缓冲区的前两个字节

str_to_dec_loop:
    mov bl, [si]
    cmp bl, 0Dh                     ; 如果遇到结束符，退出
    je str_to_dec_end
    sub bl, '0'                     ; 转换为数字
    mov cx, ax                      ; 保存当前 ax 值
    mov ax, 10                      ; 乘以 10
    mul cx                          ; ax = ax * 10
    add ax, bx                      ; 加上当前数字
    mov cx, ax                      ; 恢复 ax 值
    inc si
    jmp str_to_dec_loop

str_to_dec_end:
    ret

; 通过对存在 ax 寄存器的数据进行左移操作判断是否进位来决定输出 1 还是 0
; 因此可转换的数据的最大位数与 ax 寄存器的长度一致，最大数字为 2^16-1

; 将十进制数转换为二进制并输出
print_binary:
    mov bx, ax                      ; 将 AX 中的二进制值复制到 BX
    mov cx, 16                      ; 设置循环次数（ 16 位）

print_loop:
    shl bx, 1                       ; 左移 BX，将最高位移入 CF
    jc print_one                    ; 如果 CF=1，跳转输出 '1'
    mov dl, '0'                     ; 当前位为 0
    jmp print_char

print_one:
    mov dl, '1'                     ; 当前位为 1

print_char:
    mov ah, 02h                     ; DOS 功能号：显示字符
    int 21h                         ; 调用中断打印 DL 中的字符
    loop print_loop                 ; 循环处理剩余位
    ret

code ends
end start