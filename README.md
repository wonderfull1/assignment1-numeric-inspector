\# Assignment 1: Numeric Data Inspector (x86-64 NASM Assembly)



\## A. Project Overview



This assignment introduces the fundamentals of x86-64 assembly programming using NASM syntax in the SASM IDE. The goal of the \*\*Numeric Data Inspector\*\* (`numeric\_inspector.asm`) is to demonstrate how integer data of different sizes is declared and stored in memory, how values are transferred between memory and CPU registers, and how the processor executes unsigned and signed arithmetic instructions.



\### Summary of Implemented Functionality

\- Declared initialized variables of sizes 1, 2, 4, and 8 bytes (`db`, `dw`, `dd`, `dq`) and a compile-time constant (`equ`).

\- Loaded values from memory into 64-bit general-purpose registers using `MOV` and `MOVZX` (zero extension).

\- Transferred register values into uninitialized `.bss` memory variables (`resq`).

\- Implemented addition (`ADD`), subtraction (`SUB`), multiplication (`IMUL`), unsigned division with quotient and remainder (`DIV`), and signed addition (`ADD` with a negative integer).

\- Verified all register and memory states using the SASM debugger.



\---



\## B. Environment and Program Structure



\### Development Environment

\- \*\*IDE:\*\* SASM (SimpleASM)

\- \*\*Assembler:\*\* NASM (Intel syntax)

\- \*\*Target Architecture:\*\* x86-64 (64-bit mode)



\### Main NASM Program Sections

\- \*\*`section .data`\*\*: Stores initialized variables with predefined values allocated before execution begins.

\- \*\*`section .bss`\*\*: Reserves uninitialized memory space (`resq`, etc.) that is zero-initialized at runtime without increasing the executable file size.

\- \*\*`section .text`\*\*: Contains the executable machine instructions of the program.



\### Program Entry Point

The directive `global main` exports the `main` label to the linker so the C runtime startup code can locate and call it. Execution starts at `main:`, sets up a stack frame (`push rbp` / `mov rbp, rsp`), runs the instructions, sets `rax` to `0` (`xor rax, rax`), restores `rbp`, and exits cleanly via `ret`.



\### Role of Registers and Memory

CPU registers are small, ultra-fast storage units located directly inside the processor used for active computations and addressing. RAM (memory) provides much larger storage for program data and variables, but accessing it is significantly slower. Because x86-64 arithmetic instructions generally cannot operate directly on two memory operands at once, data is loaded from memory into registers, processed, and stored back into memory.



\---



\## C. Data Representation



\### Declared Data Types, Directives, and Sizes



| Variable / Constant | Directive | Size (Bytes) | Size (Bits) | Initial Value | Hexadecimal | Binary (8-bit / Notable) |

| :--- | :---: | :---: | :---: | :---: | :---: | :--- |

| `byte\_value` | `db` | 1 | 8 | `0x2A` (42) | `0x2A` | `00101010` |

| `word\_value` | `dw` | 2 | 16 | `0x1234` (4660) | `0x1234` | `00010010 00110100` |

| `dword\_value` | `dd` | 4 | 32 | `0x12345678` | `0x12345678` | `00010010 00110100 01010110 01111000` |

| `qword\_value` | `dq` | 8 | 64 | `0x1122334455667788` | `0x1122334455667788` | 64-bit sequence |

| `first\_number` | `dq` | 8 | 64 | `125` | `0x000000000000007D` | `... 01111101` |

| `second\_number` | `dq` | 8 | 64 | `8` | `0x0000000000000008` | `... 00001000` |

| `signed\_number` | `dq` | 8 | 64 | `-37` | `0xFFFFFFFFFFFFFFDB` | Two's complement of 37 |

| `MULTIPLIER` | `equ` | 0 (constant) | — | `3` | `0x3` | Compile-time immediate |



\- \*\*Difference between `db`, `dw`, `dd`, and `dq`\*\*: Each directive allocates a fixed number of bytes in memory—`db` (Define Byte = 1 byte / 8 bits), `dw` (Define Word = 2 bytes / 16 bits), `dd` (Define Doubleword = 4 bytes / 32 bits), and `dq` (Define Quadword = 8 bytes / 64 bits).

\- \*\*Variable vs. Constant in NASM\*\*: A variable declared in `.data` or `.bss` represents a memory address whose stored value can be read and modified at runtime. A constant defined with `equ` (like `MULTIPLIER equ 3`) is a compile-time symbol replaced directly with its numeric value during assembly; it occupies no memory and cannot be modified at runtime.



\### Signed Integer Representation (Two's Complement)

Negative integers in x86-64 are stored using \*\*two's complement\*\*:

1\. Take the binary representation of the positive magnitude (`37` = `0x0000000000000025`).

2\. Invert all bits (`1` becomes `0`, `0` becomes `1` -> `0xFFFFFFFFFFFFFFDA`).

3\. Add `1` (`0xFFFFFFFFFFFFFFDB`).



When adding `8` (`0x08`) to `-37` (`0xFFFFFFFFFFFFFFDB`), the CPU performs standard binary addition and produces `0xFFFFFFFFFFFFFFE3`, which is `-29` in 64-bit two's complement.



\### Little-Endian Representation of `qword\_value`

In little-endian byte order, the \*\*least significant byte (LSB)\*\* is stored at the lowest memory address, and the \*\*most significant byte (MSB)\*\* is stored at the highest address. For `qword\_value = 0x1122334455667788`, the bytes appear in memory as:



| Memory Offset | `+0` | `+1` | `+2` | `+3` | `+4` | `+5` | `+6` | `+7` |

| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |

| \*\*Byte Value (Hex)\*\* | `88` | `77` | `66` | `55` | `44` | `33` | `22` | `11` |



\---



\### Data Representation Analysis (Questions 1–10)



1\. \*\*Difference between binary, decimal, and hexadecimal number systems:\*\*

&#x20;  - \*\*Decimal (base-10)\*\* uses digits `0–9` and is used by humans for everyday arithmetic.

&#x20;  - \*\*Binary (base-2)\*\* uses `0` and `1`, directly matching hardware voltage states (off/on).

&#x20;  - \*\*Hexadecimal (base-16)\*\* uses `0–9` and `A–F`; each hex digit maps cleanly to exactly 4 binary bits (a nibble), making it a compact way to read memory addresses and binary data.



2\. \*\*Convert `42` from decimal to binary and hexadecimal:\*\*

&#x20;  - \*\*Binary:\*\* $42 = 32 + 8 + 2 = \\mathbf{101010\_2}$ (8-bit: `00101010`).

&#x20;  - \*\*Hexadecimal:\*\* `0010` = `2`, `1010` = `A` $\\rightarrow$ \*\*`0x2A`\*\*.



3\. \*\*Number of bits in each unit:\*\*

&#x20;  - \*\*Byte:\*\* 8 bits

&#x20;  - \*\*Word:\*\* 16 bits

&#x20;  - \*\*Doubleword:\*\* 32 bits

&#x20;  - \*\*Quadword:\*\* 64 bits



4\. \*\*Difference between signed and unsigned integers:\*\*

&#x20;  - \*\*Unsigned integers\*\* represent only non-negative numbers ($0$ to $2^n - 1$).

&#x20;  - \*\*Signed integers\*\* use the most significant bit (MSB) as a sign indicator under two's complement, allowing both negative and positive values ($-2^{n-1}$ to $2^{n-1} - 1$).



5\. \*\*How a negative integer is represented using two's complement:\*\*

&#x20;  Write the positive value in $n$-bit binary, flip every bit (one's complement), and add `1`. This allows the CPU to use the exact same addition hardware for both signed and unsigned numbers without a separate representation for `-0`.



6\. \*\*Why x86-64 uses little-endian byte ordering:\*\*

&#x20;  Little-endian allows a CPU to read a value of a smaller size (e.g., byte or word) from the exact same starting memory address as a larger integer without recalculating an address offset, which also simplified backward compatibility across 8-bit, 16-bit, 32-bit, and 64-bit x86 architectures. As shown above, `0x1122334455667788` is stored in memory from lowest to highest address as `88 77 66 55 44 33 22 11`.



7\. \*\*Difference between a CPU register and a memory location:\*\*

&#x20;  A register is built directly inside the CPU core, accessed by name (e.g., `RAX`), limited in count, and operates in a single clock cycle. A memory location resides in RAM, is accessed by a numeric address (e.g., `\[first\_number]`), offers gigabytes of space, and takes many more clock cycles to read or write.



8\. \*\*What happens when a value is loaded into a 64-bit register using `MOVZX`:\*\*

&#x20;  `MOVZX` copies a smaller unsigned operand (8-bit or 16-bit) into the lower bits of the destination 64-bit register and fills all remaining upper bits with `0`s, preventing leftover garbage data in the upper bits from corrupting the value.



9\. \*\*Difference between `MOV` and `MOVZX`:\*\*

&#x20;  `MOV` requires the source and destination operands to have the exact same size (for example, 64-bit to 64-bit) and copies bits directly. `MOVZX` transfers a smaller source operand (8-bit or 16-bit) into a larger destination register (16-bit, 32-bit, or 64-bit) while zero-extending the upper bits. \*(Note: On x86-64, loading a 32-bit value with `MOV` into a 32-bit register like `EDX` automatically zero-extends to 64-bit `RDX`.)\*



10\. \*\*Role of the instruction pointer and general-purpose registers:\*\*

&#x20;   - \*\*Instruction Pointer (`RIP`)\*\* holds the memory address of the next instruction to be fetched and executed, advancing automatically after each instruction.

&#x20;   - \*\*General-Purpose Registers (`RAX`, `RBX`, `RCX`, `RDX`, `R8`–`R15`, etc.)\*\* hold temporary data, operands, counters, and intermediate arithmetic results during execution (for instance, `RAX` and `RDX` hold the dividend, quotient, and remainder for `DIV`).



\---



\## D. Implementation and Results



\### Data Transfer Instructions

\- `movzx rax, byte \[byte\_value]` and `movzx rcx, word \[word\_value]` load 8-bit and 16-bit values cleanly into 64-bit registers with zero extension.

\- `mov edx, dword \[dword\_value]` loads the 32-bit doubleword and automatically clears the upper 32 bits of `rdx`.

\- `mov` loads 64-bit quadwords (`qword\_value`, `first\_number`, `second\_number`) and stores all register values into `.bss` memory variables, demonstrating register-to-memory and memory-to-register transfers.



\### Arithmetic Instructions

\- \*\*`ADD`\*\* adds `second\_number` (`8`) to `first\_number` (`125`) in `RAX`.

\- \*\*`SUB`\*\* subtracts `second\_number` (`8`) from `first\_number` (`125`) in `RAX`.

\- \*\*`IMUL`\*\* performs signed 64-bit multiplication (`125 \* 8`) in `RAX`.

\- \*\*`DIV`\*\* divides the unsigned 128-bit pair `RDX:RAX` by `RCX` (`8`). Before `DIV`, `xor rdx, rdx` clears `RDX` so no stale bits corrupt the dividend. The quotient is written to `RAX` and the remainder to `RDX`.

\- \*\*Signed `ADD`\*\* loads `-37` (`0xFFFFFFFFFFFFFFDB`) into `RAX` and adds `8`, yielding `-29` (`0xFFFFFFFFFFFFFFE3`).



\### Expected vs. Actual Results



| Operation | Instruction | Operands | Expected Result | Actual Result (SASM) | Hex Representation | Status |

| :--- | :---: | :---: | :---: | :---: | :---: | :---: |

| Load `byte\_value` | `MOVZX` | `0x2A` | `42` | `42` | `0x000000000000002A` | Pass |

| Load `word\_value` | `MOVZX` | `0x1234` | `4660` | `4660` | `0x0000000000001234` | Pass |

| Load `dword\_value` | `MOV` | `0x12345678` | `305419896` | `305419896` | `0x0000000012345678` | Pass |

| Load `qword\_value` | `MOV` | `0x1122334455667788` | `0x1122334455667788` | `0x1122334455667788` | `0x1122334455667788` | Pass |

| Addition | `ADD` | `125 + 8` | `133` | `133` | `0x0000000000000085` | Pass |

| Subtraction | `SUB` | `125 - 8` | `117` | `117` | `0x0000000000000075` | Pass |

| Multiplication | `IMUL` | `125 \* 8` | `1000` | `1000` | `0x00000000000003E8` | Pass |

| Division (Quotient) | `DIV` | `125 / 8` | `15` | `15` | `0x000000000000000F` | Pass |

| Division (Remainder) | `DIV` | `125 % 8` | `5` | `5` | `0x0000000000000005` | Pass |

| Signed Addition | `ADD` | `-37 + 8` | `-29` | `-29` | `0xFFFFFFFFFFFFFFE3` | Pass |



\### Verification Screenshots (SASM Debugger)



\*\*1. Register values after loading data from `.data`:\*\*

!\[Registers Loaded](docs/screenshots/registers\_loaded.png)



\*\*2. Register values after unsigned division (`RAX = 15`, `RDX = 5`):\*\*

!\[Division Registers](docs/screenshots/division\_registers.png)



\*\*3. Memory inspection of `.bss` variables and final results:\*\*

!\[Memory Results](docs/screenshots/memory\_results.png)



\---



\## E. Instructions to Assemble and Run



1\. Install and launch \*\*SASM IDE\*\*.

2\. Open \*\*Settings → Build\*\* and configure:

&#x20;  - \*\*Assembler:\*\* `NASM`

&#x20;  - \*\*Mode:\*\* `x64`

3\. Open `src/numeric\_inspector.asm`.

4\. Click \*\*Build → Build this\*\* (`Ctrl+F9`) to assemble and link the program.

5\. Set breakpoints at the end of Part B and before `xor rax, rax` in Part C.

6\. Start debugging via \*\*Debug → Debug\*\* (`F5`).

7\. Open \*\*Debug → Show registers\*\* and \*\*Debug → Show memory\*\*, then step through the program (`F10` / `F5`) to inspect the register and `.bss` memory values.



\---



\## F. Reflection



Gemini helped me figure out how to work with SASM and GitHub.

