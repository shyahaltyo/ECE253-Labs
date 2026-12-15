# RISC-V assembly language program that displays a binary number on 10 LEDs 

.equ KEY, 0xFF200050
.equ LEDR, 0xFF200000

.global _start
_start:
    li s0, KEY # key
    li s1, LEDR # led       
    
    li s4, 1 # display value 
    li s5, 0 # if blanked by key3 
    sw s4, 0(s1) # initial display 
     
POLL:
    lw s2, 0(s0) # read key into s2 
    beqz s2, POLL # wait for key press 

WAIT: 
    lw s3, 0(s0) # poll key 
    bnez s3, WAIT # wait for release 

    # check key0
    li t1, 1 # for the and 
    and s6, s2, t1 
    bnez s6, KEY0 

    # check key1 
    li t2, 2 
    and s6, s2, t2 
    bnez s6, KEY1

    # check key2 
    li t3, 4
    and s6, s2, t3
    bnez s6, KEY2

    # check key3 
    li t4, 8
    and s6, s2, t4
    bnez s6, KEY3

    j POLL

KEY0:
    li s4, 1 # set to 1
    li s5, 0 # clear blanked 
    j UPDATE_LEDS

KEY1:
    bnez s5, BLANKED # return to 1 and reset 
    li t5, 15
    bge s4, t5, POLL # can't go over 15 
    addi s4, s4, 1 # else increment 
    j UPDATE_LEDS

KEY2:
    bnez s5, BLANKED # return to 1 and reset 
    li t6, 1
    ble s4, t6, POLL # can't go below 1 
    addi s4, s4, -1 # else decrement
    j UPDATE_LEDS

KEY3:
    li s5, 1 # become blanked
    sw zero, 0(s1) # blank led 
    j POLL

BLANKED:
    li s4, 1 # back to 1 
    li s5, 0 # unblank 
    j UPDATE_LEDS

UPDATE_LEDS:
    sw s4, 0(s1) # write value to led 
    j POLL