; ExploreOS Kernel - Windows 11 Style Continuous Loading Ring
; 100 fixed dots forming a seamless ring with flowing grayscale

[bits 16]
[org 0x7E00]

; =========================================================
; Entry Point
; =========================================================
start:
    mov ax, 0x0013
    int 0x10

    call loading_animation
    call fade_out
    call show_logo
    call enter_system

.hang:
    cli
    hlt
    jmp .hang

; =========================================================
; loading_animation: continuous flowing ring, 5 seconds
; =========================================================
loading_animation:
    pusha
    call set_gray_palette     ; setup 100 grayscale colors at indices 16-115

    mov bp, 0                 ; phase (0-99)
    mov cx, 50                ; 50 frames * 1 tick (~100ms) = ~5s
.frame_loop:
    push cx

    ; Clear center area
    mov bx, 115
    mov dx, 55
    mov si, 90
    mov di, 90
    mov cl, 0x00              ; black
    call draw_rect

    ; Draw 150 flowing dots
    call draw_win11_ring

    call delay_1tick

    add bp, 3

    pop cx
    loop .frame_loop

    popa
    ret

; =========================================================
; set_gray_palette: setup 150 grayscale colors at indices 16-165
; Brightness: 63, 62, 61, ..., -86 (clamped to 0)
; =========================================================
set_gray_palette:
    pusha

    mov dx, 0x3C8
    mov al, 16
    out dx, al
    inc dx                    ; now DX = 0x3C9 (DAC data port)

    mov cx, 150
    mov bl, 63                ; start from white
.gray_loop:
    mov al, bl
    out dx, al                ; Red
    out dx, al                ; Green
    out dx, al                ; Blue
    dec bl
    cmp bl, 0
    jge .ok
    mov bl, 0                 ; clamp to black
.ok:
    loop .gray_loop

    popa
    ret

; =========================================================
; draw_win11_ring: 100 fixed dots forming seamless ring
; =========================================================
draw_win11_ring:
    pusha
    mov ax, 0xA000
    mov es, ax
    mov cx, 150               ; 150 dots
    xor si, si                ; dot index 0-149
.dot_loop:
    push cx
    push si

    ; color = 16 + ((si + bp) mod 150)
    mov ax, si
    add ax, bp
    xor dx, dx
    mov cx, 150
    div cx                    ; AX = quotient, DX = remainder
    mov bl, dl
    add bl, 16                ; base index 16

    ; Get dot position from table
    shl si, 1
    mov al, [win11_points + si]
    cbw
    add ax, 160               ; center x
    push ax
    mov al, [win11_points + si + 1]
    cbw
    add ax, 100               ; center y
    mov cx, ax                ; cx = y
    pop ax                    ; ax = x

    ; Calculate VGA address: di = y * 320 + x
    push bx
    mov bx, ax                ; bx = x
    mov ax, cx                ; ax = y
    mov cx, 320
    mul cx                    ; dx:ax = y * 320
    add ax, bx                ; ax = y * 320 + x
    mov di, ax
    pop bx

    ; Draw 3x3 block
    mov [es:di], bl
    mov [es:di+1], bl
    mov [es:di+2], bl
    mov [es:di+320], bl
    mov [es:di+321], bl
    mov [es:di+322], bl
    mov [es:di+640], bl
    mov [es:di+641], bl
    mov [es:di+642], bl

    pop si
    pop cx
    inc si
    loop .dot_loop

    popa
    ret

; =========================================================
; fade_out: instant black
; =========================================================
fade_out:
    pusha
    mov ax, 0xA000
    mov es, ax
    xor di, di
    mov al, 0x00
    mov cx, 64000
    rep stosb
    popa
    ret

; =========================================================
; show_logo: "ExploreOS" 3 seconds
; =========================================================
show_logo:
    pusha
    mov ax, 0xA000
    mov es, ax
    xor di, di
    mov al, 0x00
    mov cx, 64000
    rep stosb

    mov dh, 11
    mov dl, 15
    mov bh, 0x00
    mov ah, 0x02
    int 0x10

    mov si, title_str
.print:
    lodsb
    or al, al
    jz .done
    mov ah, 0x0E
    mov bh, 0x00
    mov bl, 0x0F
    int 0x10
    jmp .print
.done:
    call delay_3s
    popa
    ret

; =========================================================
; enter_system: Hello World + Welcome
; =========================================================
enter_system:
    pusha
    mov ax, 0xA000
    mov es, ax
    xor di, di
    mov al, 0x00
    mov cx, 64000
    rep stosb

    mov dh, 10
    mov dl, 14
    mov bh, 0x00
    mov ah, 0x02
    int 0x10
    mov si, hello_str
.print1:
    lodsb
    or al, al
    jz .done1
    mov ah, 0x0E
    mov bh, 0x00
    mov bl, 0x0F
    int 0x10
    jmp .print1
.done1:

    mov dh, 12
    mov dl, 9
    mov bh, 0x00
    mov ah, 0x02
    int 0x10
    mov si, welcome_str
.print2:
    lodsb
    or al, al
    jz .done2
    mov ah, 0x0E
    mov bh, 0x00
    mov bl, 0x0F
    int 0x10
    jmp .print2
.done2:

    popa
    ret

; =========================================================
; draw_rect: filled rectangle
; =========================================================
draw_rect:
    pusha
    mov [color_tmp], cl
    mov ax, 0xA000
    mov es, ax
    mov bp, di
.row_loop:
    cmp bp, 0
    je .done
    push si
    push bx
    push dx
    mov ax, dx
    mov cx, 320
    mul cx
    mov di, ax
    add di, bx
    mov al, [color_tmp]
    mov cx, si
    rep stosb
    pop dx
    pop bx
    pop si
    inc dx
    dec bp
    jmp .row_loop
.done:
    popa
    ret

; =========================================================
; Delays using BIOS clock (int 0x1A/ah=0x00)
; =========================================================
delay_1tick:
    push ax
    push bx
    push cx
    push dx
    mov ah, 0x00
    int 0x1A
    mov bx, dx
.wait:
    mov ah, 0x00
    int 0x1A
    sub dx, bx
    cmp dx, 1
    jb .wait
    pop dx
    pop cx
    pop bx
    pop ax
    ret

delay_3s:
    push ax
    push bx
    push cx
    push dx
    mov ah, 0x00
    int 0x1A
    mov bx, dx
.wait:
    mov ah, 0x00
    int 0x1A
    sub dx, bx
    cmp dx, 30          ; 30 ticks * ~100ms = ~3s
    jb .wait
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; =========================================================
; Data
; =========================================================
title_str:    db "ExploreOS", 0
hello_str:    db "Hello World!", 0
welcome_str:  db "Welcome to ExploreOS!", 0
color_tmp:    db 0

; 150 points on circle radius 40, center (0,0), 2.4-degree spacing
win11_points:
    db  40,   0
    db  40,   2
    db  40,   3
    db  40,   5
    db  39,   7
    db  39,   8
    db  39,  10
    db  38,  12
    db  38,  13
    db  37,  15
    db  37,  16
    db  36,  18
    db  35,  19
    db  34,  21
    db  33,  22
    db  32,  24
    db  31,  25
    db  30,  26
    db  29,  27
    db  28,  29
    db  27,  30
    db  25,  31
    db  24,  32
    db  23,  33
    db  21,  34
    db  20,  35
    db  19,  35
    db  17,  36
    db  16,  37
    db  14,  37
    db  12,  38
    db  11,  39
    db   9,  39
    db   7,  39
    db   6,  40
    db   4,  40
    db   3,  40
    db   1,  40
    db  -1,  40
    db  -3,  40
    db  -4,  40
    db  -6,  40
    db  -7,  39
    db  -9,  39
    db -11,  39
    db -12,  38
    db -14,  37
    db -16,  37
    db -17,  36
    db -19,  35
    db -20,  35
    db -21,  34
    db -23,  33
    db -24,  32
    db -25,  31
    db -27,  30
    db -28,  29
    db -29,  27
    db -30,  26
    db -31,  25
    db -32,  24
    db -33,  22
    db -34,  21
    db -35,  19
    db -36,  18
    db -37,  16
    db -37,  15
    db -38,  13
    db -38,  12
    db -39,  10
    db -39,   8
    db -39,   7
    db -40,   5
    db -40,   3
    db -40,   2
    db -40,   0
    db -40,  -2
    db -40,  -3
    db -40,  -5
    db -39,  -7
    db -39,  -8
    db -39, -10
    db -38, -12
    db -38, -13
    db -37, -15
    db -37, -16
    db -36, -18
    db -35, -19
    db -34, -21
    db -33, -22
    db -32, -24
    db -31, -25
    db -30, -26
    db -29, -27
    db -28, -29
    db -27, -30
    db -25, -31
    db -24, -32
    db -23, -33
    db -21, -34
    db -20, -35
    db -19, -35
    db -17, -36
    db -16, -37
    db -14, -37
    db -12, -38
    db -11, -39
    db  -9, -39
    db  -7, -39
    db  -6, -40
    db  -4, -40
    db  -3, -40
    db  -1, -40
    db   1, -40
    db   3, -40
    db   4, -40
    db   6, -40
    db   7, -39
    db   9, -39
    db  11, -39
    db  12, -38
    db  14, -37
    db  16, -37
    db  17, -36
    db  19, -35
    db  20, -35
    db  21, -34
    db  23, -33
    db  24, -32
    db  25, -31
    db  27, -30
    db  28, -29
    db  29, -27
    db  30, -26
    db  31, -25
    db  32, -24
    db  33, -22
    db  34, -21
    db  35, -19
    db  36, -18
    db  37, -16
    db  37, -15
    db  38, -13
    db  38, -12
    db  39, -10
    db  39,  -8
    db  39,  -7
    db  40,  -5
    db  40,  -3
    db  40,  -2
