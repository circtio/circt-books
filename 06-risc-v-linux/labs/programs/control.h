// C has no words for the control registers, so we write the instructions.
#define READ(name) ({ unsigned v; __asm__ volatile("csrr %0, " #name : "=r"(v)); v; })
#define WRITE(name, value) __asm__ volatile("csrw " #name ", %0" : : "r"(value))
#define SET(name, bits) __asm__ volatile("csrs " #name ", %0" : : "r"(bits))
#define CLEAR(name, bits) __asm__ volatile("csrc " #name ", %0" : : "r"(bits))

// The timer. We only use the lower halves of its two numbers.
#define TIME (*(volatile unsigned *)0x0200bff8)
#define ALARM (*(volatile unsigned *)0x02004000)
#define ALARM_HIGH (*(volatile unsigned *)0x02004004)
