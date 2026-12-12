#import "@preview/mousse-notes:2.0.0": *

#set document(title: [CMPUT 229], author: "Jeff Khuu")

// US Letter size folded in half.
// Readable on screens, and readable as a folded booklet.
// #set page(height: 215.9mm, width: 279.4mm / 2)

// Alternatively, use us-letter.
#set page(paper: "us-letter")

// This must be the last show or set rule
// (because of the `_box-blocks` rule).
#show: style

#title-page(
  subtitle: upper[Computer Organization and Architecture I],
  primary: upper[
    Lectures delivered by \
    _Rob Hackman_\
  ],
  secondary: upper[University of Alberta \ Fall 2026],
)

Introduction and Course Outline
- Different structure from previous years (past: 5 or 6 labs, labs are still take home labs but w/o marks, there are now lab exams, the previous online quizzes are now available w/o marks)
- Some lab sessions will be mandatory to attend to complete the lab exam (completed within one hour) 
- Code is written in RISC-V Assembly
- The course covers hardware/architecture, math calculation and programming in Assembly
- The midterm now only covers concepts/theory w/o a coding portion
- Hardware and the interaction with it (how computers actually work)
- What is the hardware we interact with?
- High-level chip design, performance characteristics of computers and evaluating performance (at a high level)
- Assembly programming
- Assembly programming is tedious! (but not hard)
- Canvas contains all the set of slides, course discord, former lecture videos (there as a resource but slightly outdated, available for a second perspective)
- The course follows the textbook, use it alongside the lectures

= Computer Abstractions and Technology 
Reading includes Section 1.1 - 1.5

#theorem(name: "Moore's Law")[
  The complexity for minimum component costs has increased at a rate of roughly a factor of two per year
]
Moore's Law does not typically hold up in modern times due to physical constraints. Nonetheless computers are still pervasive in modern times

There are a variety of *types* of computers
- Desktop computers (made for general purpose)
- Server computers (network-based, high capacity, performance and reliable)
- Embedded computers (hidden as components of systems, constrained by performance/costs/power)

== Below the Program
Application software is written in a high level-language (Java, C++)
Below that, is the system software, a compiler that translates HLL code to machine code (as well as the operating system)
Below that, is the hardware (I/O, processors, etc.)

All kinds of computers contain similar components, input which travels over memory on a "datapath" to the processor and returned as output
- Hard drive
- Processor
- Memory
- Motherboard

#definition(name: "Datapath")[Performs operations on data]
#definition(name: "Control")[Sequences datapath, memory, etc.]
#definition(name: "Cache memory")[On-board memory, small fast SRAM for immediate access to data]

== The Big Picture
- Abstractions helps us deal with this supposed complexity in a computer
- Learning the lower level concepts make us better computer scientists however
- Instruction set architecture (ISA) is prescribed by the hardware
- Application binary interface is the ISA + System Software Interface (operating system)

== Manufacturing Integrated Circuits (ICs)
Integrated Circuits are manufactured using silicon ingots (silicon is used because it is a semi-conductor), ingots are cut into blank wafers and processed into a patterned wafer. These patterned wafers are tested and then cut into "dies" (similar to a chip)

= Binary Representation
As has been seen before, numbers in a computer are represented as a *binary digit* (base 2). In RISC-V a doubleword is *64 bits* (8 bytes), we number the bits 0, 1, 2, 3, ... from *right to left* in a doubleword (making the least significant bit the rightmost bit)

A doubleword can represent $2^64$ combinations of 64-bit patterns and thus can represent the numbers from 0 to $2^64-1$. Hardware is designed to add, subtract, multiply and divide these binary bit patterns, however if the number cannot be represented ("overflow" occurs) then it is the responsibility of the programming language and operating system to determine what is returned.

In the base 2, positional numbering system each position represents an increasing power of two 

The powers of two up to $2^10$ should be memorized and it is expected to know how to convert between decimal and binary number systems.

- You can repeated division (and remainders) of two to find the binary representation of a decimal number
- Alternatively, you can convert using the largest possible power of two

The "complement" of $x$ where $x$ is a binary number is the flip of each bit in $x$ denoted as $overline(x)$

$
x = 1001_2 => overline(x) = 0110_2
$

In a $n$-bit fix width integer, you can imagine the left-most bit to represent the negative of the largest possible power (and the rest as positive powers of two) and use that idea to sum recover the decimal representation

Naively, we can represent positive and negative numbers using a "sign bit" however this leads to several shortcomings
- it is unclear where to put the sign bit (is it the most significant?, least significant?)
- adders require an extra step to set the sign bit
- a wasted combination in the representation of (+0, -0) 
Instead, the alternative was to use the "two's complement" representation where in general leading 0's means positive and leading 1's mean negative.

In "two's complement" $2_10$ is represented as `00000000 00000000 00000000 00000000 00000000 00000000 00000010` and $-2_10$ is represented as `11111111 11111111 11111111 11111111 11111111 11111111 11111111 11111110`

While "two's complement" is unable to represent one less possible positive number than negative number (i.e $2^63$ since $-1_10$ is represented as the string of all 1's) it has far more advantages than the sign bit approach
- All negative numbers have a 1 in the most significant bit (left-most bit) so negativity checks only require looking at a single bit

A useful shortcut when using "two's complement" to negate a given number is to follow the formula $overline(x) + 1 = -x$ where $overline(x)$ means to flip all bits in $x$ (this naturally comes from the fact that $overline(x) + x = -1$)

Another useful shortcut to convert from an $n$-bit representation to a representation with more than $n$ bits is to fill the new more significant bits with the sign bit of the previous $n$-bit representation. This is called "sign extension" For example,
`00000000 00000010` = $2_10$ = `000000000 00000000 00000000 00000000 00000000 00000000 0000000 00000010` 

*Note:* Two's complement gets it names from the fact that the negation/compliment of a number x is represented as $2^n -x$. Similarly a "one's complement" can be thought as just the inversion of every bit in a pattern and is represented as $2^n - x - 1$ (like converting to two's complement without the final +1 step).

In an $n$-bit signed number the maximum positive number is $2^(n-1) -1$, the minimum negative number is $-2^(n-1)$

A final possible notation is to use "biased notation" in which the most negative value is represented as `0000 ... 0000` and the most positive value as `1111 .... 1111` with $0_10$ being represented as `10 ... 00`. The name comes from the fact that the notation can establish an arbitrary bias so the number such that the number plus the bias has a non-negative representation

In RISC-V a word has 32 bits, sometimes a 12-bit or a 20-bit "immediate value" needs to be stored

A register is able to store a single word (data needs to be loaded from the memory onto the register in order to be processed)

`t0 <- t0 + 15`
The register `t0` is 32 bits but the immediate constant `15` is 12 bits (which is sign-extended to 32 bits in order to be added)

= Hexadecimal Notation and Storing Data in Memory
Within four bits we store the base-10 numbers 0-15, base 16 can represent these numbers with a single character. (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, a, b, c, d, e, f)

Example `ECA8 6420` $arrow$ `1110 1100 1010 1000 0110 0100 0010 0000`

$+19_10 arrow$ 0000 0000 0000 0000 0000 0000 0001 0011 $arrow$ 0x00000013

To store 32-bit numbers in memory we group bits into 8-bit groups called bytes (therefore 32-bit numbers are 4 bytes)

The least significant byte (is the lowest order byte, with the "least" value) similarly the most significant byte is the highest order byte

The index of each byte is called its "address", whether we store the bytes in big-endian or little-endian order is not standardized (in general)

Some places in memory do not have an address, they have a name. A register in a processor does *not* have an address, they have names. Ex. "s0" "s1" "t1" "t2" (they have numbers associated but they are NOT indexable)

In RISC-V an integer is represented by 4 bytes (u32 or i32), a memory address references a single byte in little-endian order.
```
0x10001017 0x00
0x10001016 0x00
0x10001015 0x00
0x10001014 0x0B
```
In a little-endian system the word would be `0x0000000B`, a big-endian system the word would be `0x0B000000`

= Organization of a Computer & Memory Addressing
A computer contains a processor and memory. The processor contains "registers", physically a register is a simple circuit that stores a number of HIGH/LOW voltages (which functionally acts as memory)

Registers store data currently being used by the processor. 
The processor and memory are connected by an "address bus" and "data bus". The address bus is a one-way data flow from the processor specifying the data address of interest. The data bus is a two-way data flow for transferring data

The program counter is a special register that stores the memory address of the next instruction.
The instruction register contains the current instruction to execute

== RISC-V
RISC-V is an open source architecture and instruction set made by Krste Asanovic and David Patterson


== Arithmetic Operations
Arithmetic operations follow three-operand notation (two sources and one destination), the destination being the location to store the result, the sources acting as the operands to the function

Example:
```riscv
add a, b, c # a <- b + c
addi a, b, 20 # a <- b + 20
sub a, b, c # a <- b - c
addi a, b, -20 # a <- b + -20 (note: no subi)
```
Immediate operands are literal constant values 

Pseudo-instructions are instructions that map to one or more instructions (sometimes they may even be formally defined in the instruction set)

```C
f = (g + h) - (i + j);
```
Assume `f` `g` `h`, ... are all loaded into registers
```riscv
add t0, g, h # assuming f, h, j, i, g are registers (they're not)
add t1, i, j
sub f, t0, t1
```
More accurately `f <-> s0, g <-> s1, h <-> s2, i <-> s3, j <-> s4`, this distinction is arbitrary but it is important to keep track
```
add t0, s1, s2 # t0 <- g + h
add t1, s3, s4
sub s0, t0, t1
```
Arithmetic instructions use register operands, RISC-V has a 32 x 32-bit register file (i.e 32, 32-bit registers), registers are numbered from 0 to 31 (but these are NOT easily accessed like memory)
A "word" is formed by 32 bits

Registers are also given mnemonic names. 
- t0, t1, ... t6 for temporary values
- s0, s1, ..., s11 for saved values
- Textbook uses the notation x0-x31

== Addressing an Integer Array
Memory is often displayed skipping by word size. A word is the most used data unit in a processor (In 32-bit RISC-V, a word has 4 bytes (32 bits))

The `lw` (load word) instruction takes a value from memory into a specified register. The `sw` (store word) instructions take a value from a register and stores it into memory 

```C
A[0] = h + A[2]
```
Assuming `h <-> s2 A <-> s1`

```asm
lw t0, 8(s1)  # t0 <- A[2] 8 bytes into s1
add t0, t0, s2 # t0 <- h + A[2]
sw t0, 0(s1) # A[0] <- t0 (note that the first operand is the register containing data, not the destination)
```

== Register vs. Memory
- Registers are faster to access than memory (no need to move through traces)
- Operating on memory data requires loading and storing (more instructions)
- Compiler will typically use registers for variables as much as possible
  - Only spill to memory for less frequently used variables
  - Register optimization is important for compilers

=== Design Principle behind RISC-V
The design principles behind RISC-V makes the common case fast (i.e small constants are common, immediate operands avoid an additional load)


=== Memory Operands
Main memory used for composite data (any l-value), words are aligned in memory (words must start on addresses that are divisible by 4 bytes)

== Transferring Data between Memory and Registers
=== A `lw` execution
A third bus the "control bus" sends an instruction indicating whether the given instruction is a load/store for the data bus

For a `lw` instruction the "Read" control is sent to the memory controller, alongside the address and send the data at the memory address to the data bus for the processor register to receive.

Note instructions are also needed to be accessed from memory.

= Binary Representation of Instructions
Instructions are data like anything in our computer. Instructions are encoded in a binary representation called "machine code"

- RISC-V instruction representation is tried to be kept as "regular" as possible (meaning a small number of formats, applicable for many different instructions)

- An instruction is encoded as a 32-bit instruction word.

== R-Type
Most arithmetic instructions of an R-Type. R-Types are represented in memory as
```
(31) funct7 | rs2 | rs1 | funct3 | rd | Opcode (0)
```
The opcode, func3 and func7 (for being 3 bits and 7 bits) tell the processor classify the instruction

opcode: specifies the format (all formats contain an op-code in the lowest 7 bits) and operation of an instruction
funct7/func3: together specifies the variant of an instruction to be exected
rd: is the register destination operand
rs1: is the first register source operand
rs2: is the second register source operand

```
add t0, s7, s5
```
`t0 <-> x5`
`s7 <-> x23`
`s5 <-> x21`

== I-Type
I-Type instructions represent many instructions which utilize immediates
```
(31) immediate rs1 func3 rd op (0)
```
op is 7 bits
rd is 5 bits
func3 is 3 bits
rs1 is 5 bit
immediate is stored as 12 bits (these are in the same location as the funct7 and rs2 bits in the R-type)

== S-Type
```
(31) imm[11:5] rs2 rs1 func3 imm[4:0] op
```
imm[4:0] and imm[11:5] represent slices of the immediate bytes
these are stored separately to keep the regularity of the instruction set

== U-Type
These instructions only have destination registers and upper higher-order 20-bit immediate
The remaining 12 bits of a 32-bit immediate are implicit zeros
```
imm[31:12] rd op
```

== Branching
Branch statements are used for conditionals and loops (an unconditional branch is called a jump)
Branch instructions will ask for a label, NOTE: labels are only used in assembly code, they do not exist outside of the code but represent an offset of the program counter to jump to.

Branching instructions utilize the SB-Type instruction.

== SB-Type

```
(31) imm[12|10:5] rs2 rs1 func3 imm[4:1|11] op (0)
```
Immediate bits [10:5] are placed here because they match the S-Type instruction (similarly with bits [4:1])
The highest order bit is also always the sign bit

We stored an immediate because we must store the offset of the label. For example if the label is 3 instructions ahead (...0000 -> ...000C) we need to encode the difference (12) in 13-bit binary
```
12 -> 0 0000 0000 1100
```

In 32-bit RISC V, it is viable for there to be 2 implicit zeros (since all instructions must be on addresses divisible by four), however, to increase regularity with 16-bit RISC V, only a single implicit zero

== Zero
x0 is the register with the constant zero, it is hard-wired and grounded therefore cannot be overridden
The constant zero is useful for a number of intructions
- moving between registers `add t2, s1, zero`
- setting a variable to 0 `add s4, zero, zero`
- performing unconditional jumps `jal zero LABEL`

== Jumping
Jumping is an unconditional branching to an address. `jal` (jump-and-link) has a longer range than a branch instruction as a consequence of not needing to specify source resources

The 'and-link' portion of the instruction, takes a register to store the return address, `ra` is the return address register and is typically the register passed with `jal`

== UJ-Type
The UJ-Type is the "unconditional jump" type that can store a 21 bit immediate (22 bit implicit)
```
(31) imm[20|10:1|11|19:12] rd op (0)
```
Bits 12-19 are stored in there position for regularity (they take the place of funct3 and rs1)
The sign bit is still the most significant bit

It is uncommon for humans to need to parse the immediate value by hand, thus RISC V prefers a hardware-oriented binary format which promotes regularity

= Logic Instructions
`slli` (Shift Left Logical Immediate) is used to used to shift the bits in a source register `rs1` to a destination register `rd` by the immediate

For a base-2 unsigned number, a logical left shift is equivalent to multiplying the number by two (2^4 -> 2 \* 2^4 -> 2^5).

Left shifts can be used for
- Quick multiplication by 2
```
slli t2, s0, k -> t2 = s0 * 2^k
```
- Moving lower half of a word to the upper half

Shifts with an immediate use a *modified* I-Type format
```
(31) func6 immediate[5:0] rs1 func3 rd op (0)
```
This modified I-Type format does not show up on the green sheet.
- A shift only needs the lower 6 bits of the I-type format's 12 bit immediate, thus the additional bits are used to classify the logical instruction

`sll` shifts the first source register `rs1` by the value stored in `rs2` and stores the result in `rd`, this is an R-Type instruction

Likewise, logical right shifts work intuitively.

== A quick aside on decimal-binary conversation
In decimal,

$9,9990,099 = 10,000,000 - 10,000 + 100 - 1 = 10^7 - 10^4 + 10^2 - 10^0$

Likewise in binary

$0001 1111 1100 0111 1100 = 2^17 - 2^10 + 2^7 - 2^2 = (2^6 - 1) times 2^10 + (2^5 - 1) times 2^2 = ... $

which is much easier to compute.

== Arithmetic Right Shift
*Arithmetic right shifts (`srai`)* keep the convention that shifting performs integer division by powers of two
- No arithmetic left shift
- The arithmetic will pad (to the right) by the sign-bit
- The equivalent non-immediate instruction is `sra`

== Bitwise Logical Operations
`and` is a bitwise and acting on 2 registers and taking the "logical and" FOR EACH bit. Note the difference between "bitwise and" and "logical and" (for $1010_2$, $0101_2$ bitwise and will return $0000_2$ while a "logical and" would return true)

Similarly a bitwise `or` and bitwise `xor`

There also exists immediate versions of each logical operation

`xor _, _, -1` performs a bit-flip
- two 32-bit numbers will only be zero if they are the same!

A workaround to an error in RARS is to represent negative (or hexadecimal values) as their decimal value for logical instructions
Loading an immediate and shifting can perform a bit mask to similarly achieve a comparison of bits

== Aside on Pseudo-instructions
`li` can load an up-to 32-byte immediate into a register

```
lui s0, 0x0FFF
li s1, 0xF00
or s0, s0, s1
```
NOTE: `addi` is harder to reason about because the immediate is SIGN-EXTENDED! (WATCH OUT FOR THIS)

= Storing Arrays
Recall that the following C syntax is equivalent `a[i]` to `*(a+i)`. Similarly in RISC-V assembly, the value in an array, A (with the address stored in some register) of type T will be stored at `A + sizeof(T)*i`

An example using a null-terminated string
```
add t1, s4, to # t1 <- name + k
lbu s0, 0(t1) # x <- name[k] (note lbu, not lw)
```

If the array contains 32-bit integers, $i$ needs to be multiplied by 4 (`slli t0, t0, 2`) to correct index by the size of the data

= Conditional Instructions and Loops
We have learnt about different types of branch instructions `beq`, `bne`, `bgeu`, etc. as well as unconditional jumps like `jal`. We will now study basic loops and conditionals

== While Loops
For the following C code, with the assumption `i := s3` `j := s4`, `k := s5`, `base of save := s6` (where save is an array of 32-bit ants)
```C
while(save[i] == k)
    i = i + j;
```

```
slli t1, s3, 2 # t1 <- i * 4
slli t2, s4, 2 # t2 <- j * 4
add t1, s6, t1
Loop: lw t0 0(t1)
bne t0, s5, doneLoop
add s3, s3, s4 # loop body
add t1, t1, t2 # increment 
jal zero, Loop
doneLoop:
  ...
...
```

== Signed vs Unsigned Comparison
`slt` and `sltu` `slti`, etc. always compare using signed semantics (that is, negative numbers can exist)
```
slt t0, s0, s1 #signed
```
False if $-1_10$
```
sltu t0, s0, s1 #unsigned
```
True if $-1_10$ since that is $2^32-1 $

Note this allows us to make the comparison $0 <= x <= y$ very easily. In essence $x < 0 or x >= y$ can be made using the instruction
```
bgeu x, y, someLabel
```
True when x is negative in two's complement and true when x is greater than the bounds of y

== Basic Block
A basic block is a sequence of instructions with *no branch targets* (except at the beginning), *no embedded branches* (except at the end)

This gives us the guarantee that if the top of the block is executed, the bottom block of the sequence is also executed

= Programming Example
The `la` (load address) pseudo instruction allows us to retrieve the address of certain parts of a RISC-V program (labels but also specific parts of the `Data` segment of our program)

`la` is a pseudo instruction which is comprised of a `auipc` (add upper immediate program counter, which stores the program counter + immediate to a given register) and an `addi` (to the program counter)

`jalr` is an instruction which means "jump and link register", which jumps to the memory address stored in a given register

See slides for full example. Most important thing to remember is that in order to compare bitmasks, a branch instruction is required (since you can compare the bits like numbers)

= Procedure Calls
A *Callable Unit* is something we understand to be able to be called (perform work and then return)
- Procedure
- Function (Can be pure vs. non-pure)
- Routine
- Subroutine (This is a common nomenclature for assembly functions)
- Subprogram
- Method (Associated with Object-Oriented Programming)

A function that does not call any other functions is called a *leaf function* (think, leaf node in a tree)

*Any none leaf function is a "caller"* All functions are trivially "callee"s by the nature that they are a function and expect to be called.

In RISC-V there is only a single register, `ra` to store the return address, but if we have multiple non-leaf function calls, how is the value of `ra` saved before being overridden by another function call? *The stack frame*

== What goes into the stack
- the value of the register `fp` (frame pointer)
- the value of the register `ra` (if the function calls another function)
- registers that are modified by the function
- local variables

The top of stack typically starts at the end of memory and moves towards lower memory addresses (the start of free memory on the stack is given by the stack pointer, `sp` is a special register that contains the ADDRESS o the top of the stack)

Before returning, non leaf functions must
+ Restore the value of `fp`, `ra`, etc.
+ Increment the stack pointer (to free the stack frame)
+ Then return to the address given by `ra`

`gp` is the global pointer, which points to the data segment for easy offset into static data

= Calling Conventions
All instruction sets more or less will give a number of conventions, while optional, these give a framework for code to work together (especially between developers)

These conventions usually ensure the safety of some register state. Without convention, saving the entire register file is required to ensure state is preserved

The conventions:
+ Any values that are stored in s0-s11 must be the same before and *after* calling a subroutine
+ Callee must save the values of s0-s11 (if they utilized them, leaf functions often don't)
+ Before returning, the callee must restore the value of s0-s11 (if they have been mutated)

+ Any values that are stored in t0-t6 or a0-a7 have *no* guarantee before and *after* calling a subroutine (especially the `a` registers since presumably you are getting a returned value)
  + This means callees can use, t0-t6 and a0-a freely

== Registers Used for Procedure Calls
`a0-a1` are the two registers in which to pass parameters, and for return values
`a2-a7` are six arguments in which to also pass parameters
If more arguments are needed to be passed, then space should be made on the stack and a pointer be passed through the `a` registers

== Caller-Save vs. Callee-Save
Registers can be categorized into Caller-Save vs. Callee-Save. Caller-Save require the register to be saved by the caller if they care about the contents of the register, Callee-Save require the register to be saved by the callee if they care about the contents of the register 

`ra` is caller-save, `sp` is callee-save `t0-t6` are caller-save `s0/fp` (the `x8` register) is callee-save `s1-s11` are also callee-save, `a0-a7` is caller-save (by intended design) 

== How is a function called?
A function cannot be executed unless it is called by another function ($-> "every function is a callee"$)
Every function is expected to save the `s0-s11` registers

Leaf functions do not call other functions, and can manipulate callee-save registers without having to worry about saving/restoring their original values

== The need for a Frame Pointer
```c
int bar() {
  int x, y;
  x = x+y;
  if(...) {
    int a[3];
    y = x+y;
  }
  x =x+y;
}
```

How much space should be allocated on the stack? We need space for `x`, `y` and also `ra`

The statement `x = x + y` requires that we load `x`, `y` from memory
```
lw t0, 4(sp) # t0 <- x
lw t1, 0(sp) # t1 <- y
add t0, t0, t1 # t0 <- x + y
sw t0, 4(sp)
```

When we reach the if-statement (and its inner scope), we allocate space on the stack for `a`. But now how would you load the values of `x` and `y`? Since the stack pointer has moved

The frame pointer always points at the beginning of a function's stack frame (most significant address)
- If we decide to use the frame pointer, both the stack pointer and the frame pointer need to be changed
```
lw t0, -4(fp) # t0 <- x
lw t1, -8(fp) # t1 <- y
add t0, t0, t1 # t0 <- x + y
sw t0, -4(fp)
```

== A conventional function example
```asm
findLargest:
  # a0 is a pointer to an array of integers
  # a1 is the length of the array
  # a2 is an index into a comparator function
  #   takes the values to comapre in a0 and a1
  # register usage:
  # s0 still store the address of the currently largesg=1
  # s1 wil store the address of my current elem
  # s2 will store the current index
  # s3 will store length
```

```
pseudocode:
maximalElem <- a[0]
curInd <- 1
while curInd < length:
  cmp(maxialEemem
  if a0 == 0:
    maximalElem <-  a[cur]
  ++cur
)
return maximalElem
```

```asm
sw ra -4(sp) # store ra in the next word
sw s0 -8(sp)
sw s1 -12(sp)
sw s2 -16(sp)
sw s3 -20(sp)
sw s4 -24(sp)
addi sp, sp, -20

mv s1, a0 # a0 <- &a[0]
lw s0, 0(s1) # init s0 to be the largest value so far
add s2, zero, zero # s2 <- 0
mv s3, a1 # s3 <- len(a)
mv s4, a2 # s4 <- &cmp

loop:
  lw a1, 0(s1)
  mv a0, s0
# This is how you call functions!
  jalr ra, 0(s4) 
# a0 will be 1 if the value we gave in a0 > a1 (0 otherwise)
  bnez a0, loopUpdate
  mv s0, 
  # mv s0, a1 is a MISTAKE (a1 is caller-save)
  lw s0, 0(s1) # works but suboptimal
loopUpdate:
  addi s1, s1, 4
  addi s2, s2, 1
  blt s2, s3, loop

exit:
  mv a0, s0
# reverse deallocation of stack frame and restoring values
  addi sp, sp, 20
  lw ra -4(sp)
  lw s0 -8(sp)
  lw s1 -12(sp)
  lw s2 -16(sp)
  lw s3 -20(sp)
  lw s4 -24(sp)
  ret
```

= Recursive Functions
We noted that for nested calls, the callee need to save `ra` and callee-saved registers (that it clobbers) (as well as restore these values before returning)

Note that a recursive function both can have a leaf (base case) and a non-leaf (recursive case)

See slides for complete recursive example

Memory state and register state dictate at which recursive depth/which function call we are on in a recursive call.

= Strings (and Arrays)
Just as we have `lw` and `sw` (load word and store word), we have `lb` and `sb` (load byte and store byte). The store byte operations are signed (meaning they will sign-extend the byte to 4-bytes)
- There are unsigned variants of these operations `lbu`
- `sb` stores the *right-most* byte of a 32-bit word

We also have halfword operations
- `lh` (Sign extend a halfword to 32-bits)
- `lhu` (Zero extend a halfword to 32-bits)
- `sh` (Store the *right-most* halfword of a word)

Note store operations depend on your system endian-ness (little endian in our case)

Reminder that the size of the structure must be padded to be divisible by the size of the largest data type stored in the structure.

== `strcpy`
```C
void strcpy(char x[], char y[]) {
  int i;
  i = 0;
  while((x[i] = y[i]) != '\0') i+= 1;
}
```

Assume `s0: i`, `x: a0`, `y: a1`
```asm
strcpy:
  addi sp, sp, -4
  sw s0, 0(sp)
  add s0, zero, zero
loop:
  add t1, a1, s0
  add t2, a0, s0
  lb t3, 0(t1)
  beqz t3, exit
  sb t3 0(t2)
  addi s0, s0, 1
  j loop

exit:
  addi sp, sp, 4
  lw s0, 0(sp)
  ret

```

== `jalr`
Although the `jalr` is an I-type, the zero bit of the immediate is zeroed out by hardware

Note you can use `jalr` for dynamic dispatch (by calling a function pointer)

= Performance
Some things that determine the performance of a program are:
- Algorithm (determines the number of operations executed)
- Programming language, compiler, architecture (Determine the number of actual machine instructions per operation)
- Processor and memory system (Determine how fast instructions are executed)
- I/O (including OS, determines how fast I/O operations are executed)
Operations are defined to be an abstraction provided by a high-level programming language 

How do we define performance? A complete of metrics we could use is
- Response Time (how long it takes to do a task)
- Throughput (the amount of work done per unit time "tasks/hour")
- Latency (amount of time until the first response)

Consider two processors (one with 320 MHz, `A` and one with 1.5 GHz, `B`)
- The response time of `B` is lower and the throughput of `B` is greater
Consider multiple parallel processors of the same kind compared to a single processor of the same kind
- The response time will be the same (each individual processor cannot perform instructions faster)
- The throughput will of course be higher though

== Relative Performance
Performance can be thought of as a "speed" i.e
$
"Performance" = "Distance" / "Execution Time" = "Task" / "Execution Time" = 1 / "Execution Time"
$
We can typically take a task to be a single unit $1$

Dividing the performance of two performers gives us a metric for determining the relative performance between them, $n$.
$
n = "Performance"_1 / "Perfromance"_2  = "Execution Time"_2 / "Execution Time"_1
$

== Measuring Time
We can use the Unix command `time` to measure the time of execution of programs.
```
> time program.out
real: ...
user: ...
sys:  ...
```
- real indicates the "real" elapsed time, 
- user indicates CPU time (the time spent on all cores, multiple core times are summed together), 
- system time indicates the amount of time spent using I/O (or talking to the operating system)

= Clock & Frequency
The term "clock rate" and "frequency" are often associated with a processor
== CPU Clocking
A "clock period" measures the clock of our CPU (a special circuit within the processor), the circuit sends a high signal and low signal for two equal periods of time

The period is the time between low-high transition or high-low transition (analogous to period in harmonic oscillations) (seconds / cycle)

During each clock period, computations and data is transferred (i.e work is done)
In between clock periods, the state of your processor is updated, and is also reliably able to be read (without fear of a register or piece of data changing)

The clock frequency is the number of clock cycles per second (i.e $1/"Clock Period"$) (cycles / second)

$
"CPU Time" = "# of CPU Clock Cycles" / "Frequency"
$

== CPI (Clock Per Instruction)
CPI is the number of clock cycles per instruction. CPI is a *weighted average*, a CPU does not necessarily have a corresponding CPI

$
"CPI" = (sum_i^n "Cycles/Instruction"_i times "Instruction"_i)/ n
$
Notice that CPI is a metric that depends heavily on the program. That is the number of instructions are determined by the program itself, the instruction set architecture and the compiler

CPI itself is determined by the CPU hardware but also by the mix of instructions in the program for which CPI is calculated on

$
"# Clock Cycles" = "# Instructions" times "CPI" \
"CPU Time" = "# Instructions" times "CPI" times "Clock Cycle Time"
$

$
"CPU Time" = "Instructions"/"Program" times "Clock cycles"/"Instruction" times "Seconds" / "Clock cycle"
$

= Power, Multiprocessor, SPEC, Amdahl's Law
== Power Trends
In CMOS (Complementary Metal–Oxide–Semiconductor) IC technology $ "Power" prop "Capacitive load" times "Voltage"^2 times "Frequency" $

The heat generated by a chip is much greater because there is a smaller area for that heat to dissipate

At around 2004-2007 we reach modern frequencies of 3-4 GHz, performance gains thus came from multi-core processors.

#definition(name: "Instruction Level Parallelism")[
  The ability to execute multiple instructions at one on hardware (DIFFERENT FROM MULTITHREADING)
]
Instruction Level Parallelism is hidden from the programmer but stems from the desire to reduce dead space fetching instructions (and earlier parts of the chain of execution that may sit idle otherwise)

== Multicore processors
Per-core performance does not change, however the number of cores improves the density at which instructions can be executed. A program written for a single core will not necessarily see a performance improvement, requires explicit parallel programming (but this can cause dead locks, race conditions , load balancing as well as needing to be thread safe)

== SPEC (Standard Performance Evaluation Corporation)
A non-profit organization of ~80 member organizations & associate to establish an unbiased benchmark 
- Made up of a "Research Group", "Graphics and Workstation Performance Group", "High Performance Group" and the "Open Systems Group" (A subset of this is the "CPU Working Group")

=== SPEC CPU Benchmark
A CPU benchmark does not necessarily reflect real-world performance, benchmarks are written to attempt to only utilize the CPU (rather than I/O operations, memory, etc.)

SPEC CPU2006 and SPEC CPU2017 are a batch of programs of these benchmarks

Caches are often split into "I" for instructions and "D" for data

== Amdahl's Law
Improving a single aspect of a computer does not necessarily lead to a proportional improvement in overall performance.
Even a "perfectly parallelize able program" there is an overhead in parallelizing programs.

$
T_"improved" = T_"affected" / "improvement factor" + T_"unaffected"
$

This law says that a certain improvement factor does not necessarily equal a proportional overall improvement factor

The pitfall of the performance metric MIPs (Million of Instructions per second) is that not all instructions are made equal!
- Doesn't account for differences in ISAs between computers
- Doesn't account for differences in complexity of instructions

All in all, benchmarks are the best performance measure

= Bubble Sort

Recall bubble sort is an iterative $O(n^2)$ algorithm which uses $n$ pair-wise comparisons to ultimately sort a collection.

In C, `swap` can be written as
```C
void swap(int v[], int k){
  int temp;
  temp = v[k];
  v[k] = v[k+1];
  v[k+1] = temp;
}
```
In RISC-V, `swap` can be written as, a0: v and a: k
```asm
swap:
  slli a1, a1, 2
  add a0, a0, a1
  lw t0, 0(a0)
  lw t2 4(a0)
  sw t0 4(a0)
  sw t2 0(a0)
  ret
```

In C, `sort` can be written as
```C
void sort(int v[], int n){
  int i, j;
  for(int i = 0; i < n; ++i) {
    for(int i-1; j >= && v[j] > v[j+1]; j-= 1){
      swap(v, j);
    }
  }

}
```

In RISC-V `sort` can be written as,
```asm

sort:
... # see slides, this example is long
_sortExit:
```

Some takeaways from exploring bubble sort is that
- Compiler optimizations are sensitive to the algorithm
- Nothing can fix a dumb algorithm

= Array Indexing and Pointers
In assembly, sometimes it may behoove the programmer to work with the pointer directly of an array rather than an index

= Polling, Interrupts, Watchdog Polling
== Interrupts and Exceptions
#definition(name: "Interrupt")[A signal external to the program that takes control from the program to take control of the CPU]
- Typing on a keyboard, clicking on a mouse are interrupts
- Power failures (in this example, a power failure is a very high priority interrupt where the operating system must ensure its bookkeeping remains valid)

#definition(name: "Exception")[A signal internal to the program that interrupts the program (in some cases for unexpected behaviour). Caused by instruction execution]
- Segmentation faults, unaligned access are exceptions

Simultaneity on a CPU is not simultaneous but it is a very quick switching between programs (on the order of picoseconds)

When an interrupt occurs and the currently executing program leaves normal processing to go to the *exception handler*


When an exception occurs
+ the address of the instruction that caused the exception is saved (to a special register "User Exception Program Counter" or "uepc")
+ Jump to a specified address (address stored in the "User Trap Handler" base address or "utvec" in os-reserved memory)
  - When we jump we need to include the reason for the exception (keyboard interrupt, seg. fault, etc.) into the *cause register* and also the instruction in UEPC

The cause register has bytes of instruction types, these bytes can be used with vectored interrupts to handle many different cases efficiently by having `utvec` store word-aligned array of function pointers
- the least-significant bit of `utvec` denotes whether we are in vectored mode or not
- in normal mode `utvec` will jump to its memory address
- in vectored mode `utvec` will set PC to 4 \* causeNumber + BASE field

== Polling
Polling is an alternative to handling interrupts immediately

The benefits of polling are that it is a controlled query for and consistent (i.e we will not randomly interrupted), but the downsides are that any poll that is not ready yet is strictly wasted time

Polling is a preferred method on embedded systems interacting with hardware

Ex. periodically check I/O status registers (device ready? perform operation, error? handle appropriately)

Note: Interrupts are a special case of an exception

== In RISC-V

The `ucause` register indicates the reason an exception/interrupt was raised

The `ustatus` register is a CSR register. The lowest order bit determines whether user interrupts are enabled

The `uie` register is the user interrupt enable register. Different bits correspond to enabling different types of interrupts. 

Each CSR instruction requires 12 bits to specify which CSR register they refer to (there are 4096 CSR registers)

== Atomic Read-Modify-Write Operations with CSR
The `csrrw` instruction is an I-type instruction (the immediate is the CSR), it reads the value of a CSR to a given source register and writes the value of another source register to the CSR

This instruction is *atomic*, i.e the read/write happens or neither of them happen!

There also exists `csrrc` instruction is the "read and clear" instruction, a source register will read the value of the CSR and then a bitwise `and` is performed with the negation of the other source registers value

There are exists `csrrs` instruction is the "read and set" instruction, a source register will read the value of the CSR and then a bitwise `or` is performed on the CSR
An immediate type variant of these instructions also exists

== Privilege Levels
At different privilege levels, parts of memory become available and certain pieces of hardware become available

Each level has its own set of CSR's. The operating system ensures that no user process accesses illegal memory or hardware

+ Machine 
  - Firmware level, highest privilege
  - All instructions are allowed (including Mstatus)
+ Supervisor
  - Sstatus instructions are allowed
+ Reserved
  - This privilege level is reserved, currently unused
+ User
  - The user at which user-level programs operate
  - CSR's are prepended with `u` and cannot acccess Mstatus or Sstatus instructions

== `ecall`
Users cannot directly access hardware, in order to complete these we need "syscall"s or "ecall"s in RISC-V

Syscalls are usually implemented as a user-forced exception.Requests can even percolate to higher privilege levels.

There is no case where the user-level can direct a machine-level environmental call

`ecall`s behave like "sub-routine" calls, the result of `ecall`s will be placed in `a` registers


== Context Switching in the Linux Kernel 
- Synchronous (ecall)
  - save caller-save registers (callee-save registers are not saved, i.e ecall's follow procedure calling conventions)
- Asynchronous (exceptions and interrupts)
  - ALL registers need to be saved

For example when executing `printf`, the ecall arguments need to be prepared. Once the ecall executes, the context of the CPU is switched to a higher privilege and prints the given arguments to the screen and then return back to the user code (switching context again)

#definition(name: "Vertical Trap")[A trap that increases privilege level]
#definition(name: "Horizontal Trap")[A trap that occurs at the same privilege level. Can be implemented as vertical traps that return control to the less-privileged mode (i.e Kernel -> Machine -> Kernel)]

== Exception Codes
For the most part mimic privilege levels:
+ User software interrupt
+ Supervisor software interrupt
+ Reserved
+ Machine software interrupt

== Asynchronous Exception Handler
An asynchronous exception handler is required to save all registers that it uses. 

- The handler *cannot* save registers to the stack, in the event of an exception, there is no guarantee that the stack pointer is not clobbered!

There are two cases to consider when considering where to store data
- A re-entrant exception handler
  - A handler which allows exceptions to occur
  - In this case, you can create a stack in kernel memory
- A non re-entrant exception handler
  - A handler where exceptions CANNOT occur

=== A re-entrant exception handler
```asm
.data
iTrapData: .space 2000

...

.text:
atStartUp:
csrrw t0, 0x040, t0 # t0 <- uscratch; uscratch <- t0
la t0, iTrapData
addi, t0, t0, 2000 # move iTrapData to the lowest memory address
csrrw t0, 0x040, t0
```
`ksp`: "Kernel Stack Pointer"

The `uscratch` register is free to store whatever we want, in this it will store the `ksp`

Exceptions can only be enabled when `ksp` is in a valid state, thus for a small part of the handler, exceptions must be disabled

```riscv
handler:
csrrw t0, 0x040, t0 # t0 <- ksp; uscratch <- t0
sw 51, -4(t0)
addi t1, t0, -16 # t1 <- updated ksp
csrrw t0, uscratch, t1 # t0 <- t0 original val, uscratch <- updated ksp
# exceptions can now be enabled here onward since uscratch is in a valid state

... # do handler work

# we need to pop stuff off kstack so we need to disable interrupts
csrrw t0, 0x040, t0
addi t0, t0, 16
csrrw t0, 0x040, t0
# enable exceptions

```
=== A non re-entrant exception handler
Registers can be saved anywhere in the reserved data area
```riscv
csrrw a0, uscratch, a0
sw t0 , 0(a0)
sw t1, 4(a0)
sw a1, 8(a0)

# note it is optional to store a0, it can remain in uscratch

```
== Where do disabled interrupts go?
Interruptions that occur while the disabled used the `uip` register and mirrors the layout of `uie` register

Many interrupts can occur during the execution of an exception handler. A non-reentrant handler can stall for a long time, to prevent this some devices will store interrupts in a queue.

= Strings
== Basic String Function
Consider the null-terminated strings, 'Veronica', 'Xinmeng', 'Malcolm', 'Haotian', 'Sanae', 'Taylor'

We know that strings are null-terminated array of characters and characters are of size 1 byte (and thus can be aligned with any address in memory)

```riscv
strlen:
  mv t0, a0
  addi a0, zero, 0
  _strlenLoop:
  addi a0, a0, 1
  addi t0, t0, 1 
  lb t1, 0(t0)
  bnez t1, _strlenLoop
  ret
```
== String Arrays
String arrays are obviously an array of pointers, often times these arrays are null-terminated or terminated by -1
```riscv
maxlen:
  # s0: largest len so far
  # s1: store array of student 
  addi sp, sp, -12
  sw ra, 0(sp)
  sw s0, 4(sp)
  sw s1, 8(sp)

  mv s1, a0
  add s0, zero, zero

  maxLenLoop:
    lw a0, 0(s1)
    xori a0, zero, -1
    beq t0, s1, maxLenLoopDone
    jal ra, strlen 

    bgeu s0, a0, maxLenLoopSkip
    mv s0, a0
    maxLenLoopSkip:

    addi s1, s1, 4

    addi t0, zero, -1 
    bne t0, s1, maxLenLoop
  maxLenLoopDone:
  mv a0, s0
  lw ra, 0(sp)
  lw s0, 4(sp)
  lw s1, 8(sp)
  addi sp, sp, 12
  ret
```

```riscv
sumax:
addi sp, sp, -12
sw ra, 0(sp)
sw s0, 4(sp)
sw s1, 8(sp)

mv s0, a0
add s1, zero, zero

sumaxLoop:
  xori t0, zero, -1
  lw a0, 0(s0)
  beq a0, t0, sumaxLoopDone

  jal ra maxLen
  add s1, s1, a0
  addi s0, s0, 4
  j sumaxLoop  

sumaxLoopDone: 
mv a0, s1
lw ra, 0(sp)
lw s0, 4(sp)
lw s1, 8(sp)
addi sp, sp, 12
ret
```

= Passing by Value vs Reference (pointer)
Recall, you should prefer for any datatype larger than an integer to pass by pointer rather than pass by value

Passing by value requires the value to be memcpy'd onto the stack requiring much more work (and many more instructions)


= Synchronization
We have previously seen that single core performance plateaued, to see better performance multi-core processors were developed but in order to access these performance gains, changes in the programming were required 

A simple multithreaded program that accesses the same memory address causes a synchronization issue. Threads of the same process share memory while different processes have different memory
- This problem stems from the fact that registers are both local to their processing cores
- Solving this problem requires a hardware-level fix
- This is called a "data race"

A better version of synchronization is an acknowledgement of whether an access to memory fails because the memory is already owned. This requires an atomic operation 

Solutions
- Atomic swap instruction of register and memory, we can use the value read from the memory address to determine our next action
  ```riscv
  li t1, 0
  waitLoop:
  atomicSwap t1, -80(gp) # if we read 1, we know that the mutex is already in use
  bnez t1, waitLoop # this is a spin lock
  ```
  This fake example uses an atomic swap to create a spinlock
- A pair of atomic instructions (`lr.w` and `sc.w` in RISC-V)
  - Each pair must always be together
  - Store conditional returns a zero to `rd` if the location has not changed since the paired `lr.w` (if it fails `rd` is non-zero)
```riscv
li t5, 1
addi t3, gp, -80
waitLoop:
lr.w t1, (t3)
bnez t1, waitLoop
sc.w t4, t5, (t3) # zero if write successful
bnez t4, waitLoop
```
- The hardware can support conditional writes by intercepting the data on the datapath

= Compile, Link, Load
Recall that assemblers will produce "object" files (of note, objects are not a final executable)

Before we can have an executable program, object files need to be *linked*, usually with other object files and standard libraries (one of the linker's job is to resolve unknown external symbols)
- Including code within the final executable program is called *static* linking
- *Dynamic linking* uses a shared space to store the library functions and links a library when it is called

#definition(name: "Position-independent code")[Assembly code that can run anywhere in memory without change]

One of the cons of static linking is the inclusion of duplicate code causes larger executable size, changes in object files need to be recompiled across all programs that use it, can lead to more memory usage as each program needs to load the library functions into memory

One of the cons of dynamic linking is that we incur an overhead cost

One of the biggest pros of dynamic linking is that it picks up new library versions automatically, alongside making the image slightly smaller


== Object Module
An object file is composed of a header, text segment, static data segment and relocation info
- A header contains a checksum, information about the type of files contents, etc.
- A text segment and static data segment contains the compiled machine code and static data
- Relocation info contains data for fixing PC-relative offsets that may get messed up in the inclusion of more code
- Symbol table contains a map of all global definitions and external references for other files
- And optionally, debug info for linking assembly into the original language code

== Linking Object Modules
+ Merge each segment (static data, text, etc.)
+ Resolve labels (and determine their final addresses)
+ Patch location-dependent and unresolved external symbols
  - Locations can be resolved at loading-time by a relocating loader but virtual memory resolves this issue
  - Additionally, programs can be loaded into an absolute location in virtual memory

== Loading a program
- The operating system loads a program from disk into memory
+ Then reads the header to determine segment sizes
+ Create virtual address spaces
+ Copy text and initialized data into memory ()
    - Strictly, all the text and data does not need to be loaded into operating system's memory at once, using page tables when the instruction is required and trapping to the operating system allows text to be loaded on demand. Called "page faulting"
+ Set up the command line arguments on the stack
+ Initialize registers (`sp`, `fp`, `gp`)
+ Jump to start up routine (`main`)

== Lazy Linkage
Changing an indirection table at runtime loading dynamically linked libraries by functionally changing a function pointer that originally points to code to load the linked libraries

= Computer Arithmetic: Addition and Subtraction
== Bit-wise Addition
Addition is implemented as a series of bit-wise additions

Bitwise addition has two operands and 1 carry-in with its outputs being a sum and carry-out 
- it is trivial to see that the bitwise add sum-out for a "half adder" (bitwise addition without carry-in) is an `xor` gate and the bitwise add carry-out is an `and` gate

A full adder can be simplified to the idea that 
- sum-out is on if one or three inputs are on 
- the carry-out is on if at least two inputs are on
See slides for complete 1-bit full adder 

Chaining multiple full adders creates a "ripple-carry" adder. A "ripple-carry" adder of `n` bits takes `n` time steps to complete (like a $O(n)$ algorithm)

An alternative to a ripple-carry adder is a carry "lookahead" adder which has two more outputs (a propagate and generate bits)
- Propagate asks whether to propagate a carry (iff $A or B$)
- Generate asks whether to generate a carry ($A and B$)
The worse case for a carry lookahead adder is a $O(n)$ but the parallelism between combined lookahead units still achieves saved cycles

== Subtraction
Two's complement and our adder circuit allow us to create subtraction

== Overflow
We can determine whether two addition operands overflow
- If the sign of the operands are *different* then overflow cannot occur
- If the sign of the operands are the *same* and the sign bit *changes* then overflow occurred

We can determine whether two subtraction operands overflow
- If the sign of the operands are the *same* then overflow cannot occur
- If the sign of the operands are *different* and the sign bit *changes* then overflow occurred
This is an analogous inverse to our addition heuristic

Compilers that require overflow be checked need to follow our above heuristics

For unsigned addition
```riscv
add t0, t1, t2
bltu t0, t1, overflow
```

For signed addition (w/ one known sign)
```
addi t0, t1, +imm
blt t0, t1, overflow
```

For signed addition (general case)
```
b < 0 => c < a
b>= 0 => c >= a
```

For multimedia, graphics and media processing operates on vectors of 8-bit and 16-bit registers (i.e 8 x 8-bit, 2 x 32-bit)

We can use a broken up large-bit (64-bit) adder. This technique is called SIMD (single-instruction, multiple-data)

= Computer Arithmetic: Multiplication and Division
== Unsigned Multiplication
Recall the long-multiplication strategy from elementary arithmetic, a similar strategy can be used to develop a multiplication circuit

In particular in base-2 all we need to do is determine whether to add a shifted value of the multiplicand

A particular challenge to overcome is the often need for a larger register (register in the number storage in ALU sense),
  - often the multiplicand and product register are 64 bits (as opposed to 32 bits)

A circuit for multiplication consists of a control test (which determines whether the digit of the multiplier is added) alongside a 64 bit implementation of an adder
  - each step of multiplication shifts the *multiplier* right by one
  - each step of multiplication shifts the *multiplicand* left by one (analogous to the 0 you add in long-multiplication)

*An Improvement*

*Note:* the multiplicand _can_ fit in a 32-bit register, an alternative strategy is to write the result of our add into the _upper_ bits to the product and then shift right later

Additionally, we also don't need a doubleword-sized adder, we can use a word adder that always add to the upper bits of the product

ADDITIONALLY, we also don't need a separate multiplier word-sized register, we can store the mutliplier in the lowest order half-word in the product register (because the space there is shifted out anyway)

*Time taken*
Notice that we perform *n* *n-bit* additions which results in an $O(n^2)$ operation. Additionally if we take our atomic operation to be the *n-bit* additions it is still $O(n)$

== Fast Multiplication
To improve the speed of the operation, we can throw more hardware at the problem. We can create additional registers for each intermediate result and $log_2(n)$ adders to combine the result, the trade-off is a much faster multiplication

A naive approach wastes the previous registers, a better approach is to *pipeline* operations

To pipeline is to use the previous parts of the circuit for the next computation (i.e no idle time for previous operations), this operation is only an improvement when there are multiple multiplication operands

== Multiplication in RISC V
In RISC-V we have a `mul rd rs1, rs2` instruction, the lower 32-bits is placed in the `rd` register
We also have `mulh rd rs1 rs2` instruction, where the higher 32-bits is placed in the `rd` register

As long as `mul` and `mulh` are consecutive instructions, only ONE multiplication for a single 64-bit product is performed 

We also have `mulhu` (multiply high unsigned) and `mulhsu` (multiply high signed (`rs1`) by unsigned (`rs2`))

== Division
Recall the long-division strategy from elementary arithmetic, a similar strategy can be used to develop a division circuit

A circuit for division consists of a control test (which determines after a subtraction between "current remainder" and the divisor whether to actually set the bit (i.e does our divisor actually divide our dividend))
  - If the current remainder is large enough to be subtracted by the divisor then the quotient gets a 1 in the lowest order byte
- Our division is stored in the upper bytes of a divisor register
- Importantly, if we do not want to actually divide our remainder, we restore the remainder using an inverse addition

Similar to the optimizations in the multiplication hardware, we can reduce the size of the divisor register and place portions of our quotient in the remainder register
- We can also use a smaller ALU (single-word vs. double-word)

== Division in RISC-V
In RISC-V we have `div` and `divu` for signed and unsigned division between two registers
Additionally we also have `rem` and `remu` for signed and unsigned division and getting the remainder between two registers.

RISC-V divide instructions ignore overflow and division by 0. Software must check for these manually if it is required.

Division and remainder aren't combined to a single operation when next to each other.

= Input & Output Devices
Computers utilize a number of input/output devices. This chapter briefly discusses how these devices are connected and used.

I/O controllers on the motherboard handle the communication between I/O devices and the processor. Interrupts and data from devices are sent along the Memory-I/O interconnect
  - These I/O controllers standardize the transfer to/from I/O devices and the processor.
  - I/O controllers have representation of I/O hardware registers. 
    - Status registers (read-only registers for reporting status/readiness)
    - command registers (write-only registers to cause the device to do something)
    - data registers (read OR write OR read/write depending on the device that facilitates the transfer of data between the device)

The Memory-I/O interconnect bus can be a 
- Parallel bus
  - A parallel bus sends all the bits in parallel for example 32 bits at once across 32 wires using data lines, address lines, control lines
- Serial bus
  - Consecutive transfer of bytes one-by-one which maintains order
- Switching bus

== Memory Mapped I/O
A simple strategy that associates an I/O device to a memory address

An "address" decoder captures I/O accesses when decoding memory accesses and forwards it to the OS to handle properly

A pro of Memory Mapped I/O is that it is simple and allows to reuse existing instructions

== I/O Instructions / Port-Mapped I/O
An alternative strategy uses separate instructions to access I/O registers. Similar to control and status registers, these instructions take a port from a set of predefined ports specified by the ISA.

== Processor-Memory Bus
PCI is a peripheral component interconnect slot, our CPU is connected to a "Host-PCI Bridge" to interface with devices which connect using PCI

The Host-PCI Bridge is a very complex device

== Bus Synchronization
For buses to talk devices we need a form of synchronization
Two strategies
- Synchronous (using a bus clock to ensure when certain operations are complete)
- Asynchronous (uses request/acknowledge control lines for handshaking)

== I/O Management
I/O is supervised by the OS since multiple programs share I/O resources and thus requires protection and scheduling

I/O causes asynchronous interrupts which function similarly as exceptions

I/O programming is fragile, the OS provides abstractions to programs/programmers which makes it more simple (this is also the origin of drivers for hardware, which provide further abstractions)

= Floating-Point Representation
To the left of the radix point of a number are increasing powers of the base (similarly to the right are decreasing powers of the base)

$ 8.25_10 = 2^3 + 2^(-2) = 1000.01_2 $
$ 1000.01  = 1.00001 times 10^(-3) $


We can represent floating point numbers by representing their "normalized" form, that is a mantissa (left of the radix we assume to be implicitly 1) with a base to the power of some exponent (our base will be 2)

Our representation will be of the form
$
plus.minus 1."xxxxxxx"_2 times 2^"yyyy"
$
The standard for floating point representation is the "IEEE" Standard for Binary Floating-Point Arithmetic
- The standard defines two representations (single 32-bit `float` and double 32-bit precision `double`)

== IEEE Std 754-1985 32-bit representation
The bit layout for a 32-bit floating point number is
- 1 bit for the sign
- 8 bits for the "biased exponent" 
  - NOTE: this is not an integer representation of our exponent
- 23 bits for the mantissa 
  -NOTE: left most bit is most significant but it is $2^(-1)$, the least significant bit is $2^-23$

$
N = cases(
  (-1)^S times 1."mantissa" times 2^("biased exponent"-127) & 1 <= "biased exponent" <= 254,
  (-1)^2 times 0."mantissa" times 2^(-126) & "biased exponent" = 0
)
$
The second cases gives slightly more precision for floats $< 1$
Note the missing case when the $"biased exponent"= 255$


#example[
  $-6 5/8$ as a floating point

  $-6 5/8 = - (4 + 2 + 4/8 + 1/8) = - (4 + 2 + 2^(-1) + 2^(-3) = -110.101_2 = -(1.10101_2 times 2^2)$

  $"biased exponent" = "exponent" + 127 = 2+127=129$

  $1$ $01000001$ $10101000000000000000000$
  
]

=== Why do we use the bias format?
It makes the exponent field behave like an unsigned monotonically ordered quantity (You know from the representation of the exponent whether the number is larger)

We can reuse integer comparison hardware to compare bit-wise to compare floating point numbers

=== What is the largest representable number? Smallest?
The largest is
$0$ $1111...1110$ $1111....1111$
$2^(128) - 2^(113) + 1 approx 2^128$

The smallest non-negative is
$2^(-149)$

=== What does $k = 255$ represent?
When the biased exponent = 255 and the fraction is 0 then the number represents $plus.minus oo$

When the bias exponent is 255 and the fraction is non-zero then the number represents "NaN" (Not a Number)

= Floating-Point Arithmetic
== Floating Point Addition
To add two floating point numbers
+ Align the exponent of the smaller number to the exponent of the greater number (this will often lead to a loss in precision)
+ Add the significands
+ Renormalise the result
+ Round-off the result to a representable value (ex. round to 4 decimal places)

Floating point addition is *NOT* associative

== Floating Point Multiplication
To multiply two floating point numbers
+ Add the exponents
+ Multiply the significands
+ Normalize the result
+ Round-off the result to a representable value
Note that the sign of the operands determines the sign of the result unlike in addition where the sign of the _significands_ determined the result.

In order for arithmetic to be accurate we need a rounding scheme as well as to design hardware around rounding
The *sticky* bit is set whenever there are non-zero bits to the right of the *round* bit

_Are intermediate floating point additions in floating point multiplication rounded?_

== Accurate Arithmetic in Addition
IEEE 754 specifies multiple rounding modes (round up, round down, truncate or round to nearest even)

The *round* bit and *guard* bit make up the decision on whenever to round (these bits originate from the most significant bits that cannot fit in the mantissa are added together), 
- If the *round* bit is $< 5$ then we do not round, otherwise we check the *guard* bit. 
- If the *guard* bit is $>0$ we round up, otherwise we need to check the *sticky* bit. 
- If the *sticky* bit $!= 0$ then we round up, otherwise we round to the nearest even number
  - Note: "Adding" one or more sticky bits does not create a carry, we take the $or$ since the sticky bits represent a non-zero bit anywhere


= Floating Point in RISC-V

Another module in our processor is the FPU (which contains 32 floating point registers and a floating point arithmetic unit)

RISC-V uses a separate set of registers to store floating point operands $f_0, ..., f_31$, the register $f_"csr"$ is a floating point control and status register that sets the rounding mode
- The F extensions operates on 32-bits, the D extensions operates on 64-bits and the Q extension operates on 128-bits

The `flw rd, imm(rs1)` instruction loads a single-precision floating point value from memory

`fsw rs2, imm(rs1)` instructions store a single-precision floating point value to the given memory address

For arithmetic we have `fadd.X`, `fsub.X`, `fmul.X`, `fdiv.X` where `X` can be `s` for single precision or `d` for double precision

For comparison we have `fY.X` where `Y` can be `eq`, `lt`, `le` and `X` can be `s` for single precision or `d` for double precision, these return 0 (for false) or 1 (for true) depending into an integer register 
- These can be used for floating point branches by comparing whether the integer register returned true

For conversion we have `fcvt.TO.FROM` where `TO` and `FROM` can be `s`, `d` or `w` to convert signed integers to floating point values in floating point registers and vice versa


= Datapaths
== Basic Logic Design
Recall that information is stored in binary (with 1's represented by a high voltage and 0's represented by a low voltage), each individual bit can be represented with a wire. Multi-bit data can be represented as parallel wires (a bus)

At a high level, components take some input signals and produce some output signals. A combiner is a concept of a physical circuit that produces an output from some input without delay.
  - Combiners can be thought of as "pure" functions (i.e no external state)
  - As opposed to combinatorial circuits being "pure", a sequential circuit has inputs, outputs and mutable state, state is required to be in a valid state

Examples of combinatorial elements are `AND` gates, `MUX` (Multiplexers), Adder circuits, Arithmetic/Logic Unit
  - A multiplexer is a "ternary" gate, A two-bit mux is `Y ? l1 : l0`, it can also be thought of as a number of input choices and an index 
  - Note: the ALU itself is not a sequential circuit, it reads from sequential circuits but does not rely on external state to perform arithmetic/comparison (it can be represented as a function $F(A,B)$)

Sequential take some data state `D` and the clock signal (`clk`) to produce some quiescence state `Q` 

At the beginning of a clock period it is safe to read data from `D`, we must complete our operations on the data and produce `Q` by the end of the clock period in order for the next sequential circuit to be able to use our state.
  - These are called *edge-triggered* updates
  - The clock period needs to be as long as the *longest*  used combinatorial clock circuit (circuit level not instruction level)

== Register with Write Control
This circuit takes three inputs, some data `D` (the data to write), the `Write` signal and `Clk` signal

The circuit operates by only writing `D` when the `Write` signal is high and will begin at the start of the next edge-triggered update

No matter what, electricity is flowing through the circuit, the `Write` signal controls whether we write the data however

== Datapath 

#definition(name: "Datapath")[ A datapath processes data and addresses in the CPU ]
- Registers, ALUs, muxes, memories, etc.

=== Instruction Memory
For reading instructions we need a 
- program counter (given a write and data it will return the address of the next instruction)
- memory circuit (given an address it will fetch an instruction)
- adder (we will hard-code `4` as one of the operands, the output will go into the program counter)

=== Register File 
A register sequential element takes
- 5-bits each to specify the two registers to read,
- two 32-bit outputs that is the data the registers hold, 
- a 5-bit write register to specify the register to write to, 
- a write data input containing the data to write 
- a write signal `RegWrite` to determine whether or not to write

=== ALU
An ALU combinatorial element takes
- Two inputs 
- ALU operation signal
- One output

=== Two Read Port File with n Registers
See slides for complete diagram using the above datapaths

= Single Cycle Datapath
A single cycle datapath allows us to execute each instruction in a single cycle (a process that will be quite limiting)

To do this we require a decoder, that will read the binary representation of our structures and perform tasks (such as extracting `rs1`, `rs2` and `rd`)

- Instructions can use many units such as an ALU, Data Memory Unit and Immediate Generation Unit or combinations of those

== Arithmetic Instructions

=== The steps to evaluating an R-type instruction
+ Fetch instruction from "instruction memory" and increment PC
+ Read two registers
+ Operate on the data read from the register
+ Write back the result to the destination register


== Memory Instructions
  - some instructions will need to read the value from a register, similarly other will need to write to memory vs. write to register, a mux is used to make the decision
=== The steps to evaluating a load instruction
+ Fetch instruction and increment PC
+ Read the given source register
+ IGU generates the immediate and the ALU adds the source and immediate
+ Use the result of the ALU as the address for the data memory
+ Write the data from memory back to the register file

_A store instruction will only need the first four steps since there is no need to write back to the register file_

== Branch Instructions
Note that the SB type instruction has no context about labels, it will be of the form $"PC" = "PC" + "{imm, 0b0}" $

== The steps to evaluating a branch instruction
+ Fetch instruction
+ Read the two source registers
+ The ALU evaluates the comparison and we read whether the result is zero (which by design will satisfy our comparisons)
+ Increment PC

== Control
The control unit generates all the required control signals (branch, MemRead, MemtoReg, JAL, ALUOp, etc.) from the instruction's opcode and funct3 bits

== jal 
Adding support for jal requires adding a three-way mux, and some additional control signals. See slides for full detail.

== The Problem
With single cycle datapaths, in order to achieve quiescent state, the time it takes to execute an instruction is the same as the longest instruction execution time, where every component with a shorter execution time sits idle.

The solution to this is *pipelining*

= Pipelining
Should a problem be perfectly pipelined the speed-up will be $approx$ number of stages to complete (See slides for visual example)

Our RISC-V pipeline uses five stages (namely, fetch ("IF"), decode ("ID"), execute ("EX"), memory access ("MEM"), and write back ("WB"))

== Pipelined Datapath
The performance difference between single cycle and pipelined datapaths follows very naturally from the laundry analogy, notice that all steps start from the next quiescent state.

The speedup is due to increased *throughput* (i.e the time for a single instruction is not decreased but the instructions per seconds is increased)

== Hazards
In the context of our processor a "hazard" is a situation that prevents starting the next instruction in the next cycle

#definition(name: "Structural Hazard")[ A resource that the instruction needs is busy. Ideally solved with hardware. ]
Our data memory and our instruction memory are the same, thus cannot be used at the same time as load/store instructions

The solution to this problem is that all modern processors have a separate instruction cache (L1) and data cache (D1)
  - Cache is not memory, by design it is much smaller

#definition(name: "Data Hazard")[
  Instruction depends on data produced by a previous instruction. Solved by software (i.e the compiler)
]

An example of a data hazard
```
li t0, 50,
add t1, t0, t2
```
The second instruction relies on the fact that the first instruction has already been completed, it can not completely decode until the first instruction is complete (This is called a *read-after-write* hazard)

To handle data hazards we use "no-op"s (nop), which can be achieved by a zero control signal to delay instructions until they're complete
  - This creates an N-cycle bubble

Bubbles can be reduced by substituting instructions that do not rely on the two dependent instructions

Additionally if our read/write-back only takes half a cycle, a read and write can be executed in the same cycle

Additionally there are also hardware solutions, namely "forwarding", we can use additional hardware after the execute phase to "forward" the calculated data to the other instruction without needing to read/write to the register file
  - Eliminates all bubbles


A *load-use* hazard is similar to a *read-after-write* hazard but an instruction that requires data from a memory read, even with forwarding a 1-cycle bubble is still created.

Stalls reduce performance but are often needed to produce correct results. Compilers can rearrange instructions to avoid hazards/stalls but this requires knowledge of the pipeline structure (and of ISA specifics, making compilers very complex)

= Control Hazards and Branch Prediction
#definition(name: "Control Hazard")[
  Control action depends on previous branch instruction
]
For example branch instructions must be evaluated in order to be able to fetch the next instruction.

If we can forward back whether the branch is taken, we only create a two-cycle stall (this technique is called stall on branch)

== Branch Prediction
An alternative to stalling on branch is to use branch prediction. Optimistically guess which branch will be taken and if the prediction is correct no cost is paid, but an incorrect prediction requires squashing (control signal zero) the instructions in the pipeline (paying a larger cost)

The two types of branch prediction are static and dynamic.

Branches can be categorized into two types
  - Backward branches can be seen as loops
  - Forward branches can be seen as control flow (ifs, switches, etc.)
An effective static branch prediction strategy is to always predict backward branches to always be taken while predicting forward branches to be not taken

In the RISC-V pipeline we can naively predict that the branch is always not taken. This is an example of static branch prediction.

Another branch prediction policy is to measure branch behaviour and track the recent history of each branch

CPUs have specific branch prediction hardware, most hardware implements a strategy of branch prediction using a branch history table (indexed by the bits of the program counter, and storing the outcome counter)
  - This hardware sits outside of the main pipeline, meaning it has a negligible impact on performance
  - A naive approach to this is to increment when taken, and decrement when not taken (a positive outcome predicts the branch to be taken)
    - An improved approach is to multiply old values by a scalar to weight more recent history

Additionally, we can implement a branch buffer table to store pre-computed branch targets

*Note:* A deeper pipeline is not strictly better (in reality there are diminishing returns)
  - Diminishing returns come from larger costs for incorrect branch predictions

= Pipelined Datapath
Notice that most data flows "left-to-right", in fact most hazards are caused by "right-to-left" flows (writing back to register or writing back to program counter)

== Interstage Registers
There exists interstage registers named "STAGE1/STAGE2" (ex. "IF/ID") 

In a pipelined processor, the register file is different than the original instruction since instructions are pipelined. Interstage registers help solve this, like normal registers, these help keep track of original destination registers.

Control signals are also sent through interstage registers until they are no longer used

*Note:* Consider the following instructions
```
lw x5, 0(x7)   # 0
add x5, x4, x3 # 1
add x2, x5, x5 # 2
```
Clearly we want the value of `x5` from `1`, in a pipelined datapath we need to make sure to use we take registers from the execute phase rather than the memory or write back phase

=== When is a load/use stall is needed
If we intend to read from from memory of an instruction in the decode phase, we need to stall.

To stall we need to squash instructions by zero-ing all control lines, at the same time we need to keep fetching the same instruction without incrementing

The hazard detection unit handles stalling and forwarding by checking for whether the answer can be forwarded to the next instruction 

= Exceptions in a Pipeline
Exceptions are a form of control hazard. `lw x1 0(zero)` produces a segmentation fault, what is the appropriate response by the processor?
+ Prevent `x1` from being clobbered
+ Complete all instructions that occur before this still remaining in the pipeline
+ Flush all remaining instruction that occur after this
+ Set `ucause` and `uepc`
+ Jump to the exception handler in the `utvec` register

Multiple exceptions can be in the pipeline at once, the simplest approach deals with exception from the earliest instructions and flushes all subsequent instructions and eventually refetches the second offending instruction

= Instruction Level Parallelism
Similar to our pipeline, instruction-level parallelism is "executing" multiple instructions in parallel 

Some common ways to increase ILP 
- deepen the pipeline
- Multiple Issue (replicate pipeline stages to start multiple instructions per clock cycle)
  - This requires instructions to have some sort of idea of which instructions can be reordered or executed before others

== Multiple Issue Policies
- Some compilers can group instructions to be issued together (this requires very specific knowledge of the pipeline) and package them into "issue slots", it is the compiler's job to detect and avoid hazards
  - This is known as "static multiple issue"
- Some processors can examine the instruction stream and chooses instructions to safely issue each cycle
  - This is known as "dynamic multiple issue"

== Dynamic Pipeline Scheduling
The CPU can execute instructions out of order to avoid stalls, in the case where the compiler does not optimize them.
But it needs to commit results to registers in order

Reservation statements hold operations for operands or for functional units 

Functional units forward results to any waiting reservation stations

```
lw x5, 0(x10)  # 1
add x6, x5, x5
add x9, x8, x5
add x5, x3, x7 # 4
```
1 and 4 can be executed in parallel but in the likely case where 4 finishes first it must wait to commit since the value of x5 from 1 might still be in use

Furthermore there is no data dependency between x5 in 1 and 4, 4 only overwrites 1. In some cases the processor can treat them as separate registers as long as the logical register file remains consistent
  - This is called register renaming

== Limits to Multiple Instruction Issues
- Programs have real dependencies that limit ILP (instruction level parallelism)
- Some of these dependencies are hard to eliminate
- Some implementations of ISA may cause hazards
- ILP improves throughput not latency
- Complexity leads to the power wall

= Speculation
"Guessing" what to do with an instruction. This is *not* guessing which instruction to perform (branch prediction)

- Start performing an instruction
- Squash and rollback if the guess is incorrect

```
sw t0, 0(t1)

lw s2, 0(s3)
```
Issues come from utilizing static/dynamic multiple issue with the above registers if they both store the same address

The compiler can reorder these instructions but needs to _speculate_ that these instructions hold different values
- Compiler will insert its own fix-up code in the case that its speculation is false

== Hardware Speculation
Hardware can look ahead for instructions to execute and buffer results until it determines that they are needed and flushes the buffer on incorrect speculation

== Speculation and Exceptions
If an exception occurs on a speculatively executed instruction (i.e null-pointer dereference before check)

On static speculation the ISA can add support for deferring exceptions

In dynamic speculation the hardware can buffer exceptions

= Memory Hierarchy
SRAM is faster but more costly per byte (and takes up more space) than DRAM

DRAM (Dynamic Ram / Main Memory) is typically what memory sticks are made out of, it is slower but much cheaper

Storage Drivers are also a type of memory technology is much much slower than DRAM. It is typically ideal to avoid going to the storage device as much as possible

== Principle of Locality
Programs access only a small proportion of their address space at any given time. There are often a very finite number of executing threads and often they are using data that is very close together
There are two types of locality
- Temporal locality (Data accessed recently are likely to be accessed again soon)
- Spatial locality (Data near recently accessed data is likely to be accessed)

How can we take advantage of locality?

We can use our memory hierarchy to prioritize loading data (code and data) onto the fastest types of memory (SRAM)

Issues arise when determining what data to evict from higher tier memory for new data

The principle of temporal and spatial locality says it is beneficial to copy recently accessed items and their nearby items

A "block" is our unit of copying (can be multiple words), copying a block satisfies our idea of spatial locality.

If data is present in a level it is a "hit" (for a cache it is a "cache hit") then we don't need to do anything
  - The hit ratio is $"hits"/"accesses"$
If data is not present in a level it is a "miss"
  - The time taken is called the "miss penalty"
  - The miss ratio is $"misses"/"accesses"$ or $1-"hit ratio"$

== Cache Memory
#definition(name: "Cache")[A level of memory that is closer to the CPU, faster and closer than DRAM but generally smaller]

A _cache_ block contains multiple words (to support spatial locality)

A cache has 4K (4096) four-word blocks, we want to give each block a unique identifier, how many bits do we need for each identifier? *We need $2^12 = 4096$ bits* these are called the *index* of the entry.

We also need an index into the block itself called the *offset* 
- To address each byte (16 bytes per block) we need 4 bits

== Direct Mapped Cache
A cache also requires a number of tag bits and a valid bit, for example the tag bits can have 16 tag bits that behave as an identifier, the valid bit specifies whether the cache line holds an expected value (or if its garbage electricity)

The memory address itself encodes how to find the index of the cache-line and the offset into the cache-line
- The lowest order 4 bits map to the *offset*
- The next lowest order 12 bits map to the *index*
- The remaining 16 bits store tag information
  - The tag bits of the address are compared with the tag bits of the cache and if they match it is potentially a hit

Every memory address maps to a single cache (direct-mapped cache) (multiple addresses might map to the same cache, injective)
  - A con of this is that there are often conflicts into the cache for competing memory addresses

== Two-Way Set Associative Cache
Let's try grouping blocks into groups of 2, if we have 4096 blocks, we have 2048 sets

Each index will now map to a set, each index will need to use $2^11$ bits, in return we need an additional tag bit (to specify which block in the set we need)

This resolves conflicts by being able to store two "addresses" previously at the same index, in different blocks 

The name encodes *two* groups (having two groups reduces the number of conflicts)
- The more associative the cache, the more hardware and power draw there will be
- The more associative the cache, the longer the "hit time" will be

== Evicting Data
We will use temporal locality to determine which block should be evicted from a set. For a two-way set associative cache, only a single bit is required (the Least-Recently-Used  (LRU) bit)
- To update the LRU bit, we set the bit to the negation of the block that was accessed

= Block Size and Associativity
How big should each block be? How associative should each cache be?

The Intel Core duo has a 32KiB, 8-way set associative cache with 256-bit blocks, assuming 64-bit addresses (8 byte word)

256-bit blocks correspond to 4 words/block (32 bytes/block) (takes 5 bits to choose a byte)
Each set has 8 blocks (by 8-way set associative) (takes 4 bits to choose a block)

32Kib = $2^5 * 2^10 = 2^15$

$2^8$ bytes per set means there are $2^7$ sets

True LRU is very expensive
- For true reality, on a cache hit, each bit that is "more recent" than the new most recently used block needs to be updated. This requires additional comparison and arithmetic hardware
An alternative: We can use "Not Most Recently Utilized" bit
For a two-way set we can group blocks (different from sets) and use a single bit to choose the group that is not the most recently used
Another alternative: We can use a tree to track the MRU path and an entry to replace. However it requires $n-1$ bits per set to implement

== Replacement Policy
In a direct-mapped cache, there is no choice, it will always be put where it is mapped

In a set associative cache, prefer non-valid entries if possible and otherwise choose among entries in the set.
  - Use LRU (Simple for 2-way, manageable for 4-way but too hard otherwise)
  - Use NMRU
  - Random (This gives approximately the same performance)

== Larger Block Sizes
For larger block sizes, the block number is actually "block address" mod num. blocks 

== Block Size Considerations
- Larger blocks optimize for spatial locality
- In a given amount of memory, larger blocks reduce the number of blocks which harms temporal locality (increased miss rate)
- Additionally, larger blocks bring in more data that is less likely to be used
- Larger miss penalty

We will often have a L1 cache for instructions (I-Cache) and for data (D-Cache)
- The I-Cache will _often_ want a larger block size to improve spatial locality

= Write Strategy
== Write Strategy (on a hit)
A write to memory that is stored in the cache

A proposed strategy is to only write to the cache (and not to main memory) and mark the cache as "dirty" (using a dirty bit)
- When the data is evicted and the cache line is dirty, only then write to main memory
- This is called a "write-back" policy
- Write-back struggles at multi-core performance on individual L1 caches, on shared caches more advanced techniques are needed

Another strategy is to write to both the cache and the main memory
- This is called a "write-through" policy
- Write-through excels at being simple

== Write Strategy (on a miss)
A write to memory that is not stored in the cache

A proposed strategy is to evict and write to the cache and write back when evicted again
  - This is called "write-allocate" with "write-back"

Another proposed strategy is to write to memory
  - This is called "writ around" with "write through"

== Write Buffer
A write buffer is an additional piece of hardware that communicates between cache and memory. Writes will always go through the write buffer and reads can come from memory or the buffer.

A write buffer is advantage in that memory writes are often in bursts and the write buffer can defer write bursts (and perform them in parallel)
- This solves the problem that sequential writes cause momentary stalls

= Cache Performance
Cache performance calculations in a vacuum do not mean match. This is simply a simplistic metric for cache performance.

CPU Time
- Program execution cycles (includes cache hit time)
- Memory stall cycles
$
"CPU Time" = ("CPU cycles" + "Mem. Stall cycles") times "Cycle Time"
$
$
"Mem. stall cycles" = "# of memory accesses" / "program" times "miss rate" times "miss penalty"
$
There are two sources of memory access (instruction fetching and data load/store). These two accesses can be unified (L2, L3, etc.) or split cache (Icache and Dcache (L1))

We see from the example in the slides that despite an increase in processor speed, a greater percentage of stalls occurs and the processor speed does not necessarily increase 1:1 

= AMAT
Hit time is also important for performance. AMAT is a calculation of *on average* how much time is spent on a memory access (hit, miss, hit time, miss penalty, etc.)
$
"AMAT" = "Total time to access memory (ns)" / "Number of memory accesses" = "Total cycles to access memory" / "Number of memory accesses"
$

Global miss/hit rate is the total number of instructions, how many have I missed
$
"misses/hits" / "total accesses"
$

Local miss/hit rate is the total number of instructions _that I process_ how many have I missed
$
"misses/hits" / "accesses that reach cache"
$

When decreasing base CPI a greater proportion of time is spent on memory stalls (Amdahl's Law), increasing clock rate means memory stalls account for more CPU cycles

= Multilevel Caches
The focus of primary cache is to minimize hit time (fastest cache)

The focus of lower level caches (like an L2 cache) is to minimize miss rates to avoid main memory access (hit time has less overall impact since it is being hit less frequently)

Out of order CPU execution can execute instructions during a cache miss, this depends on being able to execute instructions out of order.

= Virtual Memory
Method by which the operating system exposes memory to multiple programs (allowing programs/processes to share memory while protecting data and prevent clobbering other programs)
- Virtual memory also provides an illusion of larger memory (such that they can be used as I/O) (Note: with a 48-bit addressable space we can represent 256 TB of addresses)

There are two types of addresses
- Virtual
  - A pseudonym with its own addressable memory space (the size of this space may differ and be much larger than the space of physical memory)
- Physical
  - The actual byte offset into memory

Virtual memory is a function over the process ID (PID) and a virtual memory address (VMA) to a physical memory address
- The operating system only needs to know/keep track of the mapping between the domain and codomain of this function
- Each program can have an isolated environment

In order to have enough memory to sustain this model, similar to caches, we can turn main memory into a cache with our storage device
- We can similarly evict and pull physical frames (cache blocks but for main memory) from the disk to have enough memory

In some cases the virtual memory can have a software or hardware managed TLB (Translation-Lookaside Buffer)

Paged memory implementation, every request-able piece of memory is the size of a page (the indivisible chunk of memory in virtual memory is a page)
- Spatially a single "contiguous" block of memory may be split into multiple pages
- Fragmentation solves the problem of having enough space but not enough contiguous space (by not giving contiguous space!)
- Address table also implements protection mechanism (read-only, etc.)

If a page requested by the processor is not in memory (misses are called "page faults") than the page will be evicted and the requested page will brought from the storage device
- This is analogous to faulting in instructions initially

Address translation is split similarly to cache indices and offsets (page offset and the virtual page number (index))
- The page offset does not require any translation but the virtual page number does
- Theres a problem! This translation needs to access memory!

While accesses to disk are costly, the operating system can still give cores work to do from a list of waiting processes

The TLB is a cache which stores page table entries
- In a hardware managed TLB (the hardware itself must populate the page table, the OS must store the page table as the TLB expects)
- In a software managed TLB there is far more freedom
- The TLB sits before the cache

Pages are tagged with a dirty bit to use a write-through policy

Pages are not evicted when memory is full, if memory falls below a certain number of available pages, an eviction order is executed to remove a page

See Radix Based Tree for how Page Tables are implemented
