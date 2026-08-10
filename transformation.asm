	;; Tushar Passi - MT40575
	;; Sam Scott - BA23614

	;; This program will take user input for a number between 0 and 255
	;; Then the program takes a string which must be greater than 8 characters
	;; and must contain a vowel. If sum of the digits are odd, apply an XOR cipher
	;; to the string. Otherwise, reverse the string and convert the letter characters
	;; in the string to uppercase for characters whose ASCII values are divisible
	;; by the sum of the digits. 

	section .data

	askUserNum db "Enter a number between 0 and 255", 10, 0
	askUserNumLen equ $-askUserNum

	askUserStr db "Enter a string", 10, 0
	askUserStrLen equ $-askUserStr

	orgStrMsg db "Original string: "
	orgStrMsgLen equ $-orgStrMsg

	edtStrMsg db "Edited string: "
	edtStrMsgLen equ $-edtStrMsg

	newLine db 10		;just holds a new line character
	
	section .bss

	;;  for up to 3 digits + enter key
	num resb 4
	usrStr resb 256 
	editedStr resb 256
	key resb 3 
	
	section .text
	global main
	
main:
	mov rax, 1
	mov rdi, 1
	mov rsi, askUserNum
	mov rdx, askUserNumLen
	syscall

	mov rax, 0
	mov rdi, 0
	mov rsi, num
	mov rdx, 4
	syscall
	
checkNegNumber:
	xor r8, r8	;we can only use r8-r15 :)
	xor r9, r9
	xor r10, r10
	xor r11, r11
	xor al, al
	
	xor rcx, rcx
	mov r8, [num]
	mov rbx, 45		;45 is "-" in ascii
	
	;; first, check if first char is "-"
	;; if it is, it's not a valid number
	mov al, [num] 		;gets lower 8 bytes, so first character

	cmp al, "-"
	je requestNumAgain

	jmp digitCountCheck


requestNumAgain:
	mov rax, 1
	mov rdi, 1
	mov rsi, askUserNum
	mov rdx, askUserNumLen
	syscall

	mov rax, 0
	mov rdi, 0
	mov rsi, num
	mov rdx, 4
	syscall

	jmp checkNegNumber

digitCountCheck:
	mov al, [num+1]		;Check if 2nd character is a newline
	cmp al, 10
	je askForString

	mov al, [num+2]		;Check if 3rd character is a newline
	cmp al, 10
	je askForString 
	
	jmp checkHundreds	;Check hundreds place

checkHundreds:
	mov al, [num]		;If hundreds place is >2
	cmp al, 50
	jg requestNumAgain

	jmp checkTens		;Check tens place

checkTens:
	cmp al, 49		;If hundreds place is <=1
	jle checkNewLine

	mov al, [num+1]		;Check if tens place is >5
	cmp al, 53
	jg requestNumAgain

	jmp checkOnes		;Check ones place

checkOnes:
	cmp al, 52		;If tens place <= 4
	jle checkNewLine

	mov al, [num+2]		;Check if ones place is >5
	cmp al, 53
	jg requestNumAgain

	jmp checkNewLine

checkNewLine:
	mov al, [num+3]
	cmp al, 10		;Check 4th character for newline character
	jne requestNumAgain

	jmp askForString
	
askForString:
	mov rax, 1		;Prompts user for string
	mov rdi, 1
	mov rsi, askUserStr
	mov rdx, askUserStrLen
	syscall

	mov rax, 0
	mov rdi, 0
	mov rsi, usrStr
	mov rdx, 256
	syscall

	jmp checkStringLengthSetup

checkStringLengthSetup:
	xor rcx, rcx		;Reset counter
	jmp checkStringLength

checkStringLength:
	mov al, [usrStr+rcx]	;Checks if the current character is a newline
	cmp al, 10
	je askForString		;If the character is a newline and is character 0-7, reprompt

	inc rcx			;Increment counter (index of character being checked)
	cmp rcx, 9		;If it is the 8th character, longer than 8 so move on
	je checkForVowelsSetup

	jmp checkStringLength 	;Loop again

checkForVowelsSetup:
	xor rcx, rcx		;Reset counter
	jmp checkForVowels

checkForVowels:
	mov al, [usrStr+rcx]	;Check each character for a A e E i I o O u U
	cmp al, "a"		;If found, move on
	je sumDigits

	cmp al, "A"
	je sumDigits

	cmp al, "e"
	je sumDigits

	cmp al, "E"
	je sumDigits

	cmp al, "i"
	je sumDigits

	cmp al, "I"
	je sumDigits

	cmp al, "o"
	je sumDigits

	cmp al, "O"
	je sumDigits

	cmp al, "u"
	je sumDigits

	cmp al, "U"
	je sumDigits

	cmp al, 10		;If newline is encountered before a vowel, reprompt
	je askForString

	inc rcx			;Increment counter
	
	jmp checkForVowels	;Loop again

sumDigits:
	xor r8, r8 		;Clear r8 to store sum

	mov al, [num]		;Stores first character of num
	sub al, 48		;Converts from ASCII
	movzx rax, al
	add r8, rax		;Adds to r8

	mov al, [num+1]		;Stores second character of num
	cmp al, 10		;Checks if it is a newline
	je evenOrOdd		;If newline, move on
	sub al, 48		;Converts from ASCII
	movzx rax, al
	add r8, rax		;Adds to r8

	mov al, [num+2]		;Stores third character of num
	cmp al, 10		;Check if it is a newline
	je evenOrOdd		;If newline, move on
	sub al, 48		;Converts from ASCII
	movzx rax, al		
	add r8, rax		;Adds to r8

	jmp evenOrOdd

testSumDigits:
	cmp r8, 6
	jne askForString

	jmp endProgram

evenOrOdd:
	;; prints "Original String" message along with the og str
	mov rax, 1              
	mov rdi, 1
	mov rsi, orgStrMsg
	mov rdx, orgStrMsgLen
	syscall

	mov rax,1
	mov rdi,1
	mov rsi,usrStr
	mov rdx,256
	syscall

	mov rsi,usrStr		;rsi holds usrStr
	mov rdi,editedStr	;rdi holds editedStr
;;;  without doing r8b, we get lower 8 bits
	mov bl, r8b	; used for xor in xorCipher with al (same size necessity); stores key
	mov rcx,-1	; negative one as it goes to 0 immediately when in xorCipher/reverseString
	xor r10, r10	; will be used as a counter later
	
	mov r9, r8 		;Move r8 to r9;; r8 holds the key
	test r9, 1		;Logical comparison against 1
	jz countChars	  	;If 0 flag is on it's even
	
	jmp xorCipher 		;Else odd

xorCipher:
	inc rcx
	;; while (al != null){r9[i] = al}
	; stores first char of string in rsi
	mov al,byte[rsi+rcx] 	;rsi has usrStr
	cmp al, 0 		;meaning at end of string
	je displayStrCipher

	;; this will ignore spaces
	cmp al, 32
	je storeSpace
	
	xor al, bl 		; will do the xor cipher part
	mov byte[rdi+rcx], al 	; will store xor'ed value at proper pos in new string
	inc r10 		;r10 holds size of ciphered text
	jmp xorCipher

;; counts the space as a "char" even though we do nothing
;; so that when we print, the string prints well in displayStr
storeSpace:
	mov byte[rdi+r10], al
	inc r10
	jmp xorCipher

displayStrCipher:	
	xor r12, r12
	mov r12, rdi 		;r12 holds the cipheredText

	;; prints "Edited string: "
	mov rax, 1
	mov rdi, 1
	mov rsi, edtStrMsg
	mov rdx, edtStrMsgLen
	syscall

	;; prints the ciphered text
	mov rax,1
	mov rdi,1
	mov rsi, r12
	mov rdx, r10
	syscall

	;; prints a new line character
	mov rax,1
	mov rdi,1
	mov rsi,newLine
	mov rdx,1
	syscall
	
	jmp endProgram

;; counts characters in string
countChars:        
	cmp byte[rsi+r10], 0 	;meaning at end of string
	je reverseString
	inc r10
	jmp countChars
	
reverseString:
	;; we use r10 to know if we've reversed all chars without going out of bounds
	dec r10		      ;we start r10 at size of string
	; while (al != null){r9[i] = al[lastID]}
	;;  stores first char of string in rsi
	cmp r10, -1          ;meaning whole line has been read in
	jl displayStrReverse
	
	inc rcx
	movzx ax, byte[rsi+r10]	; dividend (char)
	mov bl, r8b		; key

	mov byte[rdi+rcx], al 	;will store data in cipherText
	
	mov dl, bl 		;move key to dl for division
	div dl
	cmp ah, 0 		; if 0, then was divisible
	je isDivisible	
	
	jmp reverseString

isDivisible:
	;; we only convert what's in 97 - 122 in ascii which are lowercase letters
	cmp byte[rdi+rcx], 97
	jl reverseString 	; don't convert if not in range

	cmp byte[rdi+rcx], 122
	jg reverseString 	; don't convert if not in range

	sub byte[rdi+rcx], 32	 ;converts to uppercase
	jmp reverseString

displayStrReverse:
	xor r13, r13
	mov r13, rdi	;r13 holds the reversedText

;;;  prints "Edited string: "
	mov rax, 1
	mov rdi, 1
	mov rsi, edtStrMsg
	mov rdx, edtStrMsgLen
	syscall

;;;  prints the Reversed text
	mov rax,1
	mov rdi,1
	mov rsi, r13
	mov rdx, rcx 		;we're doing rcx since r10 is what we decremented
	syscall

;;;  prints a new line character
	mov rax,1
	mov rdi,1
	mov rsi,newLine
	mov rdx,1
	syscall

        jmp endProgram
	
endProgram:
	mov rax,60
	xor rdi,rdi
	syscall

	
	
