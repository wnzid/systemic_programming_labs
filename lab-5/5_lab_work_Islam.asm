.model small                       ;use small memory model
.stack 100h                        ;reserve stack memory

.data
clock_title db 'DIGITAL CLOCK - MD NAHIDUL ISLAM','$'
clock_label db 'Elapsed time  : ','$'
seconds_label db 'Seconds passed: ','$'
name_label db 'Animated name : ','$'
exit_label db 'Press ESC to exit.','$'

clock_text db '00:00:00','$'        ;elapsed hours:minutes:seconds
seconds_text db '000000','$'        ;total elapsed seconds (6 digits)
name_source db 'Md Nahidul Islam'   ;letters to reveal one per second
name_length equ $ - name_source
name_text db name_length dup(' '),'$'
name_index db 0                   ;number of revealed characters
last_second db 0                  ;last DOS clock second

.code
main proc
    mov ax, @data                  ;initialize data segment
    mov ds, ax
    mov es, ax                     ;use data segment for name animation

    mov ax, 0003h                  ;set 80x25 text screen and clear it
    int 10h

    mov dh, 3                      ;display the title on row 4
    mov dl, 20
    lea si, clock_title
    call print_at

    mov dh, 7                      ;display elapsed time label
    mov dl, 19
    lea si, clock_label
    call print_at

    mov dh, 9                      ;display total seconds label
    mov dl, 19
    lea si, seconds_label
    call print_at

    mov dh, 11                     ;display animated name label
    mov dl, 19
    lea si, name_label
    call print_at

    mov dh, 15                     ;show how to close the program
    mov dl, 19
    lea si, exit_label
    call print_at

    call show_values               ;show zero at the start

    mov ah, 2ch                    ;read the current system clock
    int 21h
    mov last_second, dh            ;remember current seconds value

watch_time:
    mov ah, 01h                    ;check for a key without waiting
    int 16h
    jz check_time
    mov ah, 00h                    ;read the pressed key
    int 16h
    cmp al, 1bh                    ;exit when ESC is pressed
    je finish

check_time:
    mov ah, 2ch                    ;get system time (DH = seconds)
    int 21h
    cmp dh, last_second            ;check whether a new second began
    je watch_time
    mov last_second, dh

    call update_clock              ;increase HH:MM:SS by one second
    call update_seconds            ;increase total seconds by one
    call update_name               ;reveal the next name character
    call show_values               ;refresh displayed values
    jmp watch_time

finish:
    mov ax, 4c00h                  ;return control to DOS
    int 21h
main endp

print_at proc                       ;DH=row, DL=column, DS:SI=text
    push ax
    push bx
    push dx
    mov ah, 02h                    ;place cursor at row and column
    mov bh, 00h
    int 10h
    mov dx, si                     ;print the $-terminated text
    mov ah, 09h
    int 21h
    pop dx
    pop bx
    pop ax
    ret
print_at endp

show_values proc
    mov dh, 7                      ;update elapsed clock value
    mov dl, 35
    lea si, clock_text
    call print_at

    mov dh, 9                      ;update total seconds passed
    mov dl, 35
    lea si, seconds_text
    call print_at

    mov dh, 11                     ;update animated name
    mov dl, 35
    lea si, name_text
    call print_at
    ret
show_values endp

update_clock proc
    inc clock_text[7]              ;increase seconds units
    cmp clock_text[7], '9'
    jbe clock_done
    mov clock_text[7], '0'

    inc clock_text[6]              ;increase seconds tens
    cmp clock_text[6], '5'
    jbe clock_done
    mov clock_text[6], '0'

    inc clock_text[4]              ;increase minutes units
    cmp clock_text[4], '9'
    jbe clock_done
    mov clock_text[4], '0'

    inc clock_text[3]              ;increase minutes tens
    cmp clock_text[3], '5'
    jbe clock_done
    mov clock_text[3], '0'

    inc clock_text[1]              ;increase hours units
    cmp clock_text[1], '9'
    jbe clock_done
    mov clock_text[1], '0'

    inc clock_text[0]              ;increase hours tens (00 to 99)
    cmp clock_text[0], '9'
    jbe clock_done
    mov clock_text[0], '0'
clock_done:
    ret
update_clock endp

update_seconds proc
    push si
    mov si, 5                      ;start at rightmost digit
next_digit:
    inc seconds_text[si]           ;increase current decimal digit
    cmp seconds_text[si], '9'
    jbe seconds_done               ;stop if no carry is needed
    mov seconds_text[si], '0'      ;carry to the next digit on left
    dec si
    jns next_digit
seconds_done:
    pop si
    ret
update_seconds endp

update_name proc
    push ax
    push bx
    push cx
    push si
    push di

    xor bx, bx
    mov bl, name_index             ;get next name character position
    cmp bl, name_length
    jb reveal_letter

    lea di, name_text              ;restart animation after full name
    mov cx, name_length
    mov al, ' '
    rep stosb                       ;clear previously revealed name
    xor bx, bx

reveal_letter:
    lea si, name_source
    add si, bx                     ;select one character from name
    mov al, [si]
    lea di, name_text
    add di, bx
    mov [di], al                   ;show one more character
    inc bl
    mov name_index, bl

    pop di
    pop si
    pop cx
    pop bx
    pop ax
    ret
update_name endp

end main
