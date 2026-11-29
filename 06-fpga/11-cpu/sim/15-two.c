/* two.c  put を 2 回呼ぶ (11-15)。main が戻り先 (ra) をスタックにしまって読み戻すので、8 命令に無い LW が出る */
#define UART_TX (*(volatile unsigned int *)0xFFFFFFF8u)

__attribute__((noinline)) static void put(const char *s)
{
    while (*s)
        UART_TX = *s++;
}

int main(void)
{
    put("Hello, ");
    put("RISC-V!\n");
    return 0;
}
