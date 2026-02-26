SECTION .data
	t_greeting db "Palindrome Checker - Interactive Mode! <CTRL> + C to quit.", 10
	b_greeting equ $ - t_greeting
	t_strictPrompt db "Do you want strict mode 1) on, or 2) off? --> "
	b_strictPrompt equ $ - t_strictPrompt
	theNumberOne db "1", 10
	theNumberTwo db "2", 10
	t_stringDeclaration db "Phrase: ", 34
	b_stringDeclaration equ $ - t_stringDeclaration
	t_stringPrompt db 10, "> "
	b_stringPrompt equ $ - t_stringPrompt
	b_string equ 50 ; Input string buffer size
	t_stringDeclarationEnd db 34, 10
	b_stringDeclarationEnd equ $ - t_stringDeclarationEnd
	t_notPalindromes db "Not a palindrome.", 10
	b_notPalindromes equ $ - t_notPalindromes
	t_arePalindromes db "Is a palindrome.", 10
	b_arePalindromes equ $ - t_arePalindromes
	

SECTION .bss
	strictMode resb 2
	t_string resb 50 ; Input string buffer

bits 64
SECTION .text

global _start
_start:
	; Print out greeting
	mov eax, 4
	mov ebx, 1
	mov ecx, t_greeting
	mov edx, b_greeting
	int 0x80
	
	; Prompt the user if they want strict mode on
	mov eax, 4 ; Print message
	mov ebx, 1
	mov ecx, t_strictPrompt
	mov edx, b_strictPrompt
	int 0x80
	mov eax, 3 ; Get user input for strict mode, stores in strictMode
	mov ebx, 0
	mov ecx, strictMode
	mov edx, 2
	int 0x80
	

	stringPrompt:
	; Clear buffer
	mov eax, t_string
	clearByte:
		mov ebx, 0
		mov [eax], ebx
		inc eax
		cmp eax, t_string + b_string - 1
		jne clearByte

	; Prompts the user for the string
	mov eax, 4
	mov ebx, 1
	mov ecx, t_stringPrompt
	mov edx, b_stringPrompt
	int 0x80
	mov eax, 3
	mov ebx, 0
	mov ecx, t_string
	mov edx, b_string
	int 0x80
	
	; Scrub string of newline char
	mov eax, t_string
	newlineCheck:
		xor cl, cl
		mov cl, [eax]
		inc eax
		cmp cl, 10
		jne newlineCheck
		mov ebx, 0
		mov [eax - 1], ebx


	; Checks if strict mode on
	mov esi, strictMode
	mov edi, theNumberOne
	mov ecx, 2
	repe cmpsb
	jne compare
	
	compareWithStrict:
		; Print out string we are going to compare
		mov eax, 4	
		mov ebx, 1
		mov ecx, t_stringDeclaration
		mov edx, b_stringDeclaration
		int 0x80
		mov eax, 4
		mov ebx, 1
		mov ecx, t_string
		mov edx, b_string
		int 0x80
		mov eax, 4
		mov ebx, 1
		mov ecx, t_stringDeclarationEnd
		mov edx, b_stringDeclarationEnd
		int 0x80

		; Compare string to reversed version
		mov eax, t_string ; Moves address of string to eax
	
		mov ebx, eax	
		findStringEnd:
			inc ebx
			xor cl, cl
			mov cl, [ebx]
			mov dl, 0
			cmp cl, dl
			jne findStringEnd
		dec ebx	
	
		loopOne:
			xor cl, cl ; Clear cl
			xor dl, dl ; Clear dl
			mov cl, [eax] ; Moves char at eax to cl
			mov dl, [ebx] ; Moves char at ebx to dl
			cmp cl, dl ; Compares chars
			jne notPalindromes ; If not equal, jump out
			inc eax ; Increments pointer
			dec ebx	; Decrements pointer
			cmp eax, ebx ; Compares memory addresses
			je arePalindromes ; If equal, jump out
			jmp loopOne

		mov eax, 1
		mov ebx, 10
		int 0x80		

	compare:
		; Print out string we are going to compare
		mov eax, 4	
		mov ebx, 1
		mov ecx, t_stringDeclaration
		mov edx, b_stringDeclaration
		int 0x80
		mov eax, 4
		mov ebx, 1
		mov ecx, t_string
		mov edx, b_string
		int 0x80
		mov eax, 4
		mov ebx, 1
		mov ecx, t_stringDeclarationEnd
		mov edx, b_stringDeclarationEnd
		int 0x80

		; Compare string to reversed version
		mov eax, t_string ; Moves address of string to eax
		mov ebx, t_string + b_string - 1; Moves address of end of string to ebx
		loopTwo:
			; Lowercase are 97-122
			; Uppercase are 65-90
			isFirstCharValid:
				xor cl, cl
				mov cl, [eax]
				
				; If char < 65, it is invalid
				cmp cl, 65
				jl firstInvalid
				; Else if char <= 90, it is uppercase
				cmp cl, 90
				jle isSecondCharValid 
				; Else if char < 97, it is invalid
				cmp cl, 97
				jl firstInvalid
				; Else if char <= 122, it is valid
				cmp cl, 122
				jle isSecondCharValid
				; Else it is invalid
				firstInvalid:
					; If invalid, increment and repeat
					inc eax
					jmp isFirstCharValid

			isSecondCharValid:
				xor dl, dl
				mov dl, [ebx]
				
				; If char < 65, it is invalid
				cmp dl, 65
				jl secondInvalid
				; Else if char <= 90, it is valid
				cmp dl, 90
				jle validChar
				; Else if char < 97, it is invalid
				cmp dl, 97
				jl secondInvalid
				; Else if char <= 122, it is valid
				cmp dl, 122
				jle validChar
				; Else it is invalid
				secondInvalid:
					; If invalid, increment and repeat
					dec ebx
					jmp isSecondCharValid	
			validChar:
				mov cl, [eax] ; Moves char at eax to cl
				mov dl, [ebx] ; Moves char at ebx to dl
				or cl, 32 ; Converts to lowercase if not 
				or dl, 32 ; Converts to lowercase if not
				cmp cl, dl ; Compares chars
				jne notPalindromes ; If not equal, jump out
				inc eax ; Increments pointer
				dec ebx ; Decrements pointer
				cmp eax, ebx ; Compares memory addresses
				jge arePalindromes ; If equal, jump out
				jmp loopTwo

notPalindromes:
	; Print out message
	mov eax, 4
	mov ebx, 1
	mov ecx, t_notPalindromes
	mov edx, b_notPalindromes
	int 0x80	
	jmp stringPrompt

	; Exit program safely
	mov eax, 1
	mov ebx, 0
	int 0x80

arePalindromes:
	; Print out message
	mov eax, 4
	mov ebx, 1
	mov ecx, t_arePalindromes
	mov edx, b_arePalindromes
	int 0x80
	jmp stringPrompt	

programExit:
	; Exit program safely
	mov eax, 1
	mov ebx, 0
	int 0x80
