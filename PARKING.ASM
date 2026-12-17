;=====================================================================
;  SMART PARKING MANAGEMENT SYSTEM USING 8086 ASSEMBLY LANGUAGE
;---------------------------------------------------------------------
;  Bahria University - Department of Computer Science
;  Computer Architecture Lab - Complex Computing Problem (CCP) Project
;  Target      : EMU8086 (.COM style program, ORG 100h)
;  I/O         : Keyboard input and console output with DOS INT 21h
;
;  Menu        : 1) Vehicle Entry      2) Vehicle Exit
;                3) View Parking Status 4) View Fee Rules   5) Exit
;  Categories  : C = Car , B = Bike  (lower-case c / b also accepted)
;  Fees        : Car = Rs. 100 , Bike = Rs. 50 (fixed, simulated)
;  Capacity    : 10 vehicles. The occupied count always stays 0..10.
;
;  DOS INT 21h services used:
;    AH = 01h : read one key from keyboard WITH echo  -> AL = ASCII
;    AH = 02h : print the single character in DL
;    AH = 07h : read one key WITHOUT echo (used for "press any key")
;    AH = 09h : print a '$'-terminated string, DS:DX = its address
;    AH = 4Ch : terminate the program and return to DOS
;=====================================================================

ORG 100h                     ; .COM programs start at offset 100h

        JMP START            ; jump over the data area to the code

;=====================================================================
;                          DATA SECTION
;=====================================================================

; ---------- parking variables ----------
TOTAL_SLOTS  DB 10           ; total parking capacity (fixed at 10)
OCCUPIED     DB 0            ; number of occupied slots (0..10)
AVAILABLE    DB 10           ; available = TOTAL_SLOTS - OCCUPIED
CATEGORY     DB 0            ; selected category: 'C' = Car, 'B' = Bike
CHOICE       DB 0            ; menu choice typed by the user (ASCII)
CAR_FEE      DW 100          ; fixed parking charge for a Car (Rs.)
BIKE_FEE     DW 50           ; fixed parking charge for a Bike (Rs.)
FEE          DW 0            ; fee charged on the latest vehicle exit

; ---------- messages (every string ends with '$' for AH=09h) ----------
NEWLINE      DB 0Dh,0Ah,'$'

MSG_TITLE    DB 0Dh,0Ah,'==========================================',0Dh,0Ah
             DB '      SMART PARKING MANAGEMENT SYSTEM',0Dh,0Ah
             DB '==========================================',0Dh,0Ah,'$'

MSG_MENU     DB '  1) Vehicle Entry',0Dh,0Ah
             DB '  2) Vehicle Exit',0Dh,0Ah
             DB '  3) View Parking Status',0Dh,0Ah
             DB '  4) View Fee Rules',0Dh,0Ah
             DB '  5) Exit',0Dh,0Ah
             DB '------------------------------------------',0Dh,0Ah
             DB 'Enter your choice (1-5): $'

MSG_INVALID  DB 'Invalid choice! Please enter a number from 1 to 5.',0Dh,0Ah,'$'

MSG_CAT_IN   DB '--- VEHICLE ENTRY ---',0Dh,0Ah
             DB 'Enter vehicle category (C = Car, B = Bike): $'
MSG_CAT_OUT  DB '--- VEHICLE EXIT ---',0Dh,0Ah
             DB 'Enter vehicle category (C = Car, B = Bike): $'
MSG_BAD_CAT  DB 'Invalid category! Use C for Car or B for Bike.',0Dh,0Ah
             DB 'No change was made.',0Dh,0Ah,'$'

MSG_FULL     DB 'Parking Full! Entry rejected - all 10 slots are occupied.',0Dh,0Ah,'$'
MSG_CAR_IN   DB 'Car entered successfully. Slot allocated.',0Dh,0Ah,'$'
MSG_BIKE_IN  DB 'Bike entered successfully. Slot allocated.',0Dh,0Ah,'$'

MSG_EMPTY    DB 'Parking is empty! No vehicle to exit. Exit rejected.',0Dh,0Ah,'$'
MSG_CAR_OUT  DB 'Car exited successfully. Slot released.',0Dh,0Ah,'$'
MSG_BIKE_OUT DB 'Bike exited successfully. Slot released.',0Dh,0Ah,'$'
MSG_FEE      DB 'Parking Fee: Rs. $'

MSG_STATUS   DB '--- PARKING STATUS ---',0Dh,0Ah,'$'
MSG_TOTAL    DB 'Total Capacity  : $'
MSG_OCC      DB 'Occupied Slots  : $'
MSG_AVAIL    DB 'Available Slots : $'

MSG_RULES    DB '--- FEE RULES ---',0Dh,0Ah,'$'
MSG_R_CAR    DB 'Car  = Rs. $'
MSG_R_BIKE   DB 'Bike = Rs. $'

MSG_PAUSE    DB 0Dh,0Ah,'Press any key to return to the menu...$'
MSG_BYE      DB 'Thank you for using the Smart Parking System. Goodbye!',0Dh,0Ah,'$'

;=====================================================================
;                          CODE SECTION
;=====================================================================

START:
        ; ---------- initialization ----------
        MOV AX, CS           ; in a .COM program code and data share
        MOV DS, AX           ; one segment, so DS = CS

        MOV TOTAL_SLOTS, 10  ; capacity = 10
        MOV OCCUPIED, 0      ; no vehicle parked at start
        MOV AVAILABLE, 10    ; all 10 slots free at start

;---------------------------------------------------------------------
; MAIN MENU LOOP - shown again after every operation until choice 5
;---------------------------------------------------------------------
MAIN_MENU:
        MOV DX, OFFSET MSG_TITLE
        CALL PRINT_STR
        MOV DX, OFFSET MSG_MENU
        CALL PRINT_STR

        MOV AH, 01h          ; DOS: read one key with echo
        INT 21h              ; AL = ASCII code of the key
        MOV CHOICE, AL       ; save the choice in memory
        CALL PRINT_NL        ; move to a new line

        MOV AL, CHOICE       ; reload the choice (DOS calls change AL)

        CMP AL, '1'          ; choice 1 ?
        JNE CHECK_2
        JMP VEHICLE_ENTRY
CHECK_2:
        CMP AL, '2'          ; choice 2 ?
        JNE CHECK_3
        JMP VEHICLE_EXIT
CHECK_3:
        CMP AL, '3'          ; choice 3 ?
        JNE CHECK_4
        JMP VIEW_STATUS
CHECK_4:
        CMP AL, '4'          ; choice 4 ?
        JNE CHECK_5
        JMP VIEW_FEES
CHECK_5:
        CMP AL, '5'          ; choice 5 ?
        JNE INVALID_CHOICE
        JMP EXIT_PROGRAM

INVALID_CHOICE:              ; any other key is rejected
        MOV DX, OFFSET MSG_INVALID
        CALL PRINT_STR
        JMP RETURN_MENU

;---------------------------------------------------------------------
; OPTION 1 : VEHICLE ENTRY
;---------------------------------------------------------------------
VEHICLE_ENTRY:
        MOV DX, OFFSET MSG_CAT_IN
        CALL PRINT_STR
        CALL READ_CATEGORY   ; AL = 'C', 'B' or 0 (invalid)
        CMP AL, 0
        JNE ENTRY_CAT_OK
        MOV DX, OFFSET MSG_BAD_CAT   ; invalid category -> no change
        CALL PRINT_STR
        JMP RETURN_MENU

ENTRY_CAT_OK:
        MOV AL, OCCUPIED     ; AL = occupied slots
        CMP AL, TOTAL_SLOTS  ; occupied < 10 ?
        JB ENTRY_ALLOWED     ; yes -> a slot is free
        MOV DX, OFFSET MSG_FULL      ; no -> Parking Full
        CALL PRINT_STR
        CALL SHOW_STATUS     ; count is unchanged (stays 10)
        JMP RETURN_MENU

ENTRY_ALLOWED:
        INC OCCUPIED         ; occupied = occupied + 1
        CMP CATEGORY, 'C'    ; Car or Bike ?
        JNE ENTRY_BIKE
        MOV DX, OFFSET MSG_CAR_IN
        CALL PRINT_STR
        JMP ENTRY_DONE
ENTRY_BIKE:
        MOV DX, OFFSET MSG_BIKE_IN
        CALL PRINT_STR
ENTRY_DONE:
        CALL SHOW_STATUS     ; display the updated status
        JMP RETURN_MENU

;---------------------------------------------------------------------
; OPTION 2 : VEHICLE EXIT AND FEE CALCULATION
;---------------------------------------------------------------------
VEHICLE_EXIT:
        MOV DX, OFFSET MSG_CAT_OUT
        CALL PRINT_STR
        CALL READ_CATEGORY   ; AL = 'C', 'B' or 0 (invalid)
        CMP AL, 0
        JNE EXIT_CAT_OK
        MOV DX, OFFSET MSG_BAD_CAT   ; invalid category -> no change
        CALL PRINT_STR
        JMP RETURN_MENU

EXIT_CAT_OK:
        CMP OCCUPIED, 0      ; is any vehicle parked ?
        JA EXIT_ALLOWED      ; occupied > 0 -> exit is allowed
        MOV DX, OFFSET MSG_EMPTY     ; occupied = 0 -> reject
        CALL PRINT_STR
        CALL SHOW_STATUS     ; count is unchanged (stays 0)
        JMP RETURN_MENU

EXIT_ALLOWED:
        DEC OCCUPIED         ; occupied = occupied - 1
        CMP CATEGORY, 'C'    ; select the fee by category
        JNE EXIT_BIKE
        MOV AX, CAR_FEE      ; Car  -> Rs. 100
        MOV FEE, AX
        MOV DX, OFFSET MSG_CAR_OUT
        CALL PRINT_STR
        JMP EXIT_SHOW_FEE
EXIT_BIKE:
        MOV AX, BIKE_FEE     ; Bike -> Rs. 50
        MOV FEE, AX
        MOV DX, OFFSET MSG_BIKE_OUT
        CALL PRINT_STR
EXIT_SHOW_FEE:
        MOV DX, OFFSET MSG_FEE
        CALL PRINT_STR
        MOV AX, FEE          ; AX = fee to print
        CALL PRINT_NUM       ; prints 100 or 50 in decimal
        CALL PRINT_NL
        CALL SHOW_STATUS     ; display the updated status
        JMP RETURN_MENU

;---------------------------------------------------------------------
; OPTION 3 : VIEW PARKING STATUS
;---------------------------------------------------------------------
VIEW_STATUS:
        CALL SHOW_STATUS
        JMP RETURN_MENU

;---------------------------------------------------------------------
; OPTION 4 : VIEW FEE RULES
;---------------------------------------------------------------------
VIEW_FEES:
        MOV DX, OFFSET MSG_RULES
        CALL PRINT_STR
        MOV DX, OFFSET MSG_R_CAR
        CALL PRINT_STR
        MOV AX, CAR_FEE      ; 100
        CALL PRINT_NUM
        CALL PRINT_NL
        MOV DX, OFFSET MSG_R_BIKE
        CALL PRINT_STR
        MOV AX, BIKE_FEE     ; 50
        CALL PRINT_NUM
        CALL PRINT_NL
        JMP RETURN_MENU

;---------------------------------------------------------------------
; RETURN TO MENU - wait for a key, then loop back to the main menu
;---------------------------------------------------------------------
RETURN_MENU:
        MOV DX, OFFSET MSG_PAUSE
        CALL PRINT_STR
        MOV AH, 07h          ; DOS: read a key without echo
        INT 21h
        CALL PRINT_NL
        JMP MAIN_MENU        ; the menu loop repeats

;---------------------------------------------------------------------
; OPTION 5 : EXIT - terminate the program
;---------------------------------------------------------------------
EXIT_PROGRAM:
        MOV DX, OFFSET MSG_BYE
        CALL PRINT_STR
        MOV AH, 4Ch          ; DOS: terminate program
        MOV AL, 0            ; return code 0
        INT 21h

;=====================================================================
;                          PROCEDURES
;=====================================================================

;---------------------------------------------------------------------
; PRINT_STR : print the '$'-terminated string whose address is in DX
;---------------------------------------------------------------------
PRINT_STR PROC
        PUSH AX
        MOV AH, 09h          ; DOS: display string at DS:DX
        INT 21h
        POP AX
        RET
PRINT_STR ENDP

;---------------------------------------------------------------------
; PRINT_NL : move the cursor to the start of the next line
;---------------------------------------------------------------------
PRINT_NL PROC
        PUSH DX
        MOV DX, OFFSET NEWLINE
        CALL PRINT_STR
        POP DX
        RET
PRINT_NL ENDP

;---------------------------------------------------------------------
; READ_CATEGORY : read one key for the vehicle category
;   returns AL = 'C' for Car, 'B' for Bike, 0 for an invalid key
;   the result is also stored in the CATEGORY variable
;---------------------------------------------------------------------
READ_CATEGORY PROC
        MOV AH, 01h          ; DOS: read one key with echo
        INT 21h              ; AL = key
        CALL PRINT_NL        ; (keeps AX)
        CMP AL, 'C'
        JE CAT_CAR
        CMP AL, 'c'
        JE CAT_CAR
        CMP AL, 'B'
        JE CAT_BIKE
        CMP AL, 'b'
        JE CAT_BIKE
        MOV AL, 0            ; any other key is invalid
        MOV CATEGORY, AL
        RET
CAT_CAR:
        MOV AL, 'C'
        MOV CATEGORY, AL
        RET
CAT_BIKE:
        MOV AL, 'B'
        MOV CATEGORY, AL
        RET
READ_CATEGORY ENDP

;---------------------------------------------------------------------
; SHOW_STATUS : compute AVAILABLE = TOTAL_SLOTS - OCCUPIED and print
;               total, occupied and available slots
;---------------------------------------------------------------------
SHOW_STATUS PROC
        PUSH AX
        PUSH DX

        MOV AL, TOTAL_SLOTS  ; AL = 10
        SUB AL, OCCUPIED     ; AL = 10 - occupied
        MOV AVAILABLE, AL    ; store available slots

        MOV DX, OFFSET MSG_STATUS
        CALL PRINT_STR

        MOV DX, OFFSET MSG_TOTAL
        CALL PRINT_STR
        MOV AL, TOTAL_SLOTS
        MOV AH, 0            ; AX = total (8-bit value widened)
        CALL PRINT_NUM
        CALL PRINT_NL

        MOV DX, OFFSET MSG_OCC
        CALL PRINT_STR
        MOV AL, OCCUPIED
        MOV AH, 0
        CALL PRINT_NUM
        CALL PRINT_NL

        MOV DX, OFFSET MSG_AVAIL
        CALL PRINT_STR
        MOV AL, AVAILABLE
        MOV AH, 0
        CALL PRINT_NUM
        CALL PRINT_NL

        POP DX
        POP AX
        RET
SHOW_STATUS ENDP

;---------------------------------------------------------------------
; PRINT_NUM : print the unsigned number in AX in decimal (0..65535)
;   Method: divide by 10 repeatedly, PUSH each remainder (digit),
;   then POP and print the digits in the correct order.
;   e.g. 100 -> remainders 0,0,1 -> printed as 1,0,0
;---------------------------------------------------------------------
PRINT_NUM PROC
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX

        MOV BX, 10           ; divisor
        MOV CX, 0            ; digit counter
PN_DIVIDE:
        MOV DX, 0            ; DX:AX is the dividend, so clear DX
        DIV BX               ; AX = AX / 10 , DX = AX MOD 10
        PUSH DX              ; save the digit
        INC CX               ; count the digit
        CMP AX, 0            ; more digits left ?
        JNE PN_DIVIDE

PN_PRINT:
        POP DX               ; take digits back (most significant first)
        ADD DL, '0'          ; convert 0..9 to ASCII '0'..'9'
        MOV AH, 02h          ; DOS: print the character in DL
        INT 21h
        LOOP PN_PRINT        ; CX = CX - 1, repeat while CX <> 0

        POP DX
        POP CX
        POP BX
        POP AX
        RET
PRINT_NUM ENDP

END
