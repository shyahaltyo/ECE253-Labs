# counting the longest string of 1s from a list of words

.global _start
.text

_start: 
    la s2, LIST # load memory address of list of words 
    li s10, 0 # store the highest consective ones 
    li s1, -1 # to check for ending 

LIST_LOOP: 
    lw a0, 0(s2) # Load the word from address s2 
    beq a0, s1, END # if already at end of list end loop 
    
    jal ra, ONES # jump to setting up ones 

    blt a0, s10, NEXT # if new amount is less, don't replace it 
    mv s10, a0 # else copy new amount to s10 

NEXT: 
    addi s2, s2, 4 # go to the next word bit 
    j  LIST_LOOP # go back to loading word 

ONES:
    li t3, 0 # new place to store current consecutive ones 

ONES_LOOP:
    beqz a0, ONES_DONE # Loop until data contains no more 1’s (ie. a0 gets anded to 0) then go to next instr 
    srli t2, a0, 1 # store next value of the word in t2 
    and a0, a0, t2 # If next and curr value are 1, stored 1 and can keep going (since a0 != 0)
    addi t3, t3, 1 # Increment amount of consecutive by 1 
    j ONES_LOOP

ONES_DONE: 
    mv a0, t3 # copy number of ones into a0 to return back to list loop 
    jr ra # return to the list loop carrying total amount of zeros in the current word 

END: j END

.global LIST
.data
LIST:
.word 0x103fe00f, 0x1423, 0xceffd, 0x1, 0x3452, 0x8, 0x11, 0xec3b049f,0x4, 0x14, 0x21, -1