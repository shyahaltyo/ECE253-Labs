# modified code of binary counter so that a hardware timer is used 
# to measure an exact delay of 0.25 seconds 

.equ KEY_EDGE_CAP,  0xFF20005C
.equ LEDR,     0xFF200000
.equ TIMER,    0xFF202000  


# 0.25s at 100 MHz = 25,000,000 ticks = 0x017D7840
# Deadass googled this ngl
.equ COUNTER_LOW, 0x7840
.equ COUNTER_HIGH, 0x017D

.global _start
_start:
    li s0, KEY_EDGE_CAP
    li s1, LEDR 
    li s2, TIMER 
    
    li s4, 0  # counter 
    li s5, 1  # if 1 keep counting, else 0 is not counting 

    # prepare the timer period 
    li t0, COUNTER_LOW
    sw t0, 8(s2) # low timer 
    li t0, COUNTER_HIGH
    sw t0, 12(s2) # high timer 

    # start timer 
    li t0, 0x6 # 0b0110 
    sw t0, 4(s2)

    sw s4, 0(s1) # show 0 on led initially 

POLL:
    lw s3, 0(s0) # read key 
    beqz s3, CHECK_RUN # then see if s5 is 1 or no 
    sw s3, 0(s0) # reset key 

    beqz s5, START_COUNT # switch 1 to start counting 
    li s5, 0 # otherwise set it to 0 if it was counting 
    j CHECK_RUN

START_COUNT:
    li s5, 1

CHECK_RUN:
    beqz s5, POLL # If stopped, keep waiting for KEY press

    lw t1, 0(s2)
    andi t1, t1, 1 # isolate T0 to 1 
    beqz t1, POLL 

    sw zero, 0(s2) # reset the timer 

    addi s4, s4, 1 # increment
    li t3, 256 # not 255 
    blt s4, t3, UPDATE_LEDS # if counter is up to 255 change led 
    li s4, 0 # reset back to zero 

UPDATE_LEDS:
    sw s4, 0(s1) 
    j POLL