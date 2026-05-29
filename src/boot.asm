; ExploreOS Boot Loader
; Loads kernel from disk sectors 2+ to 0x7E00 and jumps to it

[bits 16]
[org 0x7C00]

start:
    ; Save boot drive number provided by BIOS in DL
    mov [boot_drive], dl

    ; Set up segments and stack
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    ; Print loading message
    mov si, loading_msg
    call print_string

    ; Load kernel (sectors 2-33 = 32 sectors = 16KB) to 0x7E00
    mov ah, 0x02          ; INT 13h function: read sectors
    mov al, 32            ; number of sectors to read
    xor ch, ch            ; cylinder 0
    mov cl, 2             ; start at sector 2 (1-based)
    xor dh, dh            ; head 0
    mov dl, [boot_drive]  ; boot drive
    mov bx, 0x7E00        ; load address (right after boot sector)
    int 0x13
    jc disk_error

    ; Jump to kernel
    jmp 0x0000:0x7E00

disk_error:
    mov si, err_msg
    call print_string
.hang:
    cli
    hlt
    jmp .hang

; ---------------------------------------------------------
; print_string: DS:SI -> null-terminated string
; ---------------------------------------------------------
print_string:
    lodsb
    or al, al
    jz .done
    mov ah, 0x0E
    mov bh, 0x00
    int 0x10
    jmp print_string
.done:
    ret

; ---------------------------------------------------------
; Data
; ---------------------------------------------------------
loading_msg: db "Loading ExploreOS...", 0x0D, 0x0A, 0
err_msg:     db "Disk read error!", 0
boot_drive:  db 0

; Boot sector padding and signature
times 510-($-$$) db 0
dw 0xAA55
