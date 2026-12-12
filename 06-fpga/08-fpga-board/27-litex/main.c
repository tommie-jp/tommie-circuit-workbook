// 自分の C: Hello を出し、1〜10000 の素数を数え、かかったクロック数を timer0 で測る
#include <stdio.h>
#include <stdint.h>
#include <generated/csr.h>
#include <generated/soc.h>

#define PRIME_LIMIT 10000

static int is_prime(int n) {
    if (n < 2) return 0;
    for (int d = 2; d * d <= n; d++)
        if (n % d == 0) return 0;
    return 1;
}

static uint32_t timer_now(void) {
    timer0_update_value_write(1);
    return timer0_value_read();   /* 下向きに数える */
}

int main(void) {
    printf("\nHello from my C on LiteX (sys_clk %d Hz)\n", (int)CONFIG_CLOCK_FREQUENCY);

    timer0_en_write(0);
    timer0_reload_write(0);
    timer0_load_write(0xffffffff);
    timer0_en_write(1);

    uint32_t start = timer_now();
    int count = 0;
    for (int n = 1; n <= PRIME_LIMIT; n++)
        count += is_prime(n);
    uint32_t cycles = start - timer_now();

    printf("primes <= %d: %d\n", PRIME_LIMIT, count);
    printf("cycles: %lu\n", (unsigned long)cycles);
    printf("done.\n");
    for (;;) {}
    return 0;
}
