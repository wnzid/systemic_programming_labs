.model small                  ;use a separate code and data segment
.stack 100h                   ;reserve 256 bytes for the stack

.data

menu_text db 0dh,0ah,'DIRECTORY OPERATIONS',0dh,0ah
          db '1 - Clean (remove) directory',0dh,0ah
          db '2 - Rename directory',0dh,0ah
          db '3 - Create directory and Islam.txt',0dh,0ah
          db '4 - End program',0dh,0ah
          db 'Select 1-4: $'

clean_prompt db 0dh,0ah,'Directory path to clean: $'
old_prompt db 0dh,0ah,'Current directory path: $'
new_prompt db 0dh,0ah,'New directory path: $'
parent_prompt db 0dh,0ah,'Parent path (use . for current): $'
name_prompt db 0dh,0ah,'New directory name (DOS 8.3): $'

created_msg db 0dh,0ah,'Directory and Islam.txt created.$'
cleaned_msg db 0dh,0ah,'Directory removed.$'
renamed_msg db 0dh,0ah,'Directory renamed.$'
empty_msg db 0dh,0ah,'Input cannot be empty.$'
choice_msg db 0dh,0ah,'Invalid menu choice.$'
create_error db 0dh,0ah,'Creation failed; rollback attempted.$'
clean_error db 0dh,0ah,'Could not remove directory; other files may remain.$'
rename_error db 0dh,0ah,'Rename failed; check both paths.$'

;DOS buffered input: maximum size, typed length, and characters
menu_input db 3,0,3 dup(0)
clean_input db 80,0,80 dup(0)
old_input db 80,0,80 dup(0)
new_input db 80,0,80 dup(0)
parent_input db 64,0,64 dup(0)
name_input db 13,0,13 dup(0)

file_name db 'Islam.txt',0     ;file created in each new directory
file_data db 'Md Nahidul'     ;contents of Islam.txt
file_size equ $ - file_data

dir_path db 128 dup(0)       ;assembled directory path
file_path db 128 dup(0)      ;assembled file path
file_handle dw ?             ;handle returned by DOS function 3Ch

.code
main proc
    mov ax, @data             ;initialize DS and ES for DOS path calls
    mov ds, ax
    mov es, ax
    cld                       ;string instructions advance through arrays

show_menu:
    lea dx, menu_text
    call print_text
    lea dx, menu_input
    call read_input

    cmp byte ptr [menu_input+1], 1
    jne invalid_choice        ;only one menu digit is accepted
    mov al, [menu_input+2]
    cmp al, '1'
    je select_clean
    cmp al, '2'
    je select_rename
    cmp al, '3'
    je select_create
    cmp al, '4'
    je finish

invalid_choice:
    lea dx, choice_msg
    call print_text
    jmp show_menu

select_clean:
    call clean_directory
    jmp show_menu

select_rename:
    call rename_directory
    jmp show_menu

select_create:
    call create_directory
    jmp show_menu

finish:
    mov ax, 4c00h             ;terminate and return to DOS
    int 21h
main endp

;output a dollar-terminated string at DS:DX
print_text proc
    push ax
    mov ah, 09h
    int 21h
    pop ax
    ret
print_text endp

;read one DOS input buffer and replace its CR with zero
read_input proc
    push ax
    push bx
    push si
    mov si, dx
    mov ah, 0ah
    int 21h
    xor bx, bx
    mov bl, [si+1]            ;number of entered characters
    mov byte ptr [si+bx+2], 0 ;make the entered path ASCIIZ
    pop si
    pop bx
    pop ax
    ret
read_input endp

;copy an ASCIIZ string DS:SI to ES:DI; DI ends at its zero
copy_path proc
copy_next:
    lodsb
    stosb
    or al, al
    jnz copy_next
    dec di
    ret
copy_path endp

;remove an empty folder or its Islam.txt followed by the folder
clean_directory proc
    lea dx, clean_prompt
    call print_text
    lea dx, clean_input
    call read_input
    cmp byte ptr [clean_input+1], 0
    jne clean_start
    lea dx, empty_msg
    call print_text
    ret

clean_start:
    lea dx, clean_input+2
    mov ah, 3ah                ;remove directory if already empty
    int 21h
    jnc clean_ok

    ;if not empty, try deleting the task-generated Islam.txt only
    lea si, clean_input+2
    lea di, file_path
    call copy_path
    mov al, [di-1]
    cmp al, '\'
    je clean_append
    mov al, '\'
    stosb
clean_append:
    lea si, file_name
    call copy_path
    lea dx, file_path
    mov ah, 41h                ;delete only Islam.txt
    int 21h
    jc clean_failed

    lea dx, clean_input+2
    mov ah, 3ah                ;remove the now-empty directory
    int 21h
    jc clean_failed

clean_ok:
    lea dx, cleaned_msg
    call print_text
    ret
clean_failed:
    lea dx, clean_error
    call print_text
    ret
clean_directory endp

;rename a directory using its old and new DOS paths
rename_directory proc
    lea dx, old_prompt
    call print_text
    lea dx, old_input
    call read_input
    cmp byte ptr [old_input+1], 0
    je rename_empty

    lea dx, new_prompt
    call print_text
    lea dx, new_input
    call read_input
    cmp byte ptr [new_input+1], 0
    je rename_empty

    lea dx, old_input+2      ;DS:DX points to the existing directory
    lea di, new_input+2      ;ES:DI points to the new directory path
    mov ah, 56h
    int 21h
    jc rename_failed

    lea dx, renamed_msg
    call print_text
    ret
rename_empty:
    lea dx, empty_msg
    call print_text
    ret
rename_failed:
    lea dx, rename_error
    call print_text
    ret
rename_directory endp

;create a directory and write the student's name into Islam.txt
create_directory proc
    lea dx, parent_prompt
    call print_text
    lea dx, parent_input
    call read_input
    cmp byte ptr [parent_input+1], 0
    jne parent_valid
    jmp create_empty
parent_valid:
    lea dx, name_prompt
    call print_text
    lea dx, name_input
    call read_input
    cmp byte ptr [name_input+1], 0
    jne name_valid
    jmp create_empty
name_valid:
    ;construct parent\directory using string array addressing
    lea si, parent_input+2
    lea di, dir_path
    call copy_path
    mov al, [di-1]
    cmp al, '\'
    je append_directory
    mov al, '\'
    stosb
append_directory:
    lea si, name_input+2
    call copy_path

    lea dx, dir_path
    mov ah, 39h                ;create directory
    int 21h
    jnc directory_created
    jmp create_failed

directory_created:
    ;construct parent\directory\Islam.txt
    lea si, dir_path
    lea di, file_path
    call copy_path
    mov al, '\'
    stosb
    lea si, file_name
    call copy_path

    lea dx, file_path
    xor cx, cx                ;normal file attributes
    mov ah, 3ch                ;create the text file
    int 21h
    jc rollback_dir
    mov file_handle, ax

    mov bx, file_handle
    lea dx, file_data
    mov cx, file_size          ;write exactly the student's first name
    mov ah, 40h
    int 21h
    jc rollback_file
    cmp ax, file_size          ;detect a partial write
    jne rollback_file

    mov bx, file_handle
    mov ah, 3eh                ;close the file after writing
    int 21h
    jc rollback_paths

    lea dx, created_msg
    call print_text
    ret

rollback_file:
    mov bx, file_handle
    mov ah, 3eh                ;close before deleting an incomplete file
    int 21h
rollback_paths:
    lea dx, file_path
    mov ah, 41h                ;remove incomplete file
    int 21h
rollback_dir:
    lea dx, dir_path
    mov ah, 3ah                ;remove newly created directory
    int 21h
create_failed:
    lea dx, create_error
    call print_text
    ret
create_empty:
    lea dx, empty_msg
    call print_text
    ret
create_directory endp

end main
