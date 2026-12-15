# counter that can vary the speed of incremented timer 

.global _start
_start:

	.equ LEDs,  	  0xFF200000
	.equ TIMER, 	  0xFF202000
	.equ PUSH_BUTTON, 0xFF200050
	.equ TOP_COUNT, 25000000

	#Set up the stack pointer
	li sp, 0x20000
	
	jal    CONFIG_TIMER        # configure the Timer
    jal    CONFIG_KEYS         # configure the KEYs port
	
	/*Enable Interrupts in the NIOS V processor, and set up the address handling
	location to be the interrupt_handler subroutine*/
	
	# Your code goes below here:
	# Your code should:
	# Turn off interrupts in case an interrupt is called before correct set up

	csrw mstatus, zero # turn off interrupts 

	# Activate interrupts from IRQ18 (Pushbuttons) and IRQ16 (Timer)

	li t0, 0x50000 # IRQ18, IRQ16 

	# set IRQ on

	csrw mie, t0 

	# set the mtvec register to be the interrupt_handler location

	la t0, interrupt_handler 
	csrw mtvec, t0 # set address of interrupt handler 
	 
	# Turn the interrupts back on
	
	li t0, 0b1000 # set bit three to one because mie is bit three 
	csrw mstatus, t0 # enable interrupts 

	la s0, LEDs
	la s1, COUNT
	LOOP:
		lw     s2, 0(s1)          # Get current count
		sw     s2, 0(s0)          # Store count in LEDs
	j      LOOP


interrupt_handler:
	addi sp, sp, -20 
	sw ra, 16(sp)
	sw s3, 12(sp) 
	sw s4, 8(sp)
	sw s5, 4(sp)
	sw t3, 0(sp)

	csrr s3, mcause 

	# check bit 16 
	li s4, 0x80000010 
	beq s4, s3, TIMER_ISR # if yes go to timer 

	# check bit 18 
	li s4, 0x80000012 
	beq s4, s3, KEYS_ISR # if yes go to keys 

ISR_EXIT:
	lw t3, 0(sp)
	lw s5, 4(sp)
	lw s4, 8(sp)
	lw s3, 12(sp)
	lw ra, 16(sp)
	addi sp, sp, 20
	mret

CONFIG_TIMER: 
	li t1, TIMER 

	li t0, 0x7840 # store counter low 
	sw t0, 8(t1) 

	li t0, 0x017D # store counter high 
	sw t0, 12(t1) 

	sw zero, 0(t1) # clear status 

	li t0, 0b111 # start, cont, interrupt 
	sw t0, 4(t1)
	jr ra

CONFIG_KEYS: 
	li t1, PUSH_BUTTON
	li t0, 0xF 
	sw t0, 12(t1) # clear edge 
	sw t0, 8(t1) # enable interrupt again 

	jr ra

TIMER_ISR: 
	addi sp, sp, -12 
	sw t0, 8(sp) 
	sw t1, 4(sp)
	sw t2, 0(sp)

	# reset timer 
	li t0, TIMER 
	sw zero, 0(t0)

	# set timer to count to 255 	
	la t0, COUNT 
	la t1, RUN 
	lw t2, 0(t0)
	lw t3, 0(t1)

	# increment 
	add t2, t2, t3 

	# if at 255, can change the display 
	li t3, 255 
	ble t2, t3, SAVE_COUNT 
	li t2, 0 # reset to zero 

SAVE_COUNT: 
	# move to next memory location 
	sw t2, 0(t0) 
	lw t2, 0(sp)
	lw t1, 4(sp)
	lw t0, 8(sp)
	addi sp, sp, 12 
	j ISR_EXIT 

KEYS_ISR: 
	# all the keys 
	add sp, sp, -24  
	sw t0, 20(sp)
	sw t1, 16(sp)
	sw t2, 12(sp)
	sw t3, 8(sp)
	sw t4, 4(sp)
	sw t5, 0(sp)

	# clear edges 
	li t0, PUSH_BUTTON
	lw t1, 12(t0)
	li t2, 0xF 
	sw t2, 12(t0)

	# toggle between run 
	andi t2, t1, 0x1
	beq t2, zero, CHECK_KEY1
	la t2, RUN 
	lw t3, 0(t2)
	xori t3, t3, 1
	sw t3, 0(t2)

CHECK_KEY1:
	# check if key1 was pressed 
	andi t2, t1, 0x2
	beqz t2, CHECK_KEY2 # if not go to next key 	

	# take current timer value and update 
	la t2, PERIOD
	lw t3, 0(t2)
	srli t3, t3, 1 # double ticks so half of period 

	li t4, 0x00020000 # has to be bigger than 0  
	bge t3, t4, SET_TIMER_PERIOD
	mv t3, t4
	j SET_TIMER_PERIOD

CHECK_KEY2:
	# check if key2 was pressed 
	andi t2, t1, 0x4
	beqz t2, DONE_KEYS

	# take current timer value and update 
	la t2, PERIOD
	lw t3, 0(t2)

	li t4, 0x40000000 # make period twice as much 
	bge t3, t4, SET_TIMER_PERIOD
	slli t3, t3, 1 # half ticks so not as fast  

SET_TIMER_PERIOD:
	sw t3, 0(t2) # save new period 

	li t0, TIMER
	li t4, 0x8          
	sw t4, 4(t0) 

	li t4, 0xFFFF
	and t5, t3, t4 # store counter low 
	sw t5, 8(t0)

	srli t5, t3, 16 # store counter high  
	sw t5, 12(t0)

	sw zero, 0(t0) # clear status 

	li t4, 0b111 # start, cont, interrupt 
	sw t4, 4(t0)              

DONE_KEYS:
	# increment address 
	lw t5, 0(sp)
	lw t4, 4(sp)
	lw t3, 8(sp)
	lw t2, 12(sp)
	lw t1, 16(sp)
	lw t0, 20(sp)
	addi sp, sp, 24
	j ISR_EXIT

.data
/* Global variables */
.global  COUNT
COUNT:  .word    0x0            # used by timer
.global  RUN                    # used by pushbutton KEYs
RUN:    .word    0x1            # initial value to increment COUNT
PERIOD: .word	TOP_COUNT
.end
