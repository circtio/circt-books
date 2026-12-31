ENTRY(_start)
SECTIONS {
  . = 0x80000000;
  .text   : { KEEP(*(.first)) *(.text*) }
  .rodata : { *(.rodata* .srodata*) }
  .data   : { *(.data* .sdata*) }
  .bss    : { *(.bss* .sbss* COMMON) }
  end = .;
  stack_top = 0x80040000;
}
