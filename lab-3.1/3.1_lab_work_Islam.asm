.model small                  ;use small memory model
.stack 100h                   ;reserve 256 bytes for the stack

.data                         ;start data segment

studentname db 'Md Nahidul Islam' ;student's full name
letters db 'M','D','N'         ;first three letters of Md Nahidul (space omitted)

;5x7 bitmap rows for M, D and N; bit 4 is the leftmost pixel
patterns db 17,27,21,21,17,17,17  ;M
         db 30,17,17,17,17,17,30  ;D
         db 17,25,25,21,19,19,17  ;N

scalevalue dw 5               ;each bitmap pixel becomes a 5x5 square
startx dw 35                  ;first letter's left position
starty dw 65                  ;top position of all letters
lettergap dw 100              ;horizontal distance between letters
colorvalue db 11              ;light cyan pixel color

;temporary variables for nested drawing loops
rowbits dw 0
colcount dw 0
columnx dw 0
squarey dw 0
rowsleft dw 7

.code                         ;start code segment

main proc                     ;start main procedure
    mov ax, @data             ;initialize data segment
    mov ds, ax

    mov ax, 0013h             ;BIOS video mode 13h: 320x200, 256 colors
    int 10h                   ;switch from text mode to graphics mode

    lea si, patterns          ;SI points to the first bitmap row
    mov bp, startx            ;BP holds current letter's left coordinate
    mov di, 3                 ;draw exactly three letters

nextletter:
    mov bx, starty            ;BX is current bitmap row's screen y
    mov word ptr [rowsleft], 7 ;each letter contains seven bitmap rows

nextrow:
    mov al, [si]              ;indirect array access: read bitmap row
    inc si                    ;advance to next row in the array
    mov ah, 10h               ;test five bits, starting at bit 4
    mov cx, 5                 ;five bitmap columns per row
    mov word ptr [rowbits], ax ;save the row pattern and bit mask
    mov word ptr [colcount], cx
    mov word ptr [columnx], bp

nextcolumn:
    mov ax, [rowbits]         ;AL holds pattern; AH holds current mask
    test al, ah               ;check whether this bitmap pixel is set
    jz skippixel              ;zero bit means background remains black

    ;draw a square using BIOS pixel plotting and two nested cycles
    push bx
    mov word ptr [squarey], bx
    mov cx, scalevalue
pixelrow:
    push cx
    mov cx, scalevalue
    mov bx, [columnx]
pixelcolumn:
    push cx
    mov cx, bx                ;CX is pixel x coordinate
    mov dx, [squarey]         ;DX is pixel y coordinate
    mov ah, 0ch               ;BIOS write-pixel service
    mov al, colorvalue        ;AL selects the pixel color
    mov bh, 0                 ;graphics display page zero
    int 10h
    inc bx                    ;move one pixel to the right
    pop cx
    loop pixelcolumn
    inc word ptr [squarey]    ;move one pixel down
    pop cx
    loop pixelrow
    pop bx

skippixel:
    mov ax, [rowbits]
    shr ah, 1                 ;select next bitmap bit
    mov [rowbits], ax
    add word ptr [columnx], 5 ;move to next scaled bitmap column
    dec word ptr [colcount]
    jnz nextcolumn            ;repeat until all five bits are processed

    add bx, 5                 ;next scaled bitmap row
    dec word ptr [rowsleft]
    jnz nextrow

    add bp, lettergap         ;move to the next letter position
    dec di                    ;decrease letter counter
    jnz nextletter            ;draw next letter if any remain

finished:
    mov ah, 08h               ;DOS keyboard input without echo
    int 21h                   ;keep graphics visible until a key is pressed
    mov ax, 0003h             ;restore 80x25 text mode
    int 10h
    mov ax, 4c00h             ;DOS normal program termination
    int 21h
main endp


end main                      ;end program
