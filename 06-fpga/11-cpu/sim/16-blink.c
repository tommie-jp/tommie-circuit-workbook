/* blink.c  Hello を出してから、決まった数の命令ごとに出力ピンを反転し続ける (11-16)
   blink は番地を引数でもらうので、機械語はどこに置いても、どの CPU の出力ピンでも同じ物が使える (11-18) */
#define UART_TX (*(volatile unsigned int *)0xFFFFFFF8u)
#define PIN     ((volatile unsigned int *)0xFFFFFFF4u)

__attribute__((noinline)) void blink(volatile unsigned int *reg, unsigned int mask, unsigned int n)
{
    for (;;) {
        for (unsigned int i = n; i != 0; i--)
            __asm__ volatile ("");      /* 空のループを GCC に消させない */
        *reg = mask;                    /* 1 を書いたビットが反転する */
    }
}

int main(void)
{
    const char *s = "Hello, RISC-V!\n";
    while (*s)
        UART_TX = *s++;
    blink(PIN, 1, 1000);
    return 0;
}
