# hardware timer that increments approximately every 0.25 seconds
# using interrupts instead of I/O 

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
	addi sp, sp, 20 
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
	addi sp, sp, -8 
	sw t0, 4(sp)
	sw t1, 0(sp)

	# clear edges 
	li t0, PUSH_BUTTON
	li t1, 0xF 
	sw t1, 12(t0)

	# toggle between run 
	la t0, RUN 
	lw t1, 0(t0)
	xori t1, t1, 1
	sw t1, 0(t0)

	# move memory location 
	lw t1, 0(sp)
	lw t0, 4(sp)
	addi sp, sp, 8
	j ISR_EXIT 


.data
/* Global variables */
.global  COUNT
COUNT:  .word    0x0            # used by timer
.global  RUN                    # used by pushbutton KEYs
RUN:    .word    0x1            # initial value to increment COUNT
.end
