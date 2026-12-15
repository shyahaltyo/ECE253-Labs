# bubble Sort with Assembly 

.global _start
.text

_start: 
    la s2, LIST # load memory address of LIST into s2 
    lw s0, 0(s2) # save the size of the list in s0 
    li t0, 1 # test in case the size is just one 

    beqz s0, END # end if nothing in list 
    beq s0, t0, END # then in that case order is done 

    addi s1, s0, -1 # n for the outer bubble loop 
	addi s4, s0, -1 # n-1 for the inner bubble loop 
    li t4, 0 # counter for the outer bubble loop (i) 
	addi s2, s2, 4 # go to the 2nd index of list since first is just size 

OUTER_BUBBLE: # for (int i = 0; i < n; i++) 
    bge t4, s1, END # if i >= (n - 1) end loop 
    mv s3, s2 # save list location for this loop only
	li t5, 0 # counter for the outer bubble loop (j)

INNER_BUBBLE: # for (int j = 0; j < (n - 1); j++)  
    bge t5, s4, OUTER_COUNTER # if j >= (n - 1) end loop go to outer 
    lw t1, 0(s3) # load number to t1 
    lw t2, 4(s3) # load next number to t2 
    blt t2, t1, SWAP # if arr[j + 1] < arr[j] 
    
INNER_COUNTER: 
    addi t5, t5, 1 # j++ 
    addi s3, s3, 4 # increment to next number in list 
    j INNER_BUBBLE # go back to inner loop 
 
SWAP: # if (arr[j] > arr[j + 1]) 
    sw t2, 0(s3) # store t1 back to s2 
    sw t1, 4(s3) # store t2 back to next s2 
    j INNER_COUNTER # go to next number
	
OUTER_COUNTER: 
	addi t4, t4, 1 # i++ 
	j OUTER_BUBBLE # go back to outer loop 
	


END: j END 

.global LIST
.data
LIST:
.word 10, 1400, 45, 23, 5, 3, 8, 17, 4, 20, 33
