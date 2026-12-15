.model small                  ;use small memory model
.stack 100h                   ;reserve 256 bytes for the stack

.data                         ;start data segment

;letters are kept in arrays so the first and last can be exchanged
studentname db 'Md Nahidul'
namelen equ $ - studentname
studentsurname db 'Islam'
surnamelen equ $ - studentsurname

titletext db 'LETTER SWAP ANIMATION'
titlelen equ $ - titletext
namelabel db 'NAME'
namelabellen equ $ - namelabel
surnamelabel db 'SURNAME'
surnamelabellen equ $ - surnamelabel
helptext db 'N - name  S - surname  E - exit'
helplen equ $ - helptext

;temporary values used for animating either word
wordaddress dw ?
wordlength db ?
wordrow db ?
wordcolumn db ?
firstletter db ?
lastletter db ?
frameindex db ?

.code                         ;start code segment

main proc                     ;start main procedure

    ;initialize the data segment for array access
    mov ax, @data
    mov ds, ax

    ;BIOS graphics mode 13h: 320x200 pixels, 256 colors (40x25 cells)
    mov ax, 0013h
    int 10h

    ;print the fixed screen labels and keyboard instructions
    mov si, offset titletext
    mov cx, titlelen
    mov dh, 2
    mov dl, 9
    call drawstring

    mov si, offset namelabel
    mov cx, namelabellen
    mov dh, 5
    mov dl, 18
    call drawstring

    mov si, offset surnamelabel
    mov cx, surnamelabellen
    mov dh, 14
    mov dl, 17
    call drawstring

    mov si, offset helptext
    mov cx, helplen
    mov dh, 22
    mov dl, 4
    call drawstring

    ;draw the two original words with space for animation tracks
    mov si, offset studentname
    mov cx, namelen
    mov dh, 7
    mov dl, 15
    call drawstring

    mov si, offset studentsurname
    mov cx, surnamelen
    mov dh, 16
    mov dl, 17
    call drawstring

readkey:
    ;DOS function 08h waits for a character without displaying it
    mov ah, 08h
    int 21h

    ;conditional jumps choose which word to animate, or exit
    cmp al, 'E'
    je finish
    cmp al, 'e'
    je finish
    cmp al, 'N'
    je swapname
    cmp al, 'n'
    je swapname
    cmp al, 'S'
    je swapsurname
    cmp al, 's'
    je swapsurname
    jmp readkey                  ;ignore all other keys

swapname:
    ;pass word address, length, row and column to animateword
    mov si, offset studentname
    mov cl, namelen
    mov dh, 7
    mov dl, 15
    call animateword
    jmp readkey

swapsurname:
    mov si, offset studentsurname
    mov cl, surnamelen
    mov dh, 16
    mov dl, 17
    call animateword
    jmp readkey

finish:
    ;restore normal text mode before returning control to DOS
    mov ax, 0003h
    int 10h
    mov ax, 4c00h
    int 21h

main endp                     ;end main procedure

;draw CX characters from DS:SI, starting at row DH and column DL
;SI moves through an array, while LOOP counts the characters
drawstring proc
    push ax
    push cx
    push dx
    push si

nextletter:
    mov al, [si]               ;indirect addressing reads the next character
    call drawchar
    inc si                     ;advance to the next array element
    inc dl                     ;advance one character cell on screen
    loop nextletter

    pop si
    pop dx
    pop cx
    pop ax
    ret
drawstring endp

;draw AL in graphics mode at zero-based (DH, DL)
;BIOS 02h positions the cursor, and BIOS 09h draws one white glyph
drawchar proc
    push ax
    push bx
    push cx
    push dx

    push ax                    ;keep the character while setting the cursor
    mov ah, 02h
    mov bh, 00h                ;video page zero
    int 10h
    pop ax

    mov ah, 09h
    mov bh, 00h
    mov bl, 0fh                ;white foreground on black background
    mov cx, 1                 ;draw exactly one character
    int 10h

    pop dx
    pop cx
    pop bx
    pop ax
    ret
drawchar endp

;animate a word at DS:SI (length CL, row DH, column DL)
;first letter travels right above the word, last travels left below it
;the middle letters remain in their original screen positions
animateword proc
    push ax
    push bx
    push cx
    push dx
    push si

    ;save arguments and the two letters before moving them
    mov wordaddress, si
    mov wordlength, cl
    mov wordrow, dh
    mov wordcolumn, dl
    mov al, [si]
    mov firstletter, al
    xor bx, bx
    mov bl, cl
    dec bx
    mov al, [si+bx]            ;BX points to the last array element
    mov lastletter, al

    ;erase only the two endpoint characters on the original row
    mov al, ' '
    mov dh, wordrow
    mov dl, wordcolumn
    call drawchar
    mov dl, wordcolumn
    add dl, wordlength
    dec dl
    call drawchar

    mov frameindex, 0          ;start both characters at their old columns

animationframe:
    ;move the first letter right on the upper animation track
    mov al, firstletter
    mov dh, wordrow
    dec dh
    mov dl, wordcolumn
    add dl, frameindex
    call drawchar

    ;move the last letter left on the lower animation track
    mov al, lastletter
    mov dh, wordrow
    inc dh
    mov dl, wordcolumn
    add dl, wordlength
    dec dl
    sub dl, frameindex
    call drawchar

    call framedelay             ;leave both moving letters visible briefly

    ;clear the previous upper and lower animation positions
    mov al, ' '
    mov dh, wordrow
    dec dh
    mov dl, wordcolumn
    add dl, frameindex
    call drawchar

    mov dh, wordrow
    inc dh
    mov dl, wordcolumn
    add dl, wordlength
    dec dl
    sub dl, frameindex
    call drawchar

    inc frameindex              ;advance both letters by one column
    mov al, frameindex
    cmp al, wordlength          ;stop after the full word width
    jae animationdone
    jmp animationframe

animationdone:
    ;exchange the endpoint bytes in the original data array
    mov si, wordaddress
    mov al, lastletter
    mov [si], al
    xor bx, bx
    mov bl, wordlength
    dec bx
    mov al, firstletter
    mov [si+bx], al

    ;place the exchanged characters at their new endpoints
    mov al, lastletter
    mov dh, wordrow
    mov dl, wordcolumn
    call drawchar

    mov al, firstletter
    mov dh, wordrow
    mov dl, wordcolumn
    add dl, wordlength
    dec dl
    call drawchar

    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
animateword endp

;two short counted cycles keep animation visible and keyboard responsive
;EMU8086 is slower than a real processor, so long delays are avoided
framedelay proc
    push bx
    push cx

    mov bx, 2
waitouter:
    mov cx, 250
waitinner:
    loop waitinner
    dec bx
    jnz waitouter

    pop cx
    pop bx
    ret
framedelay endp

end main                      ;entry address is the main procedure
