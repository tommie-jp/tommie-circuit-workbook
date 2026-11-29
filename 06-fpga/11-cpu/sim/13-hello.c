/* hello.c  UART の番地に 1 字ずつ書く (11-13)。枠が前の字を送り終えるまで CPU を待たせるので、待つ処理は書かない */
#define UART_TX (*(volatile unsigned int *)0xFFFFFFF8u)

static void put(const char *s)
{
    while (*s)
        UART_TX = *s++;
}

int main(void)
{
    put("Hello, RISC-V!\n");
    return 0;
}
