OUTPUT_ARCH(riscv)
ENTRY(_start)

MEMORY
{
    RAM (rwx) : ORIGIN = 0x80000000, LENGTH = 128M
}

SECTIONS
{
    . = ORIGIN(RAM);

    .text :
    {
        . = ALIGN(4);
        KEEP(*(.text.init))
        *(.text .text.*)
    } > RAM

    .rodata :
    {
        . = ALIGN(8);
        *(.rodata .rodata.*)
    } > RAM

    /* Keep HTIF symbols in a loadable section. */
    .tohost :
    {
        . = ALIGN(8);
        KEEP(*(.tohost))
    } > RAM

    .data :
    {
        . = ALIGN(8);
        *(.data .data.*)
        *(.sdata .sdata.*)
    } > RAM

    .bss (NOLOAD) :
    {
        . = ALIGN(8);
        __bss_start = .;
        *(.bss .bss.*)
        *(.sbss .sbss.*)
        *(COMMON)
        __bss_end = .;
    } > RAM

    . = ALIGN(16);
    __stack_top = ORIGIN(RAM) + LENGTH(RAM);

    /DISCARD/ :
    {
        *(.comment)
        *(.eh_frame*)
        *(.note*)
    }
}
