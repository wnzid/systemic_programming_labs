.386
.model flat, stdcall
option casemap:none

; Windows API function declarations
GetModuleHandleA proto :dword
ExitProcess proto :dword
GetLastError proto

RegisterClassExA proto :dword
CreateWindowExA proto :dword,:dword,:dword,:dword,:dword,:dword,
                      :dword,:dword,:dword,:dword,:dword,:dword
DefWindowProcA proto :dword,:dword,:dword,:dword
ShowWindow proto :dword,:dword
UpdateWindow proto :dword
GetMessageA proto :dword,:dword,:dword,:dword
TranslateMessage proto :dword
DispatchMessageA proto :dword
PostQuitMessage proto :dword
LoadCursorA proto :dword,:dword
LoadIconA proto :dword,:dword
MessageBoxA proto :dword,:dword,:dword,:dword
IsDlgButtonChecked proto :dword,:dword
lstrcpyA proto :dword,:dword
lstrcatA proto :dword,:dword

includelib kernel32.lib
includelib user32.lib

; Windows constants
NULL                equ 0
WM_CREATE           equ 0001h
WM_DESTROY          equ 0002h
WM_COMMAND          equ 0111h

WS_VISIBLE          equ 10000000h
WS_CHILD            equ 40000000h
WS_GROUP            equ 00020000h
WS_TABSTOP          equ 00010000h
WS_CAPTION          equ 00c00000h
WS_SYSMENU          equ 00080000h
WS_MINIMIZEBOX      equ 00020000h

BS_AUTORADIOBUTTON  equ 9
BS_PUSHBUTTON       equ 0
BST_CHECKED         equ 1

MB_OK               equ 0
MB_ICONINFORMATION  equ 40h
MB_ICONWARNING      equ 30h

SW_SHOWNORMAL       equ 1
CW_USEDEFAULT       equ 80000000h
IDC_ARROW           equ 32512
IDI_APPLICATION     equ 32512
COLOR_WINDOW        equ 5

; Component identification numbers
FIRST_RADIO         equ 101
CONFIRM_BUTTON      equ 201

; Window class structure
WNDCLASSEX struct
    cbSize          dd ?
    style           dd ?
    lpfnWndProc      dd ?
    cbClsExtra      dd ?
    cbWndExtra      dd ?
    hInstance       dd ?
    hIcon           dd ?
    hCursor         dd ?
    hbrBackground   dd ?
    lpszMenuName    dd ?
    lpszClassName   dd ?
    hIconSm         dd ?
WNDCLASSEX ends

; Windows message structure
MSG struct
    hwnd            dd ?
    message         dd ?
    wParam          dd ?
    lParam          dd ?
    time            dd ?
    ptX             dd ?
    ptY             dd ?
    lPrivate        dd ?
MSG ends

WndProc proto :dword,:dword,:dword,:dword

.data

className       db "CountryWindow",0
windowTitle     db "Favorite Country",0

staticClass     db "STATIC",0
buttonClass     db "BUTTON",0

instruction     db "Choose your favorite country:",0
buttonText      db "Confirm",0

country1        db "Bangladesh",0
country2        db "Lithuania",0
country3        db "Germany",0
country4        db "Japan",0
country5        db "Canada",0
country6        db "Italy",0
country7        db "Australia",0

; Array containing addresses of country names
countries       dd offset country1
                dd offset country2
                dd offset country3
                dd offset country4
                dd offset country5
                dd offset country6
                dd offset country7

popupTitle      db "Selected Country",0
popupText       db "Your favorite country is: ",0

warningTitle    db "Warning",0
warningText     db "Please select a country first.",0

errorTitle      db "Application Error",0
errorText       db "Unable to initialize the window.",0

resultBuffer    db 128 dup(0)

.data?

hInstance       dd ?
hMainWnd        dd ?
wc              WNDCLASSEX <>
msg             MSG <>

.code

start:

    ; Obtain the application instance
    invoke GetModuleHandleA, NULL
    mov hInstance, eax

    ; Initialize the window class
    mov wc.cbSize, sizeof WNDCLASSEX
    mov wc.style, 0
    mov wc.lpfnWndProc, offset WndProc
    mov wc.cbClsExtra, 0
    mov wc.cbWndExtra, 0

    mov eax, hInstance
    mov wc.hInstance, eax

    mov wc.hbrBackground, COLOR_WINDOW + 1
    mov wc.lpszMenuName, NULL
    mov wc.lpszClassName, offset className

    ; Load the default icon
    invoke LoadIconA, NULL, IDI_APPLICATION
    mov wc.hIcon, eax
    mov wc.hIconSm, eax

    ; Load the standard mouse cursor
    invoke LoadCursorA, NULL, IDC_ARROW
    mov wc.hCursor, eax

    ; Register the window class
    invoke RegisterClassExA, addr wc

    cmp eax, 0
    je initializationError

    ; Create the main application window
    invoke CreateWindowExA, NULL,
           addr className,
           addr windowTitle,
           WS_CAPTION or WS_SYSMENU or WS_MINIMIZEBOX,
           CW_USEDEFAULT, CW_USEDEFAULT,
           380, 390,
           NULL, NULL, hInstance, NULL

    cmp eax, 0
    je initializationError

    mov hMainWnd, eax

    ; Display the main window
    invoke ShowWindow, hMainWnd, SW_SHOWNORMAL
    invoke UpdateWindow, hMainWnd

messageLoop:

    ; Retrieve messages from the Windows message queue
    invoke GetMessageA, addr msg, NULL, 0, 0

    cmp eax, 0
    je endProgram

    cmp eax, -1
    je messageError

    ; Translate and dispatch the received message
    invoke TranslateMessage, addr msg
    invoke DispatchMessageA, addr msg

    jmp messageLoop

endProgram:

    ; Terminate the application
    invoke ExitProcess, msg.wParam

messageError:

    invoke ExitProcess, 1

initializationError:

    ; Display an error if window creation fails
    invoke MessageBoxA, NULL,
           addr errorText,
           addr errorTitle,
           MB_OK or MB_ICONWARNING

    invoke ExitProcess, 1


; Procedure for processing window messages
WndProc proc uses ebx esi edi,
    hWnd:dword, uMsg:dword, wParam:dword, lParam:dword

    local yPos:dword
    local radioID:dword
    local buttonStyle:dword

    mov eax, uMsg

    .if eax == WM_CREATE

        ; Create the instruction label
        invoke CreateWindowExA, NULL,
               addr staticClass,
               addr instruction,
               WS_CHILD or WS_VISIBLE,
               25, 20, 320, 25,
               hWnd, NULL, hInstance, NULL

        ; Initialize the country loop
        mov esi, 0
        mov yPos, 55
        mov radioID, FIRST_RADIO

        .while esi < 7

            ; Obtain the country name from the array
            mov ebx, countries[esi*4]

            ; Set the radio button style
            mov buttonStyle, WS_CHILD or WS_VISIBLE or BS_AUTORADIOBUTTON

            ; Start a new group at the first radio button
            .if esi == 0
                or buttonStyle, WS_GROUP or WS_TABSTOP
            .endif

            ; Create a radio button for the country
            invoke CreateWindowExA, NULL,
                   addr buttonClass,
                   ebx,
                   buttonStyle,
                   35, yPos, 280, 25,
                   hWnd, radioID, hInstance, NULL

            ; Prepare the next country and position
            inc esi
            inc radioID
            add yPos, 30

        .endw

        ; Create the confirmation button
        invoke CreateWindowExA, NULL,
               addr buttonClass,
               addr buttonText,
               WS_CHILD or WS_VISIBLE or BS_PUSHBUTTON or WS_GROUP or WS_TABSTOP,
               110, 285, 140, 35,
               hWnd, CONFIRM_BUTTON, hInstance, NULL

    .elseif eax == WM_COMMAND

        ; Extract the component identification number
        mov eax, wParam
        and eax, 0ffffh

        ; Check whether the confirmation button was pressed
        .if eax == CONFIRM_BUTTON

            mov esi, 0
            mov radioID, FIRST_RADIO

            ; Search for the selected radio button
            .while esi < 7

                invoke IsDlgButtonChecked, hWnd, radioID

                .if eax == BST_CHECKED

                    ; Copy the initial message into the buffer
                    invoke lstrcpyA, addr resultBuffer,
                                     addr popupText

                    ; Obtain the selected country name
                    mov ebx, countries[esi*4]

                    ; Append the country name to the message
                    invoke lstrcatA, addr resultBuffer, ebx

                    ; Display the selected country
                    invoke MessageBoxA, hWnd,
                           addr resultBuffer,
                           addr popupTitle,
                           MB_OK or MB_ICONINFORMATION

                    xor eax, eax
                    ret

                .endif

                ; Check the next radio button
                inc esi
                inc radioID

            .endw

            ; Display a warning if no country was selected
            invoke MessageBoxA, hWnd,
                   addr warningText,
                   addr warningTitle,
                   MB_OK or MB_ICONWARNING

        .endif

    .elseif eax == WM_DESTROY

        ; Send a message to terminate the application
        invoke PostQuitMessage, 0

    .else

        ; Process other standard Windows messages
        invoke DefWindowProcA, hWnd, uMsg, wParam, lParam
        ret

    .endif

    xor eax, eax
    ret

WndProc endp

end start