#start=led_display.exe# ; 调用LED虚拟面板程序
#make_bin#
assume cs:code

code segment
start:
    mov cx, 0001h        ; 延时参数1
    mov dx, 86A0h        ; 延时参数2
    mov ax, 0            ; 初始偶数从0开始
x1:
    out 199, ax          ; 向虚拟199端口输出当前偶数，LED显示
    ; 保存寄存器状态
    push ax
    push cx
    push dx
    ; 调用BIOS 15h 86h中断实现精确1秒延时
    mov ah, 86h
    int 15h
    ; 恢复寄存器状态
    pop dx
    pop cx
    pop ax
    
    add ax, 2            ; 切换到下一个偶数
    cmp ax, 100          ; 终止条件优化：ax>100时退出
    jbe x1               ; 小于等于100则继续循环
    hlt                  ; 程序暂停
code ends
end start                ; 新增：明确程序入口