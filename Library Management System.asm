; Library Management System 
; Features:

; - Login system (Admin/User)

; - Add new book (Admin only)
; - View book list (Admin and User)
; - Search book (Admin and User)
;-  Issue Book (User only)
; - Return Book(user only)


.MODEL SMALL
.STACK 100H
.DATA



ISSUE_BOOK_TITLE DB 10, 13, 'Enter book title to issue: $'

ISSUE_BOOK_AUTHOR DB 10, 13, 'Enter author name to issue: $' 

RETURN_BOOK_TITLE DB 10, 13, 'Enter book title to return: $'

RETURN_BOOK_AUTHOR DB 10, 13, 'Enter author name to return: $'

BOOK_ISSUED_SUCCESS DB 10, 13, 'Book issued successfully $'
BOOK_RETURNED_SUCCESS DB 10, 13, 'Book returned successfully $'
BOOK_NOT_AVAILABLE DB 10, 13, 'Error: Book not available or not found!$'

BOOK_NOT_VALID_RETURN DB 10, 13, 'Error: Cannot return book. Book not found!$'

BOOK_ALREADY_ISSUED DB 10, 13, 'Error: You have already issued this book!$' 

BOOK_NOT_ISSUED DB 10, 13, 'Error: You have not issued this book!$'

; Track issued books (10 users can each issue up to 5 books)
MAX_ISSUED_BOOKS DW 5 ; Maximum books a user can issue
ISSUED_BOOKS DB 10 DUP(5 DUP(0)) ; User-book mapping (0 = not issued)
CURRENT_USER_INDEX DW 0 ; Current user index for tracking issued books




WELCOME_MSG DB 'Welcome to Library Management System$'
MAIN_MENU DB 10, 13, 10, 13, 'MAIN MENU', 10, 13
DB '1. Add New User', 10, 13
DB '2. Login', 10, 13
DB '3. Exit', 10, 13
DB 'Enter choice: $'
LOGIN_PROMPT DB 10, 13, 'Login (1-Admin, 2-User): $'
INVALID_CHOICE DB 10, 13, 'Invalid choice! Try again.$'
NO_USERS_MSG DB 10, 13, 'No users exist yet! Please add a user first.$'
EXIT_MSG DB 10, 13, 'Thank you for using the Library Management System. Goodbye!$'

ADMIN_MENU DB 10, 13, 10, 13, 'ADMIN MENU', 10, 13
DB '1. Add New Book', 10, 13
DB '2. View Book List', 10, 13
DB '3. Search Book', 10, 13
DB '4. Logout', 10, 13
DB 'Enter choice: $'
USER_MENU DB 10, 13, 10, 13, 'USER MENU', 10, 13
DB '1. View Book List', 10, 13
DB '2. Search Book', 10, 13 
DB '3. Issue Book', 10, 13       
DB '4. Return Book', 10, 13  
DB '5. Logout', 10, 13
DB 'Enter choice: $'
; Login credentials
ADMIN_PASS DB 'admin123', 0 ; Admin password
PASS_BUFFER DB 20 DUP(0) ; Buffer for password input
PASS_PROMPT DB 10, 13, 'Enter password: $'
USERNAME_PROMPT DB 10, 13, 'Enter username: $'
PASS_ERROR DB 10, 13, 'Incorrect username or password! Try again.$'
; User management
NEW_USER_NAME DB 10, 13, 'Enter new username (max 15 chars): $'
NEW_USER_PASS DB 10, 13, 'Enter new password (max 15 chars): $'
USER_SUCCESS DB 10, 13, 'User added successfully!$'
MAX_USERS DW 10 ; Maximum number of users
USER_COUNT DW 0 ; Current number of users (0 by default)
USERS DB 10 DUP(16 DUP(0)) ; User storage (16 bytes per user: 15 for name, 1 for null)
PASSWORDS DB 10 DUP(16 DUP(0)) ; Password storage
; Book management
NEW_BOOK_TITLE DB 10, 13, 'Enter book title (max 30 chars): $'
NEW_BOOK_AUTHOR DB 10, 13, 'Enter author name (max 20 chars): $'
NEW_BOOK_QTY DB 10, 13, 'Enter quantity: $'
BOOK_SUCCESS DB 10, 13, 'Book added successfully!$'
MAX_BOOKS DW 20 ; Maximum number of books
BOOK_COUNT DW 0 ; Current number of books
BOOKS DB 20 DUP(31 DUP(0)) ; Book storage (31 bytes per book: 30 for title, 1 for null)
AUTHORS DB 20 DUP(21 DUP(0)) ; Author storage
QUANTITIES DB 20 DUP(0) ; Book quantities 
; Book listing and searching
NO_BOOKS_MSG DB 10, 13, 'No books available in the library.$'
BOOK_LIST_HEADER DB 10, 13, 'BOOK LIST', 10, 13
DB '-----------------------------------------------', 10, 13
DB 'ID   TITLE   AUTHOR   QTY', 10, 13
DB '-----------------------------------------------$'
BOOK_ENTRY DB 10, 13, ' ', 0, 0, ' ', 0 ;  book entry display
BOOK_CONTINUE DB 10, 13, 'Press any key to continue...$'
SEARCH_PROMPT DB 10, 13, 'Enter book title to search: $'
BOOK_FOUND DB 10, 13, 'Book found:$'
BOOK_NOT_FOUND DB 10, 13, 'Book not found!$'   

AUTHOR_PRINT DB 10, 13, ' Author: $'  
QTY DB 10, 13, ' Qty: $'   
TITLE_print DB 10, 13, ' Title: $'  

ID_print DB 10, 13, ' ID: $'

; General purpose buffers
BUFFER DB 50 DUP(0) ; General input buffer
USERNAME_BUFFER DB 16 DUP(0) ; Buffer for username input
SEARCH_BUFFER DB 31 DUP(0) ; Buffer for search terms
NEWLINE DB 10, 13, '$'
; System state variables
IS_ADMIN DB 0 ; 1 if admin, 0 if user
CHOICE DB 0 ; Menu choice
; For number conversion
NUMBER_BUFFER DB 6 DUP(0)
.CODE
MAIN PROC
MOV AX, @DATA
MOV DS, AX
; Welcome message
LEA DX, WELCOME_MSG
CALL PRINT_STRING

; Main program loop
MAIN_MENU_DISPLAY:
LEA DX, MAIN_MENU
CALL PRINT_STRING
; Get user choice
CALL READ_CHAR
MOV CHOICE, AL
CMP CHOICE, '1'
JE ADD_USER_FROM_MAIN
CMP CHOICE, '2'
JE CHECK_USERS_EXIST
CMP CHOICE, '3'
JE EXIT_PROGRAM
; Invalid choice
LEA DX, INVALID_CHOICE
CALL PRINT_STRING
JMP MAIN_MENU_DISPLAY
CHECK_USERS_EXIST:
; Skip check and proceed to login screen
JMP LOGIN_SCREEN
LOGIN_SCREEN:
; Display login options
LEA DX, LOGIN_PROMPT
CALL PRINT_STRING
; Get user choice
CALL READ_CHAR
SUB AL, '0' ; Convert ASCII to number
; Validate choice
CMP AL, 1
JE ADMIN_LOGIN
CMP AL, 2
JE USER_LOGIN
; Invalid choice
LEA DX, INVALID_CHOICE
CALL PRINT_STRING
JMP LOGIN_SCREEN
ADMIN_LOGIN:
MOV IS_ADMIN, 1
LEA DX, PASS_PROMPT
CALL PRINT_STRING
; Get password
LEA DI, PASS_BUFFER
CALL READ_PASSWORD

; Compare with admin password
LEA SI, ADMIN_PASS
LEA DI, PASS_BUFFER
CALL COMPARE_STRINGS
JNE WRONG_PASSWORD
JMP ADMIN_MENU_DISPLAY
USER_LOGIN:
MOV IS_ADMIN, 0
; Check if any users exist
CMP USER_COUNT, 0
JE NO_USERS_FOR_LOGIN
; Get username
LEA DX, USERNAME_PROMPT
CALL PRINT_STRING
; Read username
LEA DI, USERNAME_BUFFER
MOV CX, 15 ; Max 15 chars
CALL READ_STRING
; Get password
LEA DX, PASS_PROMPT
CALL PRINT_STRING
; Get password
LEA DI, PASS_BUFFER
CALL READ_PASSWORD
; Find and verify user
CALL VERIFY_USER
CMP AL, 1 ; AL = 1 if user found and password matches
JNE WRONG_PASSWORD
JMP USER_MENU_DISPLAY  
 

MOV CURRENT_USER_INDEX, BX ; tracking issued books



NO_USERS_FOR_LOGIN:
LEA DX, NO_USERS_MSG
CALL PRINT_STRING
JMP LOGIN_SCREEN
WRONG_PASSWORD:
LEA DX, PASS_ERROR
CALL PRINT_STRING
JMP LOGIN_SCREEN
ADMIN_MENU_DISPLAY:
LEA DX, ADMIN_MENU
CALL PRINT_STRING
CALL READ_CHAR
MOV CHOICE, AL

CMP CHOICE, '1'
JE ADD_BOOK_PROCESS
CMP CHOICE, '2'
JE VIEW_BOOKS_ADMIN
CMP CHOICE, '3'
JE SEARCH_BOOK_ADMIN
CMP CHOICE, '4'
JE MAIN_MENU_DISPLAY
; Invalid choice
LEA DX, INVALID_CHOICE
CALL PRINT_STRING
JMP ADMIN_MENU_DISPLAY

USER_MENU_DISPLAY:
LEA DX, USER_MENU
CALL PRINT_STRING
CALL READ_CHAR
MOV CHOICE, AL
CMP CHOICE, '1'
JE VIEW_BOOKS_USER
CMP CHOICE, '2'
JE SEARCH_BOOK_USER 

CMP CHOICE, '3'   
JE ISSUE_BOOK_USER         
CMP CHOICE, '4'
JE RETURN_BOOK_USER        
CMP CHOICE, '5'   
JE MAIN_MENU_DISPLAY
; Invalid choice
LEA DX, INVALID_CHOICE
CALL PRINT_STRING
JMP USER_MENU_DISPLAY 

ISSUE_BOOK_USER:
CALL ISSUE_BOOK
JMP USER_MENU_DISPLAY

RETURN_BOOK_USER:
CALL RETURN_BOOK
JMP USER_MENU_DISPLAY

ADD_USER_FROM_MAIN:
CALL ADD_USER
JMP MAIN_MENU_DISPLAY
ADD_USER:
; Check if maximum users reached
MOV AX, USER_COUNT
CMP AX, MAX_USERS
JAE RETURN_FROM_ADD_USER ; If yes, return
; Get username
LEA DX, NEW_USER_NAME
CALL PRINT_STRING
; Calculate destination address for new user
MOV AX, USER_COUNT
MOV BX, 16 ; 16 bytes per user
MUL BX
LEA DI, USERS
ADD DI, AX
; Read username
MOV CX, 15 ; Max 15 chars
CALL READ_STRING
; Get password
LEA DX, NEW_USER_PASS
CALL PRINT_STRING
; Calculate destination address for password
MOV AX, USER_COUNT
MOV BX, 16 ; 16 bytes per password
MUL BX
LEA DI, PASSWORDS
ADD DI, AX
; Read password
MOV CX, 15 ; Max 15 chars
CALL READ_STRING
; Increment user count
INC USER_COUNT
; Display success message
LEA DX, USER_SUCCESS
CALL PRINT_STRING
RETURN_FROM_ADD_USER:
RET 


ADD_BOOK_PROCESS:
; Verify admin access
CMP IS_ADMIN, 1
JNE ADMIN_MENU_DISPLAY ; If not admin, go back to admin menu
; Check if maximum books reached
MOV AX, BOOK_COUNT
CMP AX, MAX_BOOKS
JAE ADMIN_MENU_DISPLAY ; If yes, go back to admin menu
;  book title
LEA DX, NEW_BOOK_TITLE
CALL PRINT_STRING

; Calculate destination address for new book
MOV AX, BOOK_COUNT
MOV BX, 31 ; 31 bytes per book
MUL BX
LEA DI, BOOKS
ADD DI, AX
; Read title
MOV CX, 30 ; Max 30 chars
CALL READ_STRING
; Get author name
LEA DX, NEW_BOOK_AUTHOR
CALL PRINT_STRING
; Calculate destination address for author
MOV AX, BOOK_COUNT
MOV BX, 21 ; 21 bytes per author
MUL BX
LEA DI, AUTHORS
ADD DI, AX
; Read author name
MOV CX, 20 ; Max 20 chars
CALL READ_STRING
; Get quantity
LEA DX, NEW_BOOK_QTY
CALL PRINT_STRING
CALL READ_NUMBER ; Read quantity into AL
; Store quantity
MOV BX, BOOK_COUNT
LEA DI, QUANTITIES
ADD DI, BX
MOV [DI], AL ; Store the quantity
; Increment book count
INC BOOK_COUNT
; Display success message
LEA DX, BOOK_SUCCESS
CALL PRINT_STRING
JMP ADMIN_MENU_DISPLAY
VIEW_BOOKS_ADMIN:
CALL VIEW_BOOKS
JMP ADMIN_MENU_DISPLAY
VIEW_BOOKS_USER:
CALL VIEW_BOOKS
JMP USER_MENU_DISPLAY
SEARCH_BOOK_ADMIN:
CALL SEARCH_BOOK
JMP ADMIN_MENU_DISPLAY
SEARCH_BOOK_USER:
CALL SEARCH_BOOK
JMP USER_MENU_DISPLAY
EXIT_PROGRAM:
LEA DX, EXIT_MSG
CALL PRINT_STRING
MOV AH, 4CH ; DOS function to exit program
INT 21H
MAIN ENDP
; 
; Procedure to print a string
PRINT_STRING PROC
MOV AH, 09H ; DOS function to print string
INT 21H
RET
PRINT_STRING ENDP
; Procedure to read a character
READ_CHAR PROC
MOV AH, 01H ; DOS function to read character
INT 21H
RET
READ_CHAR ENDP
; Procedure to read a string up to CX characters into DI
READ_STRING PROC
PUSH CX ; Save max length
PUSH DI ; Save destination pointer
MOV BX, DI ; Save start of buffer
READ_LOOP:
MOV AH, 01H ; DOS function to read character
INT 21H
CMP AL, 13 ; Check for Enter key
JE READ_DONE
MOV [DI], AL ; Store character
INC DI ; Move to next position
LOOP READ_LOOP ; Decrement CX and loop if not zero
READ_DONE:
MOV BYTE PTR [DI], 0 ; Null-terminate the string
POP DI ; Restore registers
POP CX
RET
READ_STRING ENDP
; Procedure to read a password (displays * for each character)
READ_PASSWORD PROC
PUSH DI ; Save destination pointer
MOV BX, DI ; Save start of buffer
MOV CX, 15 ; Max 15 chars for password
READ_PASS_LOOP:
MOV AH, 08H ; DOS function to read character without echo
INT 21H
CMP AL, 13 ; Check for Enter key
JE READ_PASS_DONE
MOV [DI], AL ; Store character
INC DI ; Move to next position
MOV DL, '*' ; Display asterisk
MOV AH, 02H
INT 21H
LOOP READ_PASS_LOOP ; Decrement CX and loop if not zero
READ_PASS_DONE:
MOV BYTE PTR [DI], 0 ; Null-terminate the string
POP DI ; Restore destination pointer
RET
READ_PASSWORD ENDP
; Procedure to compare null-terminated strings in SI and DI
; Sets ZF=1 if strings match, ZF=0 otherwise
COMPARE_STRINGS PROC
PUSH SI
PUSH DI
COMPARE_LOOP:
MOV AL, [SI] ; Get character from first string
MOV BL, [DI] ; Get character from second string
CMP AL, BL ; Compare characters
JNE COMPARE_MISMATCH ; Jump if not equal
CMP AL, 0 ; Check if end of string
JE COMPARE_MATCH ; If yes, strings match
INC SI 
INC DI
JMP COMPARE_LOOP
COMPARE_MISMATCH:
CMP AL, BL ; This will set ZF=0
JMP COMPARE_DONE
COMPARE_MATCH:
CMP AL, AL ; This will set ZF=1
COMPARE_DONE:
POP DI
POP SI
RET
COMPARE_STRINGS ENDP
;  to verify user login
;  USERNAME_BUFFER - username to check
; PASS_BUFFER - password to check
;  AL = 1 if user found and password matches, 0 otherwise
VERIFY_USER PROC
PUSH BX
PUSH CX
PUSH DX
PUSH SI
PUSH DI
MOV CX, USER_COUNT ; Number of users to check
CMP CX, 0 ; No users?
JE USER_NOT_FOUND
MOV BX, 0 ; Current user index
CHECK_NEXT_USER:
; Calculate address of current user
MOV AX, BX
MOV DX, 16 ; 16 bytes per user
MUL DX
; Check username
LEA SI, USERNAME_BUFFER
LEA DI, USERS
ADD DI, AX
CALL COMPARE_STRINGS
JNE USER_MISMATCH
; Username matches, check password
MOV AX, BX
MOV DX, 16 ; 16 bytes per password
MUL DX
LEA SI, PASS_BUFFER
LEA DI, PASSWORDS
ADD DI, AX
CALL COMPARE_STRINGS
JNE USER_MISMATCH
; Username and password match
MOV AL, 1
JMP VERIFY_DONE
USER_MISMATCH:
INC BX ; Try next user
LOOP CHECK_NEXT_USER
USER_NOT_FOUND:
MOV AL, 0 ; User not found or password mismatch
VERIFY_DONE:
POP DI
POP SI
POP DX
POP CX
POP BX
RET
VERIFY_USER ENDP
; Procedure to read a single-digit number (0-9)
; Output: AL = number
READ_NUMBER PROC
MOV AH, 01H ; DOS function to read character
INT 21H
SUB AL, '0' ; Convert ASCII to number
RET
READ_NUMBER ENDP
; Procedure to display a number in AL
DISPLAY_NUMBER PROC
PUSH AX
PUSH DX
ADD AL, '0' ; Convert number to ASCII
MOV DL, AL
MOV AH, 02H ; DOS function to display character
INT 21H
POP DX
POP AX
RET
DISPLAY_NUMBER ENDP
;  to view all books
VIEW_BOOKS PROC
PUSH AX
PUSH BX
PUSH CX
PUSH DX
PUSH SI
PUSH DI
; Check if there are any books
CMP BOOK_COUNT, 0
JE NO_BOOKS_TO_VIEW
; Display header
LEA DX, BOOK_LIST_HEADER
CALL PRINT_STRING
; Initialize counter
MOV CX, BOOK_COUNT
MOV BX, 0 ; Book index
VIEW_NEXT_BOOK:
; Display book ID (index + 1)
LEA DX, NEWLINE
CALL PRINT_STRING
MOV DL, ' '
MOV AH, 02H
INT 21H
MOV DL, ' '
MOV AH, 02H
INT 21H
MOV AL, BL
INC AL ; Display 1-based index
CALL DISPLAY_NUMBER
MOV DL, '.'
MOV AH, 02H
INT 21H
MOV DL, ' '
MOV AH, 02H
INT 21H
MOV DL, ' '
MOV AH, 02H
INT 21H
; Display book title
PUSH BX
MOV AX, BX
MOV BX, 31 ; 31 bytes per book
MUL BX
LEA SI, BOOKS
ADD SI, AX
; Display title with max length of 30 chars
MOV BX, 30 ; Max chars to display
DISPLAY_TITLE_LOOP:
MOV DL, [SI]
CMP DL, 0
JE TITLE_DONE
MOV AH, 02H
INT 21H
INC SI
DEC BX
JNZ DISPLAY_TITLE_LOOP
TITLE_DONE:
; Add padding spaces after title
TITLE_PADDING:
CMP BX, 0
JLE TITLE_PADDING_DONE
MOV DL, ' '
MOV AH, 02H
INT 21H
DEC BX
JMP TITLE_PADDING
TITLE_PADDING_DONE:
POP BX
; Display book author
PUSH BX
MOV AX, BX
MOV BX, 21 ; 21 bytes per author
MUL BX
LEA SI, AUTHORS
ADD SI, AX
; Display author with max length of 20 chars
MOV BX, 20 ; Max chars to display
DISPLAY_AUTHOR_LOOP:
MOV DL, [SI]
CMP DL, 0
JE AUTHOR_DONE
MOV AH, 02H
INT 21H
INC SI
DEC BX
JNZ DISPLAY_AUTHOR_LOOP
AUTHOR_DONE:
; Add padding spaces after author
AUTHOR_PADDING:
CMP BX, 0
JLE AUTHOR_PADDING_DONE
MOV DL, ' '
MOV AH, 02H
INT 21H
DEC BX
JMP AUTHOR_PADDING
AUTHOR_PADDING_DONE:
POP BX
; Display quantity
LEA DI, QUANTITIES
ADD DI, BX
MOV AL, [DI]
CALL DISPLAY_NUMBER
; Move to next book
INC BX
LOOP VIEW_NEXT_BOOK
JMP VIEW_BOOKS_DONE
NO_BOOKS_TO_VIEW:
LEA DX, NO_BOOKS_MSG
CALL PRINT_STRING
VIEW_BOOKS_DONE:
; Wait for key press
LEA DX, BOOK_CONTINUE
CALL PRINT_STRING
MOV AH, 01H
INT 21H
POP DI
POP SI
POP DX
POP CX
POP BX
POP AX
RET
VIEW_BOOKS ENDP
; Procedure to search for a book by title
SEARCH_BOOK PROC
PUSH AX
PUSH BX
PUSH CX
PUSH DX
PUSH SI
PUSH DI
; Check if there are any books
CMP BOOK_COUNT, 0
JE NO_BOOKS_TO_SEARCH
; Get search term
LEA DX, SEARCH_PROMPT
CALL PRINT_STRING
LEA DI, SEARCH_BUFFER
MOV CX, 30 ; Max 30 chars
CALL READ_STRING
; Initialize search
MOV CX, BOOK_COUNT
MOV BX, 0 ; Book index
MOV DL, 0 ; Found flag (0 = not found)
SEARCH_NEXT_BOOK:
; Calculate book address
PUSH BX
MOV AX, BX
MOV BX, 31 ; 31 bytes per book
MUL BX
LEA SI, BOOKS
ADD SI, AX
POP BX
; Compare with search term
PUSH BX
PUSH SI
LEA DI, SEARCH_BUFFER
CALL COMPARE_SUBSTRING
POP SI
POP BX
CMP AL, 1
JNE NOT_THIS_BOOK
; Book found
MOV DL, 1 ;  found flag
; book found message
LEA DX, BOOK_FOUND
CALL PRINT_STRING
;  book details

LEA DX, ID_LABEL
CALL PRINT_STRING
MOV AL, BL         

INC AL ; Display 1-based index
CALL DISPLAY_NUMBER 

; Display book title
LEA DX, TITLE_print
CALL PRINT_STRING

; Display title - Save BX first
PUSH BX
MOV AX, BX
MOV BX, 31 ; 31 bytes per book
MUL BX
LEA SI, BOOKS
ADD SI, AX
DISPLAY_FOUND_TITLE:
MOV DL, [SI]
CMP DL, 0
JE FOUND_TITLE_DONE
MOV AH, 02H
INT 21H
INC SI
JMP DISPLAY_FOUND_TITLE
FOUND_TITLE_DONE:
POP BX ; Restore BX for later use

LEA DX, AUTHOR_PRINT
CALL PRINT_STRING

; Display author name 
PUSH BX
MOV AX, BX
MOV BX, 21 ; 21 bytes per author
MUL BX
LEA SI, AUTHORS
ADD SI, AX
DISPLAY_FOUND_AUTHOR:
MOV DL, [SI]
CMP DL, 0
JE FOUND_AUTHOR_DONE
MOV AH, 02H
INT 21H
INC SI
JMP DISPLAY_FOUND_AUTHOR
FOUND_AUTHOR_DONE:
POP BX ; Restore BX

LEA DX, QTY
CALL PRINT_STRING

; load quantity
MOV SI, BX ;  BX directly as index to quantities array
LEA DI, QUANTITIES
ADD DI, SI ; Add index to quantities array base address
MOV AL, [DI] ;  quantity value
CALL DISPLAY_NUMBER ; Display it

JMP SEARCH_DONE

NOT_THIS_BOOK:
INC BX
LOOP SEARCH_NEXT_BOOK
; Check if any book was found
CMP DL, 1
JE SEARCH_DONE
LEA DX, BOOK_NOT_FOUND
CALL PRINT_STRING
JMP SEARCH_DONE
NO_BOOKS_TO_SEARCH:
LEA DX, NO_BOOKS_MSG
CALL PRINT_STRING
SEARCH_DONE:
; Wait for key press
LEA DX, BOOK_CONTINUE
CALL PRINT_STRING
MOV AH, 01H
INT 21H
POP DI
POP SI
POP DX
POP CX
POP BX
POP AX
RET
SEARCH_BOOK ENDP
;  check if a substring is contained in a string
;  SI = string to search in, DI = substring to find
;  AL = 1 if found, 0 otherwise
COMPARE_SUBSTRING PROC
PUSH BX
PUSH CX
PUSH DX
PUSH SI
PUSH DI
MOV BX, SI ; Save start of main string
MOV DX, DI ; Save start of substring
SUBSTRING_OUTER_LOOP:
MOV SI, BX ; Reset SI to current position 
MOV DI, DX ; Reset DI to start of substring
MOV CL, [DI] ;  first char of substring
CMP CL, 0 ;  if substring is empty
JE SUBSTRING_FOUND
CMP BYTE PTR [SI], 0 ;  if end  main string
JE SUBSTRING_NOT_FOUND
; Compare first character (case insensitive)
MOV AL, [SI]
CMP AL, CL
JNE SUBSTRING_NEXT_CHAR
; If first char matches, check rest of substring
PUSH SI
PUSH DI
SUBSTRING_INNER_LOOP:
INC SI
INC DI
MOV CL, [DI] ; Get next char of substring
CMP CL, 0 ; End of substring?
JE SUBSTRING_FOUND_INNER
CMP BYTE PTR [SI], 0 ; End of main string?
JE SUBSTRING_NOT_FOUND_INNER
MOV AL, [SI]
CMP AL, CL
JNE SUBSTRING_NOT_FOUND_INNER
JMP SUBSTRING_INNER_LOOP
SUBSTRING_FOUND_INNER:
POP DI
POP SI
JMP SUBSTRING_FOUND
SUBSTRING_NOT_FOUND_INNER:
POP DI
POP SI
SUBSTRING_NEXT_CHAR:
INC BX ; Move to next position in main string
JMP SUBSTRING_OUTER_LOOP
SUBSTRING_FOUND:
MOV AL, 1
JMP SUBSTRING_DONE
SUBSTRING_NOT_FOUND:
MOV AL, 0
SUBSTRING_DONE:
POP DI
POP SI
POP DX
POP CX
POP BX
RET
COMPARE_SUBSTRING ENDP 

; Procedure to issue a book by title and author
ISSUE_BOOK PROC
PUSH AX
PUSH BX
PUSH CX
PUSH DX
PUSH SI
PUSH DI

; Check if there are any books
CMP BOOK_COUNT, 0
JE NO_BOOKS_TO_ISSUE

; Get book title to issue
LEA DX, ISSUE_BOOK_TITLE
CALL PRINT_STRING
LEA DI, SEARCH_BUFFER
MOV CX, 30 ; Max 30 chars
CALL READ_STRING

; Get author name
LEA DX, ISSUE_BOOK_AUTHOR
CALL PRINT_STRING
LEA DI, BUFFER
MOV CX, 20 ; Max 20 chars
CALL READ_STRING

; Search for the book
MOV CX, BOOK_COUNT
MOV BX, 0 ; Book index
MOV DL, 0 ; Found flag (0 = not found)

ISSUE_SEARCH_NEXT_BOOK:
; Compare title
PUSH BX
MOV AX, BX
MOV BX, 31 ; 31 bytes per book
MUL BX
LEA SI, BOOKS
ADD SI, AX
LEA DI, SEARCH_BUFFER
CALL COMPARE_STRINGS
POP BX
JNE NOT_THIS_BOOK_ISSUE

; Compare author
PUSH BX
MOV AX, BX
MOV BX, 21 ; 21 bytes per author
MUL BX
LEA SI, AUTHORS
ADD SI, AX
LEA DI, BUFFER
CALL COMPARE_STRINGS
POP BX
JNE NOT_THIS_BOOK_ISSUE

; Book found, check if already issued by this user
PUSH BX
MOV AX, CURRENT_USER_INDEX
MOV BX, MAX_ISSUED_BOOKS
MUL BX
ADD AX, BX ; AX = user's issued books base index
LEA SI, ISSUED_BOOKS
ADD SI, AX
POP BX

; Check if this book is already issued
CMP BYTE PTR [SI+BX], 1
JE BOOK_ALREADY_ISSUED_ERROR

; Check if quantity > 0
LEA SI, QUANTITIES
ADD SI, BX
CMP BYTE PTR [SI], 0
JE BOOK_NOT_AVAILABLE_ERROR

; Mark book as issued
PUSH BX
MOV AX, CURRENT_USER_INDEX
MOV BX, MAX_ISSUED_BOOKS
MUL BX
ADD AX, BX ; AX = user's issued books base index
LEA SI, ISSUED_BOOKS
ADD SI, AX
POP BX
MOV BYTE PTR [SI+BX], 1

; Decrease quantity by 1
LEA SI, QUANTITIES
ADD SI, BX
DEC BYTE PTR [SI]

; Show success message
LEA DX, BOOK_ISSUED_SUCCESS
CALL PRINT_STRING
JMP ISSUE_BOOK_DONE

NOT_THIS_BOOK_ISSUE:
INC BX
LOOP ISSUE_SEARCH_NEXT_BOOK

; Book not found
LEA DX, BOOK_NOT_AVAILABLE
CALL PRINT_STRING
JMP ISSUE_BOOK_DONE

BOOK_ALREADY_ISSUED_ERROR:
LEA DX, BOOK_ALREADY_ISSUED
CALL PRINT_STRING
JMP ISSUE_BOOK_DONE

BOOK_NOT_AVAILABLE_ERROR:
LEA DX, BOOK_NOT_AVAILABLE
CALL PRINT_STRING
JMP ISSUE_BOOK_DONE

NO_BOOKS_TO_ISSUE:
LEA DX, NO_BOOKS_MSG
CALL PRINT_STRING

ISSUE_BOOK_DONE:
; Wait for key press
LEA DX, BOOK_CONTINUE
CALL PRINT_STRING
MOV AH, 01H
INT 21H

POP DI
POP SI
POP DX
POP CX
POP BX
POP AX
RET
ISSUE_BOOK ENDP

; Procedure to return a book by title and author
RETURN_BOOK PROC
PUSH AX
PUSH BX
PUSH CX
PUSH DX
PUSH SI
PUSH DI

; Check if there are any books
CMP BOOK_COUNT, 0
JE NO_BOOKS_TO_RETURN

; Get book title to return
LEA DX, RETURN_BOOK_TITLE
CALL PRINT_STRING
LEA DI, SEARCH_BUFFER
MOV CX, 30 ; Max 30 chars
CALL READ_STRING

; Get author name
LEA DX, RETURN_BOOK_AUTHOR
CALL PRINT_STRING
LEA DI, BUFFER
MOV CX, 20 ; Max 20 chars
CALL READ_STRING

; Search for the book
MOV CX, BOOK_COUNT
MOV BX, 0 ; Book index
MOV DL, 0 ; Found flag (0 = not found)

RETURN_SEARCH_NEXT_BOOK:
; Compare title
PUSH BX
MOV AX, BX
MOV BX, 31 ; 31 bytes per book
MUL BX
LEA SI, BOOKS
ADD SI, AX
LEA DI, SEARCH_BUFFER
CALL COMPARE_STRINGS
POP BX
JNE NOT_THIS_BOOK_RETURN

; Compare author
PUSH BX
MOV AX, BX
MOV BX, 21 ; 21 bytes per author
MUL BX
LEA SI, AUTHORS
ADD SI, AX
LEA DI, BUFFER
CALL COMPARE_STRINGS
POP BX
JNE NOT_THIS_BOOK_RETURN

; Book found, check if issued by this user
PUSH BX
MOV AX, CURRENT_USER_INDEX
MOV BX, MAX_ISSUED_BOOKS
MUL BX
ADD AX, BX ; AX = user's issued books base index
LEA SI, ISSUED_BOOKS
ADD SI, AX
POP BX

; Check if this book is issued
CMP BYTE PTR [SI+BX], 1
JNE BOOK_NOT_ISSUED_ERROR

; Mark book as returned
PUSH BX
MOV AX, CURRENT_USER_INDEX
MOV BX, MAX_ISSUED_BOOKS
MUL BX
ADD AX, BX ; AX = user's issued books base index
LEA SI, ISSUED_BOOKS
ADD SI, AX
POP BX
MOV BYTE PTR [SI+BX], 0

; Increase quantity by 1
LEA SI, QUANTITIES
ADD SI, BX
INC BYTE PTR [SI]

; Show success message
LEA DX, BOOK_RETURNED_SUCCESS
CALL PRINT_STRING
JMP RETURN_BOOK_DONE

NOT_THIS_BOOK_RETURN:
INC BX
LOOP RETURN_SEARCH_NEXT_BOOK

; Book not found
LEA DX, BOOK_NOT_VALID_RETURN
CALL PRINT_STRING
JMP RETURN_BOOK_DONE

BOOK_NOT_ISSUED_ERROR:
LEA DX, BOOK_NOT_ISSUED
CALL PRINT_STRING
JMP RETURN_BOOK_DONE

NO_BOOKS_TO_RETURN:
LEA DX, NO_BOOKS_MSG
CALL PRINT_STRING

RETURN_BOOK_DONE:
; Wait for key press
LEA DX, BOOK_CONTINUE
CALL PRINT_STRING
MOV AH, 01H
INT 21H

POP DI
POP SI
POP DX
POP CX
POP BX
POP AX
RET
RETURN_BOOK ENDP




END MAIN