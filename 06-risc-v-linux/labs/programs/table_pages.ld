/* The programs for U come last, each part at the beginning of a page. */
ENTRY(_start)
SECTIONS {
  . = 0x80000000;
  .text   : { KEEP(*(.first)) *(.text*) }
  .rodata : { *(.rodata* .srodata*) }
  .data   : { *(.data* .sdata*) }
  . = ALIGN(4096);
  .user   : {
    user_code = .;
    KEEP(*(.user_code))
    . = ALIGN(4096);
    user_data = .;
    KEEP(*(.user_data))
    . = ALIGN(4096);
  }
  .bss    : { *(.bss* .sbss* COMMON) }
  end = .;
  stack_top = 0x80040000;
}
