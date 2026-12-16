/* RISC-V bare-metal startup code */

.section .text.init,"ax",@progbits
.globl _start
.type _start, @function

_start:
    /* Initialize stack pointer and keep 16-byte alignment */
    la sp, __stack_top
    andi sp, sp, -16

    /* Clear the BSS section */
    la t0, __bss_start
    la t1, __bss_end

1:
    bgeu t0, t1, 2f
    sb zero, 0(t0)
    addi t0, t0, 1
    j 1b

2:
    /* Enter the C program */
    call main

3:
    /* main should not return */
    j 3b

.size _start, .-_start
