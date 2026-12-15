.model small                  ;use small memory model
.stack 100h                   ;reserve stack memory

.data                         ;start data segment

;student's name and surname
studentname db 'Md Nahidul','$'
studentsurname db 'Islam','$'

;five entered x coordinates are columns and y coordinates are rows
xcoords db 5 dup(?)
ycoords db 5 dup(?)

pairmsg db 'Pair $'
xprompt db ' - enter x coordinate (0-9): $'
yprompt db 'Enter y coordinate (0-9): $'
invalidmsg db 'Invalid value. Enter one digit from 0 to 9: $'
crlf db 13,10,'$'

;buffer accepts one digit and the final carriage return
inputbuffer db 2,0,2 dup(0)

.code                         ;start code segment

main proc                     ;start main procedure

    ;initialize the data segment
    mov ax, @data
    mov ds, ax

    ;read five pairs of single-digit x and y coordinates
    mov si, 0
    mov bl, 1
    mov cx, 5

readpairs:
    lea dx, pairmsg
    mov ah, 09h
    int 21h

    ;print the current pair number
    mov dl, bl
    add dl, '0'
    mov ah, 02h
    int 21h

    lea dx, xprompt
    mov ah, 09h
    int 21h
    call readdigit
    mov xcoords[si], al

    lea dx, yprompt
    mov ah, 09h
    int 21h
    call readdigit
    mov ycoords[si], al

    inc si
    inc bl
    loop readpairs

    ;set 80x25 text mode and clear the screen
    mov ax, 0003h
    int 10h

    ;modify each coordinate pair and print the surname
    mov si, 0
    mov cx, 5

printloop:
    mov dl, xcoords[si]       ;dl = x coordinate, column
    mov dh, ycoords[si]       ;dh = y coordinate, row

    ;select the required modification for the current pair
    cmp si, 0
    je firstpair
    cmp si, 1
    je secondpair
    cmp si, 2
    je printposition
    cmp si, 3
    je fourthpair

    ;5th pair: x + 20 and y + 10
    add dl, 20
    add dh, 10
    jmp printposition

firstpair:
    ;1st pair: y + 10
    add dh, 10
    jmp printposition

secondpair:
    ;2nd pair: x + 5
    add dl, 5
    jmp printposition

fourthpair:
    ;4th pair: y + 15
    add dh, 15

printposition:
    call setcursor

    ;print Islam at the modified coordinate
    lea dx, studentsurname
    mov ah, 09h
    int 21h

    inc si
    loop printloop

    ;terminate the program and return to MS-DOS
    mov ax, 4c00h
    int 21h

main endp                     ;end main procedure

;read one decimal digit from the keyboard
;the digit value 0-9 is returned in al
readdigit proc
    push bx
    push cx
    push dx

readagain:
    mov byte ptr [inputbuffer+1], 0
    lea dx, inputbuffer
    mov ah, 0ah
    int 21h

    ;move to the next line after keyboard input
    lea dx, crlf
    mov ah, 09h
    int 21h

    ;accept exactly one character from 0 to 9
    cmp byte ptr [inputbuffer+1], 1
    jne baddigit

    mov al, [inputbuffer+2]
    cmp al, '0'
    jb baddigit
    cmp al, '9'
    ja baddigit
    sub al, '0'

    pop dx
    pop cx
    pop bx
    ret

baddigit:
    lea dx, invalidmsg
    mov ah, 09h
    int 21h
    jmp readagain

readdigit endp

;place the cursor using zero-based row and column coordinates
setcursor proc
    push ax
    push bx

    mov ah, 02h
    mov bh, 00h
    int 10h

    pop bx
    pop ax
    ret
setcursor endp

end main                      ;end program
