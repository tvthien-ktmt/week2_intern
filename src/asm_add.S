/* Add two unsigned long arguments and return the result in a0. */

.section .text,"ax",@progbits
.align 2
.globl asm_add
.type asm_add, @function

asm_add:
    add a0, a0, a1
    ret

.size asm_add, .-asm_add
