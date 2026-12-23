# Assignment 2 — Register and Memory Operations Analyzer

Yerassyl Saduakas · IT-2607 · Assembly Programming

## A. Project overview

The [NASM source](src/register_analyzer.asm) uses four experiments to show how x86-64 instructions change registers, memory and flags. It loads values of different widths, reads an array in several ways, tests arithmetic limits and applies four bitwise operations. The results are stored in memory and inspected in SASM.

The screenshots follow the stages of development. Earlier screenshots show the old filename `register-analyzer.asm`. The final source uses an underscore. The links below identify each stop by instruction because line numbers changed as the program grew.

## B. Register organization

RAX, RBX, RCX and RDX are general-purpose registers. They can hold integer values or addresses. In the array experiment, RBX holds the base address, RCX supplies the index and RAX receives each value.

| Full register | Low 32 bits | Low 16 bits | Bits 15–8 | Bits 7–0 |
|---|---|---|---|---|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

Each row describes overlapping parts of one register. The [initial loads](docs/screenshots/register_assignment.png) put 100, 250 and 500 into RAX, RBX and RCX. The [register close-up](docs/screenshots/register_assignment_detail.png) shows RDX at `0xBB1F50`. After the [byte and word loads](docs/screenshots/register_sizes.png), RAX changed from `0x64` to `0x3A` and RDX changed to `0xBB1234`. Writing DX preserved the higher bits of RDX.

### Partial writes

The program copies the same starting pattern into all four registers. It then repeats each change in the corresponding parts of RBX, RCX and RDX. The values below are hexadecimal. Each row links to the debugger at that stage.

| Stage | RAX | EAX | AX | AH | AL |
|---|---|---|---|---|---|
| [Initial pattern](docs/screenshots/register_original_full.png) | 123456789ABCDEF0 | 9ABCDEF0 | DEF0 | DE | F0 |
| [Write AL](docs/screenshots/register_after_al.png) | 123456789ABCDE55 | 9ABCDE55 | DE55 | DE | 55 |
| [Write AX](docs/screenshots/register_after_ax.png) | 123456789ABC1122 | 9ABC1122 | 1122 | 11 | 22 |
| [Write EAX](docs/screenshots/register_after_eax.png) | 00000000AABBCCDD | AABBCCDD | CCDD | CC | DD |

Writing AL preserved 56 bits. Writing AX preserved 48 bits. In 64-bit mode, x86-64 defines a 32-bit general-purpose register write to zero-extend the result. This makes the full 64-bit value independent of its old upper half. SASM omits the leading zeros.

### Special register roles

| Register | Role in x86-64 |
|---|---|
| RIP | Holds the address of the instruction about to execute at a breakpoint. Sequential execution advances by the instruction length. A taken branch transfers control to its target. |
| RFLAGS | Contains status and control flags. SASM displays the relevant low bits as EFLAGS. |
| RSP | Points to the top of the stack. Each 64-bit PUSH subtracts 8 from RSP and each matching POP adds 8. |
| RBP | A general-purpose register used here as a frame pointer. The program saves the caller's RBP and restores it before returning. |
| CS | Selects the code segment and carries execution-mode information. |
| DS | Default data segment for many memory references. |
| SS | Stack segment used for stack references. |
| ES | Extra data segment, traditionally used for string destinations. |

In 64-bit mode the effective bases of CS, DS, SS and ES are zero. The program leaves their selectors unchanged.

Across the four partial-write stops, RIP advanced from `0x401528` to `0x401537`, `0x40154B` and `0x40155D`. Each interval covered several instructions. RSP stayed at `0x60FE58`, eight bytes below RBP (`0x60FE60`), because the program pushed RBX after setting RBP.

## C. Addressing modes

In NASM's Intel syntax the destination comes first. The [first addressing stop](docs/screenshots/address_01_register_immediate.png) shows the results of these instructions.

| Instruction | Destination | Source | Result |
|---|---|---|---|
| `mov rax, rbx` | RAX | Register RBX | 250 |
| `mov rcx, 100` | RCX | Immediate constant 100 | 100 |
| `mov rdx, 0x1234` | RDX | Immediate constant 0x1234 | 4660 |

A register source supplies its current contents. An immediate value is encoded in the instruction itself.

### Reading the array

The [array in memory](docs/screenshots/address_10_numbers.png) contains five 64-bit integers. Each `dq` occupies eight bytes. The effective address is **base + index × scale + displacement**. RBX holds the starting address, RCX counts elements, the scale converts the index to bytes and the displacement adds a fixed byte offset.

`lea rbx, [numbers]` calculates the address. A subsequent `mov rax, [rbx]` reads eight bytes there. With `default rel`, NASM encodes the direct label reference using RIP-relative addressing.

| Method | Source | Offset in bytes | Destination in memory | Value |
|---|---|---:|---|---:|
| [Direct label](docs/screenshots/address_02_direct_first.png) | `[numbers]` | 0 | `direct_first` | 10 |
| [Register indirect](docs/screenshots/address_03_indirect_first.png) | `[rbx]` | 0 | `indirect_first` | 10 |
| [Index 2](docs/screenshots/address_04_indexed_third.png) | `[rbx + rcx*8]` | 16 | `indexed_third` | 30 |
| [Index 3](docs/screenshots/address_05_indexed_fourth.png) | `[rbx + rcx*8]` | 24 | `indexed_fourth` | 40 |
| [Displacement](docs/screenshots/address_06_displacement_second.png) | `[rbx + 8]` | 8 | `second` | 20 |
| [Index 1 plus 8](docs/screenshots/address_07_indexed_displacement_third.png) | `[rbx + rcx*8 + 8]` | 16 | `third` | 30 |
| [Index 1 plus 24](docs/screenshots/address_08_indexed_displacement_fifth.png) | `[rbx + rcx*8 + 24]` | 32 | `fifth` | 50 |

For the fifth element, the offset was 1 × 8 + 24 = 32 bytes. In this run the address was `0x40302B + 0x20 = 0x40304B`. The two expressions for the third element both reached offset 16 and returned 30.

At the [end of this stage](docs/screenshots/address_09_before_xor.png), GDB displayed the following results with `x/7gd &direct_first`. The two initial values of 10 confirm that direct and indirect access reached the same element.

![Seven stored 64-bit results in GDB](docs/screenshots/address_11_stored_results.png)

## D. Processor flags

ZF indicates a zero result. CF indicates an unsigned carry on addition or a borrow on subtraction. SF copies the highest bit of the result at the chosen width. OF indicates signed overflow.

The debugger stopped at the MOV immediately after each arithmetic instruction. MOV preserves the arithmetic flags. The second experiment tests both CF and SF.

| Operation | Observed result | EFLAGS | ZF | CF | SF | OF |
|---|---|---|---:|---:|---:|---:|
| [25 − 25, 64-bit](docs/screenshots/flags_01_zero.png) | RAX = 0 | 0x246 | 1 | 0 | 0 | 0 |
| [3 − 5, 16-bit](docs/screenshots/flags_02_carry_sign.png) | AX = 0xFFFE | 0x293 | 0 | 1 | 1 | 0 |
| [127 + 1, 8-bit](docs/screenshots/flags_03_overflow.png) | AL = 0x80 | 0xA92 | 0 | 0 | 1 | 1 |

- **Zero.** Equal operands produce zero, so ZF is set.
- **Borrow and sign.** Subtracting 5 from 3 requires an unsigned borrow. The 16-bit result is 65534 unsigned or −2 signed. Bit 15 is set, and −2 fits in a signed word, so SF is 1 and OF is 0.
- **Signed overflow.** Adding 1 to 127 gives 128. This fits in an unsigned byte but exceeds the signed maximum. The low byte is `10000000`, which represents −128 when signed. OF and SF are set while CF is clear. The debugger shows `RAX = 0xFF80` because AH still contains `0xFF` from the subtraction.

## E. Bitwise operations

Each test reloads A into AL so each operation starts with the same byte. Bit positions count from 0 at the right.

| Operation | A (hex / binary) | B (hex / binary) | Result (hex / binary) | Set bits |
|---|---|---|---|---|
| [AND](docs/screenshots/bitwise_01_and.png) | 0x3C / 00111100 | 0x0F / 00001111 | 0x0C / 00001100 | 2, 3 |
| [OR](docs/screenshots/bitwise_02_or.png) | 0x3C / 00111100 | 0x0F / 00001111 | 0x3F / 00111111 | 0–5 |
| [XOR](docs/screenshots/bitwise_03_xor.png) | 0x3C / 00111100 | 0x0F / 00001111 | 0x33 / 00110011 | 0, 1, 4, 5 |
| [NOT](docs/screenshots/bitwise_05_after_not.png) | 0x3C / 00111100 | — | 0xC3 / 11000011 | 0, 1, 6, 7 |

AND keeps positions where both inputs have a 1. OR accepts a 1 from either input. XOR selects positions where the bits differ. NOT flips all eight bits of AL.

AND, OR and XOR clear CF and OF and update ZF and SF from the result. The x86 instruction set defines NOT to preserve flags. Comparing the [state before NOT](docs/screenshots/bitwise_04_before_not.png) with the result above shows that EFLAGS stayed at `0x206` even though bit 7 of AL changed from 0 to 1. SF therefore stayed at 0.

The final memory check used `x/4xb &and_result`. The bytes appeared in operation order.

![Stored bytes 0x0C, 0x3F, 0x33 and 0xC3](docs/screenshots/bitwise_06_memory.png)

## F. Build and run

1. Open SASM on Windows. Select NASM, x64 mode, a 64-bit linker with the C runtime and GDB.
2. Open `src/register_analyzer.asm`. Build and run the program. It uses `main` and returns 0. The console stays empty because results are stored in registers and memory.
3. Start debugging with breakpoints on the stores following the operations. The highlighted instruction has yet to execute. Read the registers there, then step once to inspect the stored value.
4. Stop on the final `xor eax, eax` before it clears EAX and changes the flags. Run these GDB commands one at a time to inspect the array, saved values and bitwise results.

```text
x/5gd &numbers
x/7gd &direct_first
x/4xb &and_result
```

## G. Reflection

I learned that AL, AX and EAX are parts of the same register. When I changed AL to `0x55`, only the last two hex digits of RAX changed. When I wrote to EAX, the upper 32 bits became zero. I also found two ways to read the third number in the array. Both `2 * 8` and `1 * 8 + 8` gave me the same offset of 16 bytes, so I got 30 both times.

At one point, the register panel in SASM was empty. I used `info registers` in GDB and checked that RAX, RBX, RCX and RDX all held the same starting value. I also learned why it helps to check the flags right after each calculation. For example, `127 + 1` set OF but left CF clear because 128 fits in an unsigned byte but is too large for a signed byte. A practical use of AND is to read the lower four bits of a byte. In my test, the mask `0x0F` kept only `0x0C` from `0x3C`.
