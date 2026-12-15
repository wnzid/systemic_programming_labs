.model small                  ;use the 16-bit DOS small memory model
.stack 100h                   ;reserve 256 bytes for the stack

.data                         ;start data segment

prompt db 'Enter directory name (1-8 letters/numbers): $'
invalidmsg db 13,10,'Invalid name. Use 1-8 letters, digits, _ or -.',13,10,'$'
direrror db 13,10,'Error: directory not created (it may already exist).',13,10,'$'
fileerror db 13,10,'Error: Nahidul.txt could not be created.',13,10,'$'
writeerror db 13,10,'Error: file data could not be written.',13,10,'$'
closeerror db 13,10,'Error: file could not be closed.',13,10,'$'
successmsg db 13,10,'Directory and Nahidul.txt created successfully.',13,10,'$'

;buffer stores the maximum length, actual length and typed characters
namebuffer db 32,0,32 dup(0)
filepath db 22 dup(0)       ;space for DIRNAME\Nahidul.txt and final zero
filesuffix db '\Nahidul.txt',0
filetext db 'Md Nahidul Islam',13,10
textlen equ $ - filetext
filehandle dw ?

.code                         ;start code segment

main proc                     ;start main procedure

    ;initialize ds to access program variables
    mov ax, @data
    mov ds, ax

readname:
    ;ask for a folder name and read it from the keyboard
    lea dx, prompt
    mov ah, 09h
    int 21h

    mov byte ptr [namebuffer+1], 0
    lea dx, namebuffer
    mov ah, 0ah
    int 21h

    ;accept only names between one and eight characters
    mov al, [namebuffer+1]
    cmp al, 1
    jb invalidname
    cmp al, 8
    ja invalidname

    ;check each character against DOS-compatible name characters
    mov si, offset namebuffer+2
    xor cx, cx
    mov cl, [namebuffer+1]

checkchar:
    mov al, [si]
    cmp al, '0'
    jb checkupper
    cmp al, '9'
    jbe nextchar

checkupper:
    cmp al, 'A'
    jb checklower
    cmp al, 'Z'
    jbe nextchar

checklower:
    cmp al, 'a'
    jb checkextra
    cmp al, 'z'
    jbe nextchar

checkextra:
    cmp al, '_'
    je nextchar
    cmp al, '-'
    jne invalidname

nextchar:
    inc si                       ;advance to the next input character
    loop checkchar               ;continue until the name has been checked

    ;terminate the typed directory name with an ASCII zero
    xor bx, bx
    mov bl, [namebuffer+1]
    mov byte ptr [namebuffer+bx+2], 0

    ;create the directory in the current DOS working directory
    mov dx, offset namebuffer+2
    mov ah, 39h
    int 21h
    jc directoryfailed          ;carry flag means a DOS error

    ;copy the folder name into the future file path
    mov si, offset namebuffer+2
    mov di, offset filepath

copydir:
    mov al, [si]
    cmp al, 0
    je appendsuffix
    mov [di], al
    inc si
    inc di
    jmp copydir

    ;append the backslash, filename and final ASCII zero
appendsuffix:
    mov si, offset filesuffix

copysuffix:
    mov al, [si]
    mov [di], al
    inc si
    inc di
    cmp al, 0
    jne copysuffix

    ;create Nahidul.txt inside the newly created directory
    mov dx, offset filepath
    xor cx, cx                   ;normal file attributes
    mov ah, 3ch
    int 21h
    jc filefailed
    mov filehandle, ax          ;save the returned file handle

    ;write the student's name inside the created text file
    mov bx, filehandle
    mov dx, offset filetext
    mov cx, textlen
    mov ah, 40h
    int 21h
    jc writefailed
    cmp ax, textlen             ;check that every byte was written
    jne writefailed

    ;close the file handle to save the written data
    mov bx, filehandle
    mov ah, 3eh
    int 21h
    jc closefailed

    ;show the successful completion message
    lea dx, successmsg
    mov ah, 09h
    int 21h
    jmp finish

invalidname:
    ;show allowed name rules and ask for new input
    lea dx, invalidmsg
    mov ah, 09h
    int 21h
    jmp readname

directoryfailed:
    ;report DOS directory creation failure
    lea dx, direrror
    mov ah, 09h
    int 21h
    jmp finish

filefailed:
    ;report DOS file creation failure
    lea dx, fileerror
    mov ah, 09h
    int 21h
    jmp finish

writefailed:
    ;close the open file even when writing fails
    mov bx, filehandle
    mov ah, 3eh
    int 21h
    lea dx, writeerror
    mov ah, 09h
    int 21h
    jmp finish

closefailed:
    ;report a file closing error
    lea dx, closeerror
    mov ah, 09h
    int 21h

finish:
    ;terminate the program and return control to DOS
    mov ax, 4c00h
    int 21h

main endp                      ;end main procedure
end main                       ;set the program entry point
