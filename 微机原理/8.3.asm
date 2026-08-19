data segment
msg db "this is first asm program-ya*******ao$"
len equ $ - msg ; 计算字符串实际长度
db 1000 DUP(0) ; 保留空间
ends

stack segment
dw 128 dup(0)
ends

code segment
start:
; 初始化数据段
mov ax, data
mov ds, ax

; 设置附加段为1000h
mov ax, 1000h
mov es, ax

; 第一次复制：按实际长度复制（按字节更准确）
mov si, offset msg ; 源偏移
mov di, 0          ; 目标偏移（1000:0000）
mov cx, len        ; 实际长度
copy1:
mov al, [si]
mov es:[di], al
inc si
inc di
loop copy1

; 第二次复制到1000:0100h
mov si, offset msg
mov di, 0100h      ; 目标偏移（1000:0100）
mov cx, len
copy2:
mov al, [si]
mov es:[di], al
inc si
inc di
loop copy2

; 切换DS到1000h，显示复制后的字符串（1000:0000）
mov ax, 1000h
mov ds, ax
mov dx, 0          ; 直接使用1000h段内的偏移0（而非offset msg）
mov ah, 9
int 21h

; 等待按键
mov ah, 1
int 21h

; 退出程序
mov ax, 4c00h
int 21h
code ends
end start

