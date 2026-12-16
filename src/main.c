#include <stdint.h>

/* HTIF symbols discovered by Spike/FESVR from the ELF symbols. */
volatile uint64_t tohost
    __attribute__((section(".tohost"), aligned(8))) = 0;

volatile uint64_t fromhost
    __attribute__((section(".tohost"), aligned(8))) = 0;

/* Global variables are convenient to inspect in GDB. */
volatile uint32_t test_pass = 0;
volatile uint32_t test_fail = 0;
volatile unsigned long test_asm_result = 0;

extern unsigned long asm_add(unsigned long a, unsigned long b);

static void finish(uint32_t code) __attribute__((noreturn));

static void finish(uint32_t code)
{
    /* Ensure preceding memory operations complete before HTIF notification. */
    __asm__ volatile("fence" ::: "memory");

    tohost = (((uint64_t)code << 1) | 1ULL);

    /* Spike exits after observing the HTIF tohost request. */
    for (;;) {
        __asm__ volatile("nop");
    }
}

int main(void)
{
    uint32_t pass = 0;
    uint32_t fail = 0;

    volatile unsigned long a = 19UL;
    volatile unsigned long b = 23UL;

    /* Test 1: call the Assembly function from C. */
    test_asm_result = asm_add(a, b);
    if (test_asm_result == 42UL)
        pass++;
    else
        fail++;

    /* Test 2: C addition. */
    if ((10UL + 20UL) == 30UL)
        pass++;
    else
        fail++;

    /* Test 3: C subtraction. */
    if ((50UL - 20UL) == 30UL)
        pass++;
    else
        fail++;

    /* Test 4: bitwise AND. */
    if ((0x55UL & 0x0FUL) == 0x05UL)
        pass++;
    else
        fail++;

    /* Test 5: comparison. */
    if (100UL > 50UL)
        pass++;
    else
        fail++;

    test_pass = pass;
    test_fail = fail;

    if ((fail == 0U) && (pass == 5U))
        finish(0U);

    finish(1U);
}
