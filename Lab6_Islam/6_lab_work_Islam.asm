title laboratory work 6 - coordinates (Islam)

include Irvine32.inc

.data

; messages for coordinate input
intro_msg byte "Enter five pairs of coordinates (x = row, y = column).",0dh,0ah,0
pair_msg byte "Pair ",0
row_msg byte " - x (row, 0-9): ",0
col_msg byte " - y (column, 0-9): ",0
error_msg byte "Invalid input! Enter one digit (0-9): ",0
end_msg byte "Press any key to exit.",0

; surname to display
surname byte "Islam",0

; input buffer
input_buffer byte 16 dup(0)

; arrays for five coordinate pairs
x_values byte 5 dup(0)
y_values byte 5 dup(0)

; required coordinate modifications
row_offsets byte 0,5,0,0,20
col_offsets byte 10,0,0,15,10

; console configuration
console_handle dword ?
console_size coord <80,40>
window_rect small_rect <0,0,79,32>

.code

main proc

    ; clear screen and display instructions
    call Clrscr

    mov edx,offset intro_msg
    call WriteString

    ; initialize pair counter
    mov esi,0

input_loop:

    ; display pair number
    mov edx,offset pair_msg
    call WriteString

    mov eax,esi
    inc eax
    call WriteDec

    ; read x coordinate
    mov edx,offset row_msg
    call WriteString

    call read_digit
    mov x_values[esi],al

    ; read y coordinate
    mov edx,offset col_msg
    call WriteString

    call read_digit
    mov y_values[esi],al

    ; repeat for five coordinate pairs
    inc esi
    cmp esi,5
    jb input_loop

    ; get console output handle
    invoke GetStdHandle,STD_OUTPUT_HANDLE
    mov console_handle,eax

    ; increase console buffer height
    invoke SetConsoleScreenBufferSize,console_handle,console_size

    ; attempt to display a taller console window
    invoke SetConsoleWindowInfo,console_handle,TRUE,addr window_rect

    ; clear screen before printing results
    call Clrscr

    mov esi,0

print_loop:

    ; calculate modified x coordinate (row)
    mov al,x_values[esi]
    add al,row_offsets[esi]
    mov dh,al

    ; calculate modified y coordinate (column)
    mov al,y_values[esi]
    add al,col_offsets[esi]
    mov dl,al

    ; move cursor to calculated position
    call Gotoxy

    ; print surname
    mov edx,offset surname
    call WriteString

    ; repeat five times
    inc esi
    cmp esi,5
    jb print_loop

    ; display completion message
    mov dh,32
    mov dl,0
    call Gotoxy

    mov edx,offset end_msg
    call WriteString

    ; wait for keypress
    call ReadChar

    exit

main endp


; procedure for reading one digit
read_digit proc

try_again:

    ; read input from keyboard
    mov edx,offset input_buffer
    mov ecx,15
    call ReadString

    ; check that input contains one character
    cmp eax,1
    jne invalid_digit

    ; check whether character is a digit
    mov al,input_buffer

    cmp al,'0'
    jb invalid_digit

    cmp al,'9'
    ja invalid_digit

    ; convert ASCII character into number
    sub al,'0'

    ret

invalid_digit:

    ; show error message
    mov edx,offset error_msg
    call WriteString

    jmp try_again

read_digit endp

end main