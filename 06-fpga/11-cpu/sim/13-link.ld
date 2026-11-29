/* link.ld  枠の RAM (0 番地から 4 KB) に全部を置く (11-13) */
MEMORY { RAM (rwx) : ORIGIN = 0x00000000, LENGTH = 4096 }
SECTIONS {
  .text   : { *(.text.start) *(.text*) } > RAM
  .rodata : { *(.rodata*) *(.srodata*) } > RAM
  .data   : { *(.data*) *(.sdata*) } > RAM
  .bss    : { *(.bss*) *(.sbss*) *(COMMON) } > RAM
  _stack_top = ORIGIN(RAM) + LENGTH(RAM);
}
