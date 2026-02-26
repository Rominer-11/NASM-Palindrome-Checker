Palindromes!

This tester has two modes: strict, and non-strict.
	Strict will test if a given string is a palindrome.
	Non-strict will do the same but will ignore non-letter characters and act as if uppercase and lowercase letters are the same.

The interactive executable allows for user input while the non-interactive executable does not.

To change the string you are testing on the non-interactive executable, you will need to directly modify it in the .asm file.
Once you have modified the string, you can re-assemble the program using the following:
	
	nasm -f elf64 palindrome_checker.asm && ld -o palindrome_checker.o

This will result in an ./a.out executable with the new string.
In order to perform the steps above, you will need an installation of NASM (the Netwide Assembler) running on a UNIX-based system.

Executable info:
	Assembled on GNU/Linux with kernel version 6.6.87.2, x86_64
