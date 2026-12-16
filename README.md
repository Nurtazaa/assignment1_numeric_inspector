# Assignment 1: Numeric Data Inspector

Author: Turegali Nurtaza

## A. Project Overview

This is a small x86-64 assembly program written in NASM syntax. It shows how numbers of different sizes are kept in memory and how the processor calculates with them.

The program does three things:

1. loads numbers from memory into registers;
2. adds, subtracts, multiplies and divides them;
3. saves every answer back to memory.

It prints nothing. I check the answers in the SASM debugger.

## B. Environment and Program Structure

|Item|Used|
|-|-|
|IDE|SASM 3.16.0|
|Assembler|NASM|
|Mode|x64|
|Operating system|Windows 11|

**Sections**

* `.data`: variables that already have a value, for example `first\_number dq 125`.
* `.bss`: empty places for copies and results.
* `.text`: the instructions.

**Entry point.** The program starts at the label `main`. The line `global main` lets the linker find it. At the end, `ret` finishes the program with return code 0.

**Registers and memory.** Memory is like a cupboard with named boxes: there is a lot of space. Registers are like a small table: there is little space, but the processor works there very fast. So a number is taken from memory, changed in a register and put back.

## C. Data Representation

### Variables and their sizes

|Variable|Directive|Bytes|Hex|Decimal|
|-|-|-|-|-|
|`byte\_value`|`db`|1|`0x2A`|42|
|`word\_value`|`dw`|2|`0x1234`|4660|
|`dword\_value`|`dd`|4|`0x12345678`|305419896|
|`qword\_value`|`dq`|8|`0x1122334455667788`|1234605616436508552|
|`first\_number`|`dq`|8|`0x7D`|125|
|`second\_number`|`dq`|8|`0x08`|8|
|`signed\_number`|`dq`|8|`0xFFFFFFFFFFFFFFDB`|-37|

`db`, `dw`, `dd` and `dq` differ only in size: 1, 2, 4 and 8 bytes.

A variable has a place in memory and can change. A constant has no place in memory: NASM replaces `MULTIPLIER` with 3 when it assembles the program.

### The same numbers in binary

|Decimal|Binary|Hex|
|-|-|-|
|42|`0010 1010`|`0x2A`|
|125|`0111 1101`|`0x7D`|
|8|`0000 1000`|`0x08`|

### Negative number: -37

There is no minus sign in memory. To get -37, flip all bits of 37 and add 1 (8 bits shown):

```
 37    = 0010 0101
 flip  = 1101 1010
 add 1 = 1101 1011 = 0xDB
```

### Little-endian: bytes of `qword\_value`

|Offset|0|1|2|3|4|5|6|7|
|-|-|-|-|-|-|-|-|-|
|Byte|`88`|`77`|`66`|`55`|`44`|`33`|`22`|`11`|

The smallest part of the number (`88`) is stored first.

### Questions

1. **Binary, decimal and hexadecimal.** They write the same number in different ways. Binary uses 2 digits, decimal 10 and hexadecimal 16. One hex digit replaces four binary digits, so hex is shorter to read.
2. **Convert 42.** 42 = 32 + 8 + 2, so binary is `0010 1010` and hex is `0x2A`.
3. **Bits.** Byte 8, word 16, doubleword 32, quadword 64.
4. **Signed and unsigned.** Unsigned numbers are only zero or positive. Signed numbers can also be negative. One byte holds 0 to 255 unsigned, or -128 to 127 signed.
5. **Two's complement.** Flip all bits of the positive number and add 1. Then the usual `ADD` also works with negative numbers.
6. **Why little-endian.** Intel chose this order for its early processors, and x86-64 keeps it to stay compatible. It is also convenient: the low part of a number is always at its starting address. `qword\_value` is stored as `88 77 66 55 44 33 22 11`.
7. **Register and memory location.** A register is inside the processor: very fast, but there are only a few. Memory is outside the processor core: slower, but much bigger, and each place has an address.
8. **`MOVZX` into a 64-bit register.** The small number goes to the low bits and all other bits become 0. `byte\_value` gives `RAX = 0x2A`.
9. **`MOV` and `MOVZX`.** `MOV` copies between places of the same size. `MOVZX` copies a small value into a bigger register and fills the rest with zeros.
10. **Instruction pointer and general-purpose registers.** `RIP` stores the address of the next instruction, so the processor knows where to continue. General-purpose registers such as `RAX` and `R9` store the numbers used in calculations.

## D. Implementation and Results

### Moving data

* `movzx` loads the 1-byte and 2-byte variables and fills the rest of the register with zeros.
* `mov edx, dword \[dword\_value]` does not need `movzx`: writing to `EDX` clears the upper half of `RDX` automatically.
* `mov` loads the 8-byte variables.
* `mov rax, r9` copies from register to register. `mov \[sum\_result], rax` writes to memory. Square brackets mean the value stored at that address.
* `mov` cannot copy from memory to memory directly, so every copy goes through a register.

### Arithmetic

* `add`, `sub` and `imul` put the answer in the first register. That is why 125 is first copied from `R9` to `RAX`: `R9` stays unchanged for the next operation.
* `div r10` divides `RDX:RAX` together as one long number. `RDX` is cleared first, so no old value is left in it. After the division, `RAX` has the quotient and `RDX` has the remainder.
* \-37 + 8 uses the same `add`.
* 125 \* 3 is an extra example with the constant `MULTIPLIER`.

### Expected and actual results

|Check|Variable|Expected|Actual in SASM|
|-|-|-|-|
|Copy of `byte\_value`|`byte\_copy`|`0x2A`|`0x2A`|
|Copy of `word\_value`|`word\_copy`|`0x1234`|`0x1234`|
|Copy of `dword\_value`|`dword\_copy`|`0x12345678`|`0x12345678`|
|Copy of `qword\_value`|`qword\_copy`|`0x1122334455667788`|`0x1122334455667788`|
|Copy of `first\_number`|`first\_copy`|125|125|
|Copy of `second\_number`|`second\_copy`|8|8|
|125 + 8|`sum\_result`|133|133|
|125 - 8|`difference\_result`|117|117|
|125 \* 8|`product\_result`|1000|1000|
|125 / 8, quotient|`quotient\_result`|15|15|
|125 / 8, remainder|`remainder\_result`|5|5|
|-37 + 8|`signed\_result`|-29|-29|
|125 \* 3|`scaled\_result`|375|375|

### Screenshots

Registers after loading the values:

!\[Registers after loading](docs/screenshots/01-registers-loaded.png)

After the division, RAX = 15 and RDX = 5:

!\[Registers after division](docs/screenshots/02-division.png)

All copies and results in memory:

!\[Results in memory](docs/screenshots/03-memory-results.png)

## E. Instructions to Assemble and Run

Source file: `src/numeric\_inspector.asm`

1. Open SASM. In **Settings > Build** choose **NASM** and **x64**.
2. Open the source file with **File > Open**.
3. Press **Build**, then **Run**. The program finishes without output.
4. To see the results, press **Debug**. SASM stops at the start of `main` and may add the line `mov rbp, rsp; for correct debugging`.
5. Set breakpoints on these lines: the first `mov rax, r9` under `arithmetic:`, `mov \[quotient\_result], rax`, and `xor eax, eax`.
6. Press **Continue** to go to the next breakpoint. Look at the **Registers** panel.
7. At the last breakpoint turn on **Debug > Show memory** and type the variable names. Choose size `q`. SASM shows such values in braces, for example `{133}`.
8. To see the bytes of `qword\_value`, choose `Hex`, size `b` and array size 8.

## F. Reflection

At first it was not clear to me how everything worked. The SASM interface was unfamiliar, and assembly is low-level programming, so I had to think about registers and memory directly. This was the main challenge for me, and it is also the main difference from high-level languages, where these details are hidden.

It became clearer when I saw the registers in the debugger and we changed the types and sizes of the variables in the memory table. I noticed that the size has to match the data. For example, `qword\_copy` showed a wrong number when SASM read only 4 bytes of it, and the correct value appeared after the size was changed to 8 bytes. I could also follow the path of my program step by step: values were loaded from memory into registers, instructions changed them, and the results were stored back in memory.

## AI Assistance

Claude (Anthropic) was used to help in understanding. giving step-by-step instructions, creating tables and illustrations and translating this report in English.

