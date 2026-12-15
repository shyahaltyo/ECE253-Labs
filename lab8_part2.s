# RISC-V assembly language program that displays binary counter on the 10 LEDs.

.equ KEY_EDGE_CAP, 0xFF20005C
.equ LEDR, 0xFF200000
.equ DELAY_COUNT, 5000000       # 500 000 for cpulator, 10 000 000 riscv processor 

.global _start
_start:
    li s0, KEY_EDGE_CAP
    li s1, LEDR

    li s4, 0  # counter 
    li s5, 1  # if 1 keep counting, else 0 is not counting 

    sw s4, 0(s1) # start at 0 

POLL:
    lw s3, 0(s0) # read key into s3
    beqz s3, CHECK_RUN # then see if s5 is 1 or no 
    sw s3, 0(s0) # reset key 
    
    beqz s5, START_COUNT # switch 1 to start counting 
    li s5, 0 # otherwise set it to 0 if it was counting 
    j CHECK_RUN

START_COUNT:
    li s5, 1

CHECK_RUN:
    beqz s5, POLL # no counting 
    li t0, DELAY_COUNT # else go delay 

DELAY:
    addi t0, t0, -1 # count for delay 
    bnez t0, DELAY 

    addi s4, s4, 1 # increment
    li t2, 256 # not 255 
    blt s4, t2, COUNT # actually increment the counter 
    li s4, 0 # go back to zero 

COUNT:
    sw s4, 0(s1) # show on LED 
    j POLL