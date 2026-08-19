assume ds:data, cs:code
; 数据段：定义待显示字符串（以'0'为结束标志）
data segment
    db 'This is an example.0'  ; 字符串末尾以'0'终止，符合实验要求
data ends

; 代码段：实现显存配置、字符读取、着色与显示
code segment
start:
    ; 1. 初始化数据段寄存器
    mov ax, data
    mov ds, ax

    ; 2. 初始化显存段（8086文本模式显存起始地址：0B800H）
    mov ax, 0B800H
    mov es, ax  ; es指向显存段，用于写入字符和属性

    ; 3. 初始化索引寄存器
    mov si, 0   ; si：数据段字符串索引（从第一个字符开始）
    mov di, 0   ; di：显存段偏移量（从屏幕左上角0B800H+0开始）

; 循环读取字符串并显示（直到遇到结束符'0'）
display_loop:
    ; 读取数据段当前字符
    mov al, ds:[si]
    cmp al, '0'          ; 判断是否到达字符串结束符
    je program_end       ; 到达结束符，退出程序

    ; 4. 按字符位置设置颜色属性（前5个字符一种颜色，后续另一种）
    cmp si, 5            ; si<5：前5个字符；si≥5：后续字符
    jb set_color1        ; 跳至第一种颜色配置
    jnb set_color2       ; 跳至第二种颜色配置

; 颜色1：黑底红显（属性字节0BH：00001011）
set_color1:
    mov ah, 0BH          ; ah存储属性字节（高4位背景：黑色000；低4位前景：红色101）
    jmp write_vram       ; 跳至显存写入步骤

; 颜色2：黑底蓝显（属性字节0CH：00001100）
set_color2:
    mov ah, 0CH          ; 高4位背景：黑色000；低4位前景：蓝色110
    jmp write_vram

; 写入显存：ax = 属性字节(ah) + 字符ASCII码(al)，每个字符占2字节
write_vram:
    mov es:[di], ax      ; 将字符和属性写入显存对应单元
    inc si               ; 字符串索引+1，指向 next 字符
    add di, 2            ; 显存偏移量+2，指向 next 字符位置
    jmp display_loop     ; 循环处理下一个字符

; 程序正常退出（DOS中断4C00H）
program_end:
    mov ax, 4C00H
    int 21H
code ends
end start  ; 明确程序入口，确保EMU8086正确加载