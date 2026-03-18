.intel_syntax noprefix
.global main

.text
main :
    
    loop :
	//print the invite prompt 
	lea     rax, qword ptr [flag_str + rip]
	mov     qword ptr [to_print_addr + rip], rax
	mov	dword ptr [to_print_len + rip], 53
	call    write_str 
	
	//read the flag
	call	readi64
	jc	finish //exit if the number is to big
	mov	qword ptr [chosen_flag + rip], rax //save the flag	
	//move the chosen flag to rax to do cmp, cause at least one parameter should be a register
	mov	rax, qword ptr [chosen_flag + rip]
	
	cmp	rax, qword ptr [flag_quit + rip]
	jz	quit_bye
	
	//chek if the flag is 1 or 2
	cmp	rax, qword ptr [flag_r + rip]
	jz	continue
	cmp	rax, qword ptr [flag_w + rip]
	jz	continue
	
	jmp	bad_flag_jmp
	
	continue :
		//print the prompt to input the index
		lea     rax, qword ptr [index_str + rip]
		mov     qword ptr [to_print_addr + rip], rax
		mov	dword ptr [to_print_len + rip], 29
		call    write_str
		//read the index input
		call	readi64
		jc	finish //exit if the number is to big
		mov	qword ptr [chosen_index + rip], rax //save the index
		//reset rax after the read
		mov	rax, qword ptr [chosen_flag + rip]
	
		cmp	rax, qword ptr [flag_r + rip]
		jz	read_from
	
		cmp	rax, qword ptr [flag_w + rip]
		jz	write_to

		bad_flag_jmp :
			    lea     rax, qword ptr [bad_flag + rip]
			    mov     qword ptr [to_print_addr + rip], rax
			    mov	    dword ptr [to_print_len + rip], 10
			    call    write_str
			    jmp	    loop

	read_from :
		
		//write the string "index "
		lea     rax, qword ptr [index + rip]
		mov     qword ptr [to_print_addr + rip], rax
		mov	dword ptr [to_print_len + rip], 6
		call    write_str
		
		//write the index value
		mov	edi, dword ptr [chosen_index + rip]
		call	writei32_nonl
		
		//to write all buffered output
		xor	rdi, rdi
		call	fflush	
		//write the string " contains "
		lea     rax, qword ptr [contains + rip]
		mov     qword ptr [to_print_addr + rip], rax
		mov	dword ptr [to_print_len + rip], 10
		call    write_str
		
		//write what it contains
		mov	r10, qword ptr [chosen_index + rip]
		lea	r11, qword ptr [arr + rip]
		mov	edi, dword ptr [r10 * 4 + r11]
		call	writei32
		xor	rdi, rdi
		call	fflush	
		//write new line char
		lea     rax, qword ptr [new_line + rip]
		mov     qword ptr [to_print_addr + rip], rax
		mov	dword ptr [to_print_len + rip], 1
		call    write_str
		jmp	loop
	
	write_to :
		lea     rax, qword ptr [value_to_write + rip]
		mov     qword ptr [to_print_addr + rip], rax
		mov	dword ptr [to_print_len + rip], 23
		call    write_str
		call	readi32
		jc	finish
	
		mov	r10, qword ptr [chosen_index + rip]
		lea	r11, qword ptr [arr + rip]
		mov	dword ptr [r10 * 4 + r11], eax
		jmp	read_from

quit_bye :
    	lea     rax, qword ptr [bye + rip]
    	mov     qword ptr [to_print_addr + rip], rax
    	mov	dword ptr [to_print_len + rip], 4
    	call    write_str
    	call	finish

write_str :
    mov	    rax, 1
    mov	    rdi, 1
    mov	    rsi, [to_print_addr + rip]
    mov	    rdx, [to_print_len + rip]
    syscall
    ret

.data
    flag_r :
	.quad 1
    flag_w :
	.quad 2
    flag_quit :
	.quad 3
    flag_str :
	.ascii "input the flag 1 for read or 2 for write 3 to quit : "
    index_str :
	.ascii "input index of the element : "
    value_to_write :
	.ascii "input value to write : "
    index :
	.ascii "index "
    contains :
	.ascii " contains "
    new_line :
	.ascii "\n"
    bad_flag :
	.ascii "bad flag\n\n"
    bye :
	.ascii "Bye\n"
    to_print_addr :
	.quad 0
    to_print_len :
	.int 0
.bss
    arr :
	.skip 4 * 64, 0 //array of 64 ints filled with zeros
    chosen_flag :
	.skip 8
    chosen_index :
	.skip 8
