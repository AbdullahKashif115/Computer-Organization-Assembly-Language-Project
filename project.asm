[org 0x100]

start:
    ; 1. Clear Screen
    mov ah, 00h
    mov al, 03h
    int 10h

    ; 2. Print Header
    mov si, msg_header
    mov bl, 0Bh         ; Light Cyan
    call print_string

    call print_newline

    ; 3. Simulate "System Scan" with Delays
    mov si, msg_scan
    mov bl, 07h         ; White
    call print_string

    ; Create a "Loading Bar" [##########]
    mov cx, 15          ; 15 blocks
    mov bl, 0Ah         ; Green blocks
load_loop:
    mov al, 219         ; ASCII code for a solid block █
    call print_char
    call delay          ; Wait a bit so it's not instant
    loop load_loop

    call print_newline
    call print_newline

    ; 4. Final Success Message
    mov si, msg_ready
    mov bl, 0Eh         ; Yellow
    call print_string

    call print_newline

    ; 5. Wait for User
    mov si, msg_exit
    mov bl, 08h         ; Dark Grey
    call print_string

    mov ah, 00h         ; Wait for key
    int 16h

    mov ax, 4C00h       ; Back to DOS
    int 21h

; --- FUNCTIONS ---

print_string:
    lodsb
    test al, al
    jz .done
    call print_char
    jmp print_string
.done:
    ret

print_char:
    push cx
    mov ah, 09h         ; Write char/attribute
    mov bh, 0
    mov cx, 1
    int 10h
    
    ; Move cursor
    mov ah, 03h
    int 10h
    inc dl
    mov ah, 02h
    int 10h
    pop cx
    ret

print_newline:
    mov ah, 03h
    int 10h
    inc dh
    mov dl, 0
    mov ah, 02h
    int 10h
    ret

delay:
    push cx
    mov cx, 03h         ; Outer loop
.outer:
    push cx
    mov cx, 0FFFFh      ; Inner loop (max value)
.inner:
    loop .inner
    pop cx
    loop .outer
    pop cx
    ret

; --- DATA ---
msg_header db "--- ACME BIOS v1.0 READY ---", 0
msg_scan   db "Scanning System Memory: ", 0
msg_ready  db "System Booted Successfully!", 0
msg_exit   db "Press any key to shutdown...", 0