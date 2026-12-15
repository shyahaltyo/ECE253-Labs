# writing RISC-V assembly to count the number of items in a list
# and calculate the sum of all the items in the list

.global _start
.text

_start:
	la s2, LIST
	addi s10, zero, 0
	addi s11, zero, 0
	
LOOP: 
	lw s3, 0(s2) # load s2 list item to s3 
	li t0, -1 # save a -1 since it's the end 
	beq s3, t0, END # if equal stop 
	
	add s10, s10, s3 
	addi s11, s11, 1 
	
	addi s2, s2, 4 # move s2 to next item, 4 bits per list item
	j LOOP

END: j END

.global LIST
.data
LIST:
.word 1, 2, 3, 5, 0xA, -1