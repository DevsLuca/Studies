# P03L09a · Data Representation

**Part 3:** Data representation and text mining · **Lesson:** 09a of 23
**Readings:** Professor's notes (Anagnostopoulos, *Some Basic Computer-Science Concepts for Data Scientists*), Sections 1–4
**Sections:** 1. Representing information · 2. Computer architecture · 3. Python types and memory
**Previous:** P02L08, Dynamic programming · **Next:** P03L09b, Text preprocessing

---

## Learning objectives

After this lesson you should be able to:

1. Convert numbers between **decimal, binary, and hexadecimal**.
2. Explain how many values $`n`$ bits can represent, and estimate the **memory** a dataset needs.
3. Store integers as **unsigned** or **signed (two's complement)** numbers, and explain **overflow**.
4. Explain how **floating-point** numbers work, why many decimals can't be stored exactly, and how to compare floats safely.
5. Explain how characters are stored with **ASCII** and **Unicode**, the difference between a **code point** and an **encoding**, and what goes wrong when text is decoded with the wrong encoding.
6. Describe the role of the **CPU**, its **registers**, **clock frequency**, **cores**, and **cache**, and explain why parallelism doesn't change an algorithm's complexity.
7. Compare **RAM** and **external memory**, describe the **memory hierarchy**, and explain why disk accesses dominate running time for large data.
8. Explain **memory addresses**, **word alignment**, and how the address formula $`B + 8i`$ makes array indexing $`O(1)`$.
9. Explain how Python stores **objects** and **variables**, and what happens on assignment and reassignment.
10. Describe how Python **lists** are laid out in memory, explain **amortized $`O(1)`$** appends, and give the cost of every common list operation.
11. Explain how **sets** and **dictionaries** achieve $`O(1)`$ average lookups, why keys must be immutable, and which structure suits which task.

---

# Section 1: Representing information

## 1.1 Number systems

### Why binary

Computer memory is built from billions of electronic switches, each in one of **two states**, written **0** and **1**. One such value is a **bit** (binary digit). With two symbols, numbers are naturally written in **base 2**.

### Positional notation

In any base $`b`$, each digit's value depends on its position. A number with digits $`d_k \dots d_1 d_0`$ has value
```math
d_k b^k + \dots + d_1 b^1 + d_0 b^0, \qquad 0 \le d_i \le b - 1.
```

**Decimal example:** $`3051 = 3\cdot10^3 + 0\cdot10^2 + 5\cdot10^1 + 1\cdot10^0`$.

### Binary

Place values are **powers of 2**:

| $`2^0`$ | $`2^1`$ | $`2^2`$ | $`2^3`$ | $`2^4`$ | $`2^5`$ | $`2^6`$ | $`2^7`$ | $`2^8`$ | $`2^{10}`$ |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 2 | 4 | 8 | 16 | 32 | 64 | 128 | 256 | 1024 |

**Binary → decimal:** add the place values of the 1 bits.
```math
(01101101)_2 = 64 + 32 + 8 + 4 + 1 = 109
```

**Decimal → binary:** divide by 2 repeatedly; the remainders, read from **last to first**, are the bits.

| Division | Quotient | Remainder |
|---|---|---|
| 109 ÷ 2 | 54 | 1 (rightmost bit) |
| 54 ÷ 2 | 27 | 0 |
| 27 ÷ 2 | 13 | 1 |
| 13 ÷ 2 | 6 | 1 |
| 6 ÷ 2 | 3 | 0 |
| 3 ÷ 2 | 1 | 1 |
| 1 ÷ 2 | 0 | 1 (leftmost bit) |

So $`109 = (1101101)_2`$. Each remainder tells whether the current number is odd, which is its last bit; each division shifts the remaining bits one place to the right.

**Leading zeros don't change the value:** `00101111` and `101111` are the same number, just as 045 = 45.

### Hexadecimal

Binary is long and hard to read; decimal doesn't line up with bits. **Hexadecimal** (base 16) is compact and lines up perfectly. Its 16 digits are 0–9 and A–F:

| Hex | A | B | C | D | E | F |
|---|---|---|---|---|---|---|
| Value | 10 | 11 | 12 | 13 | 14 | 15 |

**Hex → decimal:** use powers of 16.
```math
(\text{F07D})_{16} = 15\cdot16^3 + 0\cdot16^2 + 7\cdot16^1 + 13\cdot16^0 = 61{,}440 + 0 + 112 + 13 = 61{,}565
```

**Hex ↔ binary:** since $`16 = 2^4`$, **each hex digit is exactly 4 bits**.

| Hex | Binary | Hex | Binary |
|---|---|---|---|
| 0 | 0000 | 8 | 1000 |
| 1 | 0001 | 9 | 1001 |
| 2 | 0010 | A | 1010 |
| 3 | 0011 | B | 1011 |
| 4 | 0100 | C | 1100 |
| 5 | 0101 | D | 1101 |
| 6 | 0110 | E | 1110 |
| 7 | 0111 | F | 1111 |

Split the binary number into groups of 4 bits **from the right**, and translate each group:
```math
(0110\ 1110\ 1011\ 0001)_2 = (6\ \text{E}\ \text{B}\ 1)_{16} = \text{6EB1h}
```

The suffix **h** marks a hexadecimal number. One byte is always exactly **two hex digits** (00 to FF), which is why hex is used for memory addresses and Web colors (`#FF0000` = red 255, green 0, blue 0).

### In Python

| Code | Result | Meaning |
|---|---|---|
| `0b1101101` | 109 | Binary literal (prefix `0b` or `0B`) |
| `0xF07D` | 61565 | Hexadecimal literal (prefix `0x` or `0X`) |
| `0xABCD` | 43981 | The notes' example |
| `bin(109)` | `'0b1101101'` | Decimal → binary string |
| `hex(61565)` | `'0xf07d'` | Decimal → hex string |
| `int("6EB1", 16)` | 28337 | String in base 16 → number |

---

## 1.2 Bits, bytes, and words

### Bits and the number of values

Each additional bit **doubles** the number of patterns, so:

> **$`n`$ bits can represent $`2^n`$ different values.**

In the other direction, distinguishing $`N`$ different things needs at least $`\lceil \log_2 N \rceil`$ bits. Example: 5,000 employee IDs need $`\lceil \log_2 5000 \rceil = \lceil 12.29 \rceil = 13`$ bits, since $`2^{12} = 4096`$ is too few and $`2^{13} = 8192`$ is enough.

### Bytes and words

| Unit | Size | Values |
|---|---|---|
| **Bit** | 1 bit | 2 |
| **Nibble** | 4 bits | 16 (one hex digit) |
| **Byte** | 8 bits | 256 (two hex digits) |
| **Word** | depends on the processor: 16, 32, or **64** bits today | $`2^{64}`$ on a 64-bit machine |

- A **byte** originally stored one character (ASCII). Unicode now uses one or more bytes per character.
- A **word** is the size of the numbers the processor handles in one operation. A "64-bit" computer has 64-bit (8-byte) words.

### Size units

| Prefix | Decimal (SI) | Binary (IEC) |
|---|---|---|
| kilo / kibi | 1 KB = 1,000 bytes | 1 KiB = $`2^{10}`$ = 1,024 bytes |
| mega / mebi | 1 MB = $`10^6`$ bytes | 1 MiB = $`2^{20}`$ bytes |
| giga / gibi | 1 GB = $`10^9`$ bytes | 1 GiB = $`2^{30}`$ bytes |

For estimates, $`2^{10} \approx 10^3`$ is close enough.

### Estimating memory

```math
\text{memory} = \text{number of values} \times \text{bytes per value}
```

| Data | Calculation | Size |
|---|---|---|
| 1 million 64-bit numbers | $`10^6 \times 8`$ bytes | 8 MB |
| 2 million records × 25 features, each a 64-bit number | $`2 \times 10^6 \times 25 \times 8`$ bytes | 400 MB |
| Dense document-term matrix, $`10^6 \times 10^5`$, 1 byte per entry | $`10^{11}`$ bytes | 100 GB |

Estimates like these decide whether data **fits in RAM** or must be processed from disk, and why sparse data is stored sparsely (P01L02).

---

## 1.3 Integers

### Unsigned integers

Non-negative integers use plain binary ($`13 =`$ `1101`, $`143 =`$ `10001111`). With $`n`$ bits, the range is **0 to $`2^n - 1`$**:

| Size | Range |
|---|---|
| 1 byte (8 bits) | 0 to 255 |
| 2 bytes (16 bits) | 0 to 65,535 |
| 4 bytes (32 bits) | 0 to 4,294,967,295 |
| 8 bytes (64 bits) | 0 to 18,446,744,073,709,551,615 ($`2^{64} - 1`$) |

### Signed integers: why not "sign and magnitude"

The leftmost bit marks the sign: with 8 bits, `0000 0000`–`0111 1111` are zero and the positive numbers, and `1000 0000`–`1111 1111` are the negative numbers.

The obvious scheme, **sign and magnitude** (first bit = sign, other bits = absolute value), has two flaws: there are **two zeros** (+0 and −0), and **addition needs special cases** depending on the signs.

### Two's complement

> **The leftmost bit has a negative weight:** with $`n`$ bits, it is worth $`-2^{n-1}`$. All other bits keep their usual positive weights.

With 8 bits:

| Bit position | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
|---|---|---|---|---|---|---|---|---|
| Weight | **−128** | 64 | 32 | 16 | 8 | 4 | 2 | 1 |

- `1000 0000` = −128
- `1000 0001` = −128 + 1 = −127
- `1111 1111` = −128 + 127 = −1

**Range with $`n`$ bits: $`-2^{n-1}`$ to $`2^{n-1} - 1`$.** The exponent is $`n - 1`$ because one bit carries the (negative) sign weight.

| Bits | Signed range |
|---|---|
| 8 | −128 to 127 |
| 16 | −32,768 to 32,767 ($`-2^{15}`$ to $`2^{15} - 1`$) |
| 32 | −2,147,483,648 to 2,147,483,647 ($`-2^{31}`$ to $`2^{31} - 1`$) |

**Sanity check:** the range always contains exactly $`2^n`$ numbers. For 16 bits: 32,768 negative numbers + zero + 32,767 positive numbers = 65,536 = $`2^{16}`$. There's one more negative number than positive, because zero takes a non-negative pattern.

### Negating a number: invert, then add 1

| Step | $`-20`$ | $`-37`$ |
|---|---|---|
| 1. Positive number | `0001 0100` (16 + 4) | `0010 0101` (32 + 4 + 1) |
| 2. Invert every bit | `1110 1011` | `1101 1010` |
| 3. Add 1 | **`1110 1100`** | **`1101 1011`** |
| Check with weights | −128 + 64 + 32 + 8 + 4 = −20 ✓ | −128 + 64 + 16 + 8 + 2 + 1 = −37 ✓ |

**Always verify with the weights.** For example, `1111 0000` is −128 + 64 + 32 + 16 = **−16**, not −20.

### Reading a pattern both ways

The same bits mean different numbers depending on the type. `1111 0110`:
- **unsigned:** 128 + 64 + 32 + 16 + 4 + 2 = **246**
- **signed:** −128 + 64 + 32 + 16 + 4 + 2 = **−10**

In general, for 8 bits, signed = unsigned − 256 whenever the leftmost bit is 1.

### Why two's complement is used

**Addition works without special cases.** The processor adds the patterns as unsigned numbers and drops any carry out of the leftmost bit:

```
    0000 0111   (7)
  + 1111 1101   (−3)
  -----------
  1 0000 0100   → drop the 9th bit → 0000 0100 = 4 ✓
```

Subtraction is free: $`a - b = a + (-b)`$. And there's only **one zero**: negating `0000 0000` gives `1111 1111` + 1 = `1 0000 0000`, which wraps back to `0000 0000`.

### Overflow

With a fixed number of bits, results outside the range **wrap around**, silently:

| Type | Operation | Result |
|---|---|---|
| Unsigned 8-bit | 255 + 1 | `1 0000 0000` → **0** |
| Signed 8-bit | 127 + 1 | `1000 0000` → **−128** |
| Signed 8-bit | 100 + 50 | `0110 0100` + `0011 0010` = `1001 0110` → **−106** |

In the last case, the true result 150 exceeds the maximum, 127. The wrapped value is the true result minus $`2^8`$: 150 − 256 = −106. Two positive numbers produced a negative one.

### Integers in Python

- The built-in `int` has **no fixed size**: Python grows the storage as needed, so it **never overflows** (`2**100` works).
- **NumPy** uses fixed-size types (`int8`, `int16`, `int32`, `int64`), where overflow wraps silently: `np.array([127], dtype=np.int8) + 1` gives `array([-128], dtype=int8)`.

---

## 1.4 Floating-point numbers

### The problem

Real numbers can have **infinitely many digits** ($`\pi`$, $`1/3`$), but every number is stored in a fixed number of bits. Computers therefore store **approximations** of real numbers, up to some precision, using the **floating-point** representation.

### The idea: scientific notation in base 2

Like $`6.02 \times 10^{23}`$, a float separates **size** from **significant digits**:
```math
\pm\ 1.f \times 2^{e}
```

| Part | Role |
|---|---|
| **Sign** bit | Positive or negative |
| **Exponent** $`e`$ | The size of the number (where the binary point "floats" to) |
| **Fraction** $`f`$ (mantissa, significand) | The significant digits: the precision |

### Single and double precision (IEEE 754)

| | Single precision | Double precision |
|---|---|---|
| Total bits | 32 | 64 |
| Sign / exponent / fraction bits | 1 / 8 / 23 | 1 / 11 / 52 |
| Significant decimal digits | about 7 | about 15–16 |
| Largest value | about $`3.4 \times 10^{38}`$ | about $`1.8 \times 10^{308}`$ |
| Python / NumPy | `np.float32` | `float`, `np.float64` |

**More bits give both a larger range and more precision.** Machine learning often uses `float32` to halve memory: 10 million values take **80 MB** as `float64` and **40 MB** as `float32`.

### Precision is relative

A float always keeps about the same number of **significant digits**, so the **gaps between representable numbers grow with the size of the numbers**:

| Near | Gap between neighboring doubles |
|---|---|
| 1 | about $`2 \times 10^{-16}`$ |
| $`10^{16}`$ | about **2** |

Consequences:
- `1e16 + 1 == 1e16` is **`True`**: the true value lies between two representable doubles 2 apart, and rounds back to $`10^{16}`$.
- `1.0 + 1 == 1.0` is **`False`**: near 1 the gaps are tiny, and 2.0 is represented exactly.
- `2.0**53 + 1 == 2.0**53` is `True`: above $`2^{53}`$, doubles can't represent every integer.

### Which decimals are exact

> A fraction is stored **exactly** if, in lowest terms, its **denominator is a power of 2** (and it fits in the available bits).

| Number | Fraction | Exact? |
|---|---|---|
| 0.5 | $`1/2`$ | Yes |
| 0.25 | $`1/4`$ | Yes |
| 0.75 | $`3/4 = 2^{-1} + 2^{-2}`$ | Yes |
| 0.375 | $`3/8 = 2^{-2} + 2^{-3}`$ | Yes |
| 0.1 | $`1/10`$ | No: $`(0.000110011\ldots)_2`$ repeats forever |
| 0.3 | $`3/10`$ | No |

Just as $`1/3 = 0.333\ldots`$ repeats in decimal, any fraction with a factor other than 2 in its denominator repeats in binary and must be rounded. Hence:

```python
0.1 + 0.2          # 0.30000000000000004
0.1 + 0.2 == 0.3   # False
```

### Working safely with floats

1. **Never compare floats with `==`.** Compare within a tolerance:
   - single values: `math.isclose(avg, 2.7)`, optionally with `rel_tol` or `abs_tol`
   - arrays: `np.isclose(a, b)` element by element, or `np.allclose(a, b)` for the whole array
2. **Adding numbers of very different sizes loses the small ones** (as in `1e16 + 1`). The order of additions can change a sum slightly; `math.fsum` sums more accurately when it matters.
3. **Special values:**
   - `inf`: results too large to represent, e.g., `1e308 * 10`
   - `nan` ("not a number"): undefined results, e.g., `inf - inf`
   - `nan` is the only value not equal to itself: `float("nan") == float("nan")` is `False`
   - In data science, `nan` commonly marks **missing values** (e.g., in Pandas).

---

## 1.5 Characters

### Characters are numbers

Memory holds only bits, so characters are stored as **numbers**, according to an agreed table mapping numbers to symbols.

### ASCII

**ASCII** (American Standard Code for Information Interchange) stores each character in **one byte**. The standard table defines **128 characters** (codes 0–127):

| Codes | Characters |
|---|---|
| 0–31 | **Control characters** (not printable): 9 = tab, 10 = newline |
| 32 | Space |
| 48–57 | Digits `0`–`9` |
| 65–90 | Uppercase `A`–`Z` |
| 97–122 | Lowercase `a`–`z` |
| others | Punctuation and symbols |

The notes' example: **"L" = 76 = 4Ch**.

- **Upper and lowercase differ by exactly 32**, a single bit in binary, so changing case flips one bit.
- **The character "7" is not the number 7**: it's stored as code 55. Text read from a file must be converted to get numbers.
- **Extended ASCII** tables use codes 128–255 for accented letters (é, ñ, ü) and other symbols, as in the notes' full table. There were **several incompatible** extended tables (for Western European languages, Cyrillic, and others), so the same byte could mean different characters in different files.

ASCII was the most common standard for a long time, and you'll still meet it when working with text.

### Unicode

256 slots can't cover the world's writing systems, so modern systems use **Unicode**, which works in two steps.

**Step 1: each character gets a number, its code point**, written U+ and hex digits. There's room for over a million; about 150,000 are assigned. The first 128 code points are exactly ASCII.

| Character | Code point |
|---|---|
| L | U+004C (= 76, as in ASCII) |
| é | U+00E9 |
| € | U+20AC |
| 中 | U+4E2D |

**Step 2: an encoding scheme turns code points into bytes.**

| Encoding | Bytes per character | Notes |
|---|---|---|
| **UTF-8** | 1 to 4 | ASCII characters take 1 byte, encoded exactly as in ASCII; by far the most common on the Web |
| **UTF-16** | 2 or 4 | |

UTF-8 examples:

| Character | Bytes (hex) | Size |
|---|---|---|
| L | 4C | 1 byte |
| é | C3 A9 | 2 bytes |
| € | E2 82 AC | 3 bytes |
| 中 | E4 B8 AD | 3 bytes |

So in Unicode, **one character can take more than one byte**, and the number of characters in a text differs from the number of bytes.

### Characters in Python

Python 3 uses Unicode and supports many encodings, including UTF-8 and UTF-16. A `str` is a sequence of **characters** (code points); a `bytes` object is a sequence of **bytes**.

| Code | Result | Meaning |
|---|---|---|
| `ord("L")` | 76 | Character → code point |
| `chr(76)` | `'L'` | Code point → character |
| `"café".encode("utf-8")` | `b'caf\xc3\xa9'` | `str` → `bytes` |
| `b"caf\xc3\xa9".decode("utf-8")` | `'café'` | `bytes` → `str` |
| `len("café")` | 4 | Characters |
| `len("café".encode("utf-8"))` | 5 | Bytes (é takes 2) |

### Decoding with the wrong encoding

The wrong encoding often gives **no error**, just wrong characters:

| Code | Result |
|---|---|
| `b"caf\xc3\xa9".decode("latin-1")` | `'cafÃ©'`: é's two bytes read as two separate characters |
| `b"caf\xc3\xa9".decode("ascii")` | Error: bytes above 127 aren't valid ASCII |

Garbled text like "cafÃ©" is called **mojibake**. In text mining it's a real problem: "café" and "cafÃ©" would become different terms. That's why **determining the encoding** is the first step of text processing (P03L09b, Section 1).

---

# Section 2: Computer architecture

## 2.1 The CPU: registers, cores, and cache

### The main components

| Component | Role |
|---|---|
| **CPU** (processor) | Performs all the computation |
| **Internal memory** (RAM) | Holds the program and the data it's working on |
| **External memory** (disk, SSD) | Stores data permanently |

### What the CPU does

The **central processing unit** (CPU), or **processor**, performs **all the arithmetic and logical operations**. It doesn't work directly on data in memory. It repeats a basic cycle:

1. **Load** data from memory into its **registers**: a few tiny, extremely fast storage locations inside the CPU.
2. **Operate** on the registers, for example adding two of them.
3. **Store** the result back to memory.

The program's instructions also live in memory. The CPU repeatedly fetches an instruction, decodes it, and executes it: the **fetch–decode–execute** cycle.

### Register size

Processors are characterized by the **size of their registers**: 16, 32, or **64 bits**, with 64 bits the most common today on PCs and smartphones. Register size determines:
- **how large the numbers are** that the CPU handles in one step (the **word** size, Section 1.2), and
- **how much memory it can address**, since addresses are held in registers (Section 2.3).

### What "word" means here

A **word** is a computer term: the amount of data the processor handles in one operation, **64 bits = 8 bytes** on a 64-bit machine. The name is an analogy (the natural unit of data for the machine, as a word is for language), but it has **nothing to do with words of text**. A word can hold a 64-bit integer, a 64-bit float, a memory address, or 8 ASCII characters. In text mining (P03L09b), "word" has its ordinary meaning, and MRS mostly says **token** or **term** to be precise.

### Clock frequency

The **frequency** is how many clock cycles the processor runs per second. The notes' example, the Intel Core i7-9700K, runs at **3.60 GHz**: 3.6 billion cycles per second. A basic operation takes one or a few cycles, so a CPU does roughly **$`10^9`$ operations per second**, the figure used in P01L03's running-time table.

**Estimating running time:** $`\text{time} \approx \dfrac{\text{number of steps}}{\text{steps per second}}`$. At 3 GHz (about $`3 \times 10^9`$ steps per second), $`10^{12}`$ steps take $`10^{12} / (3 \times 10^9) \approx 333`$ s, about **5.6 minutes**.

### Cores

Modern processors have **multiple cores**: several processing units on one chip that run **in parallel**.

With $`p`$ cores, a computation runs at most about **$`p`$ times faster**. That's a **constant factor**, so **parallelism doesn't change complexity**: a $`\Theta(n^2)`$ algorithm on 16 cores is still $`\Theta(n^2)`$, with a constant up to 16 times smaller. Parallelism helps, but it doesn't replace a better algorithm.

### Cache

The **cache** is a small, fast memory **inside the CPU chip**. It keeps copies of data recently loaded from main memory, so the CPU doesn't have to fetch it from main memory for every operation.

It works because programs show **locality**:
- **Temporal locality:** data used now is likely to be used again soon (a loop counter).
- **Spatial locality:** data **next to** what's used now is likely to be used soon. When the CPU reads one value, the cache loads a whole **block** of neighboring bytes.

**Consequence: reading memory in order is much faster than jumping around.** Reading an array in order uses every value in each block before the next fetch, so most reads come from the cache. Random reads land in a different block almost every time, so nearly every read goes to slow main memory. This is part of why NumPy arrays (numbers stored side by side) are faster than Python lists (references to objects scattered in memory).

---

## 2.2 Internal and external memory

### Internal memory (RAM)

**Random-access memory** (RAM), or **main memory**, holds the data the processor works on:
- a program's **instructions** are loaded into memory when it starts,
- the **variables** it creates are stored in memory,
- the processor reads instructions and data from memory, and writes results back.

| Property | Meaning |
|---|---|
| **Volatile** (temporary) | Data is replaced when no longer needed, and **everything is lost when the power is off** |
| **Limited** | Typically a few gigabytes (8–32 GB on a laptop) |
| **Random access** | Any location can be read directly in roughly the same time, which is what makes array indexing $`O(1)`$ |

When RAM isn't enough, the operating system and programs fall back on external memory while running.

### External memory

**External memory**, typically **hard disks**, stores information **permanently**. It's **much larger** than RAM (terabytes), **permanent** (survives power-off), and **much slower**. It's also used to hold data during execution when RAM is full, but because it's slow, programs should use it **as little as possible** for this.

| Technology | How it works | Speed |
|---|---|---|
| **Hard disk (HDD)** | Spinning magnetic disks with a moving arm | Slowest |
| **Solid-state drive (SSD)** | No moving parts | Much faster than HDDs, still far slower than RAM |

### The memory hierarchy

Each level is larger and cheaper but slower than the one above (rough figures):

| Level | Typical size | Rough access time | Scaled: if a register access took 1 s | Volatile? |
|---|---|---|---|---|
| Registers | a few hundred bytes | under 1 ns | 1 second | Yes |
| Cache | KB to MB | 1–10 ns | a few seconds | Yes |
| RAM | GB | about 100 ns | about 3 minutes | Yes |
| SSD | hundreds of GB to TB | about 100 µs | about 2 days | **No** |
| Hard disk | TB | about 10 ms | about 8 months | **No** |

**Example: one million random reads**
- from RAM: $`10^6 \times 100\text{ ns} = 10^6 \times 10^{-7}\text{ s} =`$ **0.1 seconds**
- from a hard disk: $`10^6 \times 10\text{ ms} = 10^6 \times 10^{-2}\text{ s} = 10^4\text{ s} \approx`$ **2.8 hours**

The same algorithm, with the same number of reads, runs 100,000 times slower.

### What this means for algorithms

1. **The RAM model breaks down for big data.** P01L03 assumed every step costs the same, which holds while data is in memory. On disk, **one access can cost as much as 100,000 memory accesses**, and the number of disk accesses dominates.
2. **Sequential beats random**, as with the cache: on a hard disk, reading in order avoids moving the arm.
3. **This shapes large-scale data mining** (P01L01): minimizing random disk access, splitting data across machines (MapReduce), and processing streams in one pass.

**The first question about a large dataset: does it fit in RAM?** If not (say, 40 GB of data with 16 GB of RAM), the options are:
- **process it in chunks**: read a piece that fits, process it, discard it, ideally in one sequential pass (e.g., `pandas.read_csv(..., chunksize=...)`);
- **make the data smaller**: load only the needed columns, use smaller types (`float32` instead of `float64`), store sparse data sparsely, or sample;
- **use more machines**: split the data across a cluster.

Simply "using the disk" for random access is the slowest option.

---

## 2.3 A view of memory

### Memory as a sequence of bytes

Memory is a long row of **bytes**, each with an **address**, written in hexadecimal: 00h, 01h, 02h, … (Notes, Figure 2a).

### How much memory a CPU can address

Addresses are held in registers. A **64-bit CPU** stores numbers up to $`2^{64} - 1`$, so it can address $`2^{64}`$ locations, **0h to FFFFFFFFFFFFFFFFh** (16 hex digits). In theory that's $`2^{64}`$ bytes of RAM; in practice processors support less, for example $`2^{52}`$ bytes = **4 petabytes**.

A **32-bit CPU** can address only $`2^{32}`$ bytes = **4 GB**, which is why 32-bit computers couldn't use more than 4 GB of RAM.

### Words and alignment

Bytes are grouped into **8-byte words** on a 64-bit machine (Figure 2b). Values are **aligned**: an 8-byte value starts at an address that is a **multiple of 8** (Figure 2c).

| Address (hex) | 00h | 08h | 10h | 18h | 20h | 28h | 30h | 38h | 40h |
|---|---|---|---|---|---|---|---|---|---|
| Decimal | 0 | 8 | 16 | 24 | 32 | 40 | 48 | 56 | 64 |

Careful with hex: after 08h comes **10h** (= 16), and after 38h comes **40h** (= 64).

**Why align?** The CPU moves data **one word at a time**. An aligned value fits inside one word and takes **one fetch**; an unaligned value would straddle two words and need **two fetches**, so it would be slower (and some processors don't allow it). Alignment makes each access **faster**. It's not what makes access constant-time; that comes from the address formula below.

**Small values share a word:** one 8-byte word can hold, for example, 8 ASCII characters. The programming language handles all of this automatically.

### The address formula: why indexing is $`O(1)`$

If an array's 8-byte elements are stored one after another starting at address $`B`$, element $`i`$ (counting from 0) is at
```math
B + 8i.
```
The CPU computes this with one multiplication and one addition and reads the word directly, however long the array is. That's why indexing is **$`O(1)`$**, and why indexing starts at 0 (element 0 is at offset 0).

| Start $`B`$ | Element $`i`$ | Offset $`8i`$ | Address |
|---|---|---|---|
| 1E6B08h | 3 | 24 = 18h | 1E6B08h + 18h = **1E6B20h** |
| 1000h | 5 | 40 = 28h | 1000h + 28h = **1028h** |

Convert the offset to hex before adding, or add in decimal and convert back.

---

# Section 3: Python types and memory

## 3.1 Objects and variables

### Types

| Name | Python type |
|---|---|
| Integer | `int` |
| Floating point | `float` |
| Boolean | `bool` |
| Tuple | `tuple` |
| List | `list` |
| String | `str` |
| Dictionary | `dict` |
| Set | `set` |

`type(5347)` gives `int`. New types can be created with **classes**.

### Everything is an object

Assigning a value creates an **object**, which contains **the data** plus **extra information** Python needs to handle it. The list `[1, 2, -9]` holds the three numbers, its **length** (3), and information about the **functions tied to it** (such as `append(8)`). So an object always takes more memory than its raw data.

### How a running program uses memory

| Part | What it holds | Example |
|---|---|---|
| **1. Code** | Your instructions and the code of the libraries used | `if`, `for`, `print` statements |
| **2. Execution information** | What the program needs while running | Loop counters, function arguments, return values |
| **3. Variables** | The data the program creates | `x = 5347` |

Understanding the third part lets you predict which operations are fast and choose how to store data.

### Variables are names pointing to objects

Python keeps a **dictionary-like table**: each **key** is a variable name, each **value** is the **memory address** of the variable's object. There's one table for **global** variables (defined outside all functions) and a new one for **each function call**, so a variable `x` inside a function is different from a global `x` or an `x` in another function. This is the idea of a **namespace**. (`globals()` returns the global table.)

### What `x = 5347` does

1. **Creates an integer object** at a free location in memory, holding 5347 plus internal information. In the notes' Figure 3, it occupies three words, 1E6AD0h to 1E6AE7h.
2. **Records the address**: the entry for `x` in the table of names gets 1E6AD0h.

**`x` doesn't contain 5347; it refers to an object that does.**

```python
x = 5347
id(x)              # the object's identity (in CPython, its memory address)
import sys
sys.getsizeof(x)   # 28 bytes: far more than the 8 bytes of a raw 64-bit integer
```

- **Small integers** (−5 to 256) are created once and reused, for efficiency.
- **Very large integers** take more space, since `int` grows as needed (Section 1.3).
- **Floats, booleans, tuples, and strings** are stored the same way: an object is created and its address stored under the name. Each type has its own internal details (strings especially).

### Reassignment and immutability

Integers, floats, strings, and tuples are **immutable**: an object of these types never changes after creation. So `x = x + 1`:
1. computes 5347 + 1 and creates a **new** integer object for 5348,
2. updates `x` to point to the new object.

The old object isn't modified. If no name refers to it any more, Python frees its memory (**garbage collection**).

Example: after `a = 1000` and `b = a`, there is **one** integer object, with two names referring to it. After `a = a + 1`, `a` refers to a new object (1001), and **`b` is still 1000**, because the original object was never changed.

### Two remarks from the notes

- **Details depend on the interpreter** (the program that turns Python code into CPU instructions) and change between versions (e.g., Python 2.7 versus 3.8). The overall procedure stays the same.
- **Most of this applies to other languages.** Python's main difference is that it represents even basic types like integers **as objects**, while languages such as C store a number directly as its raw bits.

---

## 3.2 Lists and the cost of list operations

### What `values = [5347, 3971, 510]` creates

1. **Three integer objects**, one per number.
2. A **list object** containing:
   - internal information, such as the **size** (3),
   - the **addresses** of the three integer objects, in order, one per 8-byte word,
   - some **extra empty slots** for future appends (three in the notes' Figure 4).
3. The list object's address, stored under `values`.

In Figure 4, the list object occupies 1E6AC8h–1E6B37h; its first element slot is **1E6B08h**, which contains **1E6AC8h**, the address of the object holding 5347. **A list contains references, not the numbers themselves.**

### Indexing is $`O(1)`$, and starts at 0

`values[i]` is found at slot address $`1\text{E6B08h} + 8i`$ (Section 2.3): read the address stored there, then follow it to the object. Fixed work, so **$`O(1)`$** for any list length. Element 0 is at offset 0, which is why **indexing starts at 0**.

### Why references, and why NumPy

References **waste space and time**: every number needs its own object plus an 8-byte slot, and reading an element takes two memory accesses. Their advantage is **flexibility**: a list can **mix types** (a slot can point to a string object instead of an integer). C++, Java, and **NumPy** arrays instead **store the numbers directly**, which is why the notes recommend NumPy for many vector operations on large data.

**One million integers:**

| Storage | Memory |
|---|---|
| Python list | 8 MB of slots + about 28 MB of integer objects ≈ **36 MB** |
| NumPy `int64` array | $`10^6 \times 8`$ bytes = **8 MB** |

For 2 million integers: 16 MB + 56 MB = **72 MB** as a list, versus **16 MB** as a NumPy array.

NumPy is also faster: its numbers are **contiguous**, so reading them uses the cache well (Section 2.1), while a list's objects can be scattered; and NumPy runs whole loops in compiled code. Summing a large NumPy array is typically tens of times faster.

### Appending: amortized $`O(1)`$

`append` uses a spare slot. When none are left, Python allocates a **larger block elsewhere** (a constant factor larger), **copies** the references, and continues. A resize costs Θ(n), but happens rarely.

| Growth rule | Total cost of $`n`$ appends | Cost per append |
|---|---|---|
| **Constant factor** (e.g., ×2: capacities 1, 2, 4, 8, …) | copies $`\le 1 + 2 + 4 + \dots + n < 2n`$, so $`O(n)`$ | **amortized $`O(1)`$** |
| **One slot at a time** | $`1 + 2 + \dots + n = \frac{n(n+1)}{2} = \Theta(n^2)`$ | $`\Theta(n)`$ |

**Amortized** means the **average** over a sequence of operations: an individual append is occasionally slow, but the average is constant. CPython grows lists by a factor of about 1.125 instead of 2; any constant factor above 1 gives a geometric series, so the result is the same.

### Removing and inserting

- **Removing from the middle**: every later element is copied one position earlier to close the gap, so **Θ(n)** in the worst case.
- **Inserting in the middle** shifts later elements the other way: **Θ(n)**.
- **At the end**, nothing moves: `pop()` is $`O(1)`$. **At the front**, everything moves: `pop(0)` and `insert(0, x)` are **Θ(n)**.

For adding and removing at both ends, `collections.deque` does both in $`O(1)`$ (the queue ADT, P04L13).

### Searching and finding the maximum

`x in values`, `values.index(x)`, and `max(values)` must visit every element (as in MaxFind): **Θ(n)**.

### Cost of list operations

| Operation | Cost | Why |
|---|---|---|
| `values[i]` (read or write) | $`O(1)`$ | Address formula |
| `len(values)` | $`O(1)`$ | Size stored in the list object |
| `values.append(x)` | **Amortized $`O(1)`$** | Spare slots; rare resizes by a constant factor |
| `values.pop()` (end) | $`O(1)`$ | Nothing moves |
| `values.pop(0)`, `values.insert(0, x)` | $`\Theta(n)`$ | Every element shifts |
| `del values[i]`, `values.insert(i, x)` | $`\Theta(n)`$ worst case | Later elements shift |
| `x in values`, `values.index(x)` | $`\Theta(n)`$ | Elements checked one by one |
| `max`, `min`, `sum` | $`\Theta(n)`$ | Every element examined |

If a program does many of the Θ(n) operations, a list isn't the right structure; more sophisticated **data structures** do them much faster (P04L13–P04L14).

### Mutability and aliasing

Lists are **mutable**. Combined with references:

```python
a = [10, 20]
b = a            # copies the ADDRESS: one list, two names (aliases)
b[0] = 99
print(a)         # [99, 20]
b = a.copy()     # a NEW list (also: list(a) or a[:])
```

A classic trap:

```python
grid = [[0] * 3] * 3               # three references to the SAME inner list
grid[0][0] = 1                     # [[1, 0, 0], [1, 0, 0], [1, 0, 0]]
grid = [[0] * 3 for _ in range(3)] # three separate inner lists
```

---

## 3.3 Sets and dictionaries

### What they are

- A **set** is an unordered collection of **distinct** elements: `{"data", "mining"}`.
- A **dictionary** maps **keys** to **values**: `{"data": 3, "mining": 1}`.

Both need to **access their keys efficiently**. To do that, Python uses a **hash table** (P04L14).

### The idea of a hash table

A list finds an element quickly **by position** (address formula) but only finds one **by value** in Θ(n). A hash table turns a **key into a position**:

1. A **hash function** computes a number from the key (`hash("mining")`).
2. The number is reduced to a slot index (e.g., modulo the array size).
3. The key (and value) is stored in that slot.

A lookup computes the same hash and goes **directly** to the slot. Two keys landing in the same slot is a **collision**, handled by a rule such as trying another slot. With a good hash function and a table that isn't too full:

> Lookups, insertions, and deletions take **$`O(1)`$ on average**; in the **worst case**, if many keys collide, **Θ(n)**.

With Python's built-in hash functions, the worst case essentially never happens in practice.

### Lists, sets, and dictionaries

| Operation | List | Set | Dictionary |
|---|---|---|---|
| Find by position | $`O(1)`$ | — | — |
| Membership (`x in ...`) | $`\Theta(n)`$ | **$`O(1)`$ average** | **$`O(1)`$ average** (keys) |
| Add | Amortized $`O(1)`$ | $`O(1)`$ average | $`O(1)`$ average |
| Remove | $`\Theta(n)`$ | $`O(1)`$ average | $`O(1)`$ average |
| Look up a value by key | — | — | **$`O(1)`$ average** |
| Duplicates | Kept | Removed | Keys unique |
| Order | Kept | None | Insertion order (Python 3.7+) |

The price is **memory**: hash tables keep part of their array empty so collisions stay rare.

### Keys must be immutable (hashable)

Set elements and dictionary keys must be **hashable**, which in practice means **immutable**: numbers, strings, tuples. `{[1, 2]: "point"}` raises `TypeError: unhashable type: 'list'`. A key's slot is computed from its hash; if the key could change, its hash would change, and Python would look in the wrong slot and never find it again.

### Where you've already met one

The table of **variable names → addresses** from Section 3.1 is a dictionary: every use of a variable name is a dictionary lookup.

### Why this matters for text mining

| Task | Structure | Why |
|---|---|---|
| Is this token a stop word? | **Set** | Fast membership |
| The vocabulary of distinct terms | **Set** | Duplicates removed automatically |
| How often each term appears | **Dictionary** term → count (`collections.Counter`) | Fast lookup and update by key |
| Which documents contain each term (inverted index) | **Dictionary** term → list of documents | Direct access per term |
| The tokens of a document, in order | **List** | Order and duplicates kept |

**Example:** filtering $`10^6`$ tokens against a 500-word stop list takes up to $`10^6 \times 500 = 5 \times 10^8`$ comparisons with a **list**, but about $`10^6`$ operations with a **set**: hundreds of times faster.

---

## Glossary

| Term | Meaning |
|---|---|
| Bit | A single binary digit, 0 or 1 |
| Positional notation | Each digit is multiplied by a power of the base depending on its position |
| Binary / hexadecimal | Base 2 / base 16 |
| Nibble | 4 bits; one hex digit |
| Byte | 8 bits; 256 values |
| Word | The number of bits the processor handles in one operation (64 on most processors today) |
| Unsigned integer | Non-negative integer in plain binary; range 0 to $`2^n - 1`$ |
| Two's complement | Signed representation where the leftmost bit has weight $`-2^{n-1}`$; range $`-2^{n-1}`$ to $`2^{n-1} - 1`$ |
| Overflow | A result outside the representable range, which wraps around |
| Floating point | Representation as sign × significant digits × $`2^{\text{exponent}}`$ |
| Single / double precision | 32-bit / 64-bit floating point |
| `inf` / `nan` | Infinity / "not a number" |
| ASCII | 1-byte character encoding; 128 standard characters |
| Extended ASCII | Tables using codes 128–255 for extra characters; several incompatible versions |
| Unicode | Standard assigning a code point to every character |
| Code point | The number Unicode assigns to a character (e.g., U+00E9) |
| Encoding scheme | A way of turning code points into bytes (UTF-8, UTF-16) |
| UTF-8 | Variable-length encoding, 1–4 bytes per character, ASCII-compatible |
| Mojibake | Garbled text from decoding bytes with the wrong encoding |
| CPU (processor) | The component that performs all arithmetic and logical operations |
| Register | A tiny, very fast storage location inside the CPU |
| Fetch–decode–execute cycle | The CPU's loop of reading, decoding, and running instructions |
| Clock frequency | Cycles per second (e.g., 3.6 GHz = 3.6 billion) |
| Core | An independent processing unit on the CPU chip; several cores run in parallel |
| Cache | Small fast memory on the CPU chip holding recently used data |
| Temporal / spatial locality | Data used now is likely reused soon / data near it is likely used soon |
| RAM (main memory) | Volatile, limited memory holding running programs and their data |
| External memory | Permanent, large, slow storage: hard disks (HDD) and solid-state drives (SSD) |
| Volatile | Loses its contents when the power is off |
| Memory hierarchy | Registers → cache → RAM → SSD → hard disk: each larger but slower |
| Memory address | The number identifying a byte's location in memory |
| Alignment | Storing an 8-byte value at an address that is a multiple of 8 |
| Object | Data plus the extra information Python needs to handle it |
| Namespace | A table mapping variable names to object addresses (global, or per function call) |
| Immutable / mutable | Can't / can be changed after creation (ints, strings, tuples / lists, sets, dicts) |
| Garbage collection | Freeing the memory of objects no name refers to |
| Reference | The address of an object, as stored in a variable or a list slot |
| Amortized cost | The average cost per operation over a sequence of operations |
| Alias | Two names referring to the same object |
| Hash table | Array where a key's position is computed by a hash function |
| Hash function | Function computing a number from a key, used to choose its slot |
| Collision | Two keys mapped to the same slot |
| Hashable | Usable as a set element or dictionary key; in practice, immutable |

---

## Key takeaways

1. **Positional notation** works in every base. **Hex digits are exactly 4 bits**, so binary ↔ hex needs no arithmetic.
2. **$`n`$ bits hold $`2^n`$ values**; $`N`$ values need $`\lceil \log_2 N \rceil`$ bits. Memory = number of values × bytes per value.
3. **Unsigned:** 0 to $`2^n - 1`$. **Two's complement:** $`-2^{n-1}`$ to $`2^{n-1} - 1`$, with the leftmost bit weighted $`-2^{n-1}`$. Negate by **inverting and adding 1**, and verify with the weights.
4. Two's complement makes **addition and subtraction use one circuit**; fixed sizes cause silent **overflow** (Python's `int` doesn't overflow, NumPy's types do).
5. **Floats are approximations** with relative precision: gaps grow with magnitude, and only fractions with power-of-2 denominators are exact. **Compare floats within a tolerance**, never with `==`.
6. **Characters are numbers.** Unicode separates the **code point** (which character) from the **encoding** (which bytes). Decoding with the wrong encoding silently garbles text.
7. The **CPU** loads data into **registers**, operates on it, and stores results. At a few GHz it does roughly **$`10^9`$ operations per second**. **Cores** give at most a constant-factor speedup, so complexity doesn't change.
8. The **cache** exploits **locality**: reading memory **in order** is much faster than jumping around.
9. **RAM** is volatile and limited; **external memory** is permanent, large, and slow. A disk access can cost **100,000 times** a memory access, so for large data, **disk accesses dominate**: first ask whether the data fits in RAM.
10. Memory is **byte-addressed**; 8-byte values are **aligned** to multiples of 8 for single-word fetches. The formula **$`B + 8i`$** makes indexing $`O(1)`$.
11. In Python, **variables are names pointing to objects**, and objects carry overhead (a small `int` takes 28 bytes). Reassigning an immutable value creates a **new object**.
12. **Lists store references**: indexing and appending are fast ($`O(1)`$, amortized $`O(1)`$ thanks to constant-factor growth), but inserting, deleting in the middle or at the front, and searching are **Θ(n)**. **NumPy** arrays store numbers directly: smaller and faster for numerical work.
13. **Sets and dictionaries** are **hash tables**: membership, insertion, deletion, and lookup by key are **$`O(1)`$ on average**. Keys must be **immutable**. Choosing the right structure can change running time by orders of magnitude.

---

## Self-check questions

1. Convert 200 to binary and to hexadecimal.
2. Convert 0x1A3 to decimal.
3. How many bits are needed to give a unique ID to each of 1,000,000 users?
4. How much memory do 50 million 32-bit integers take?
5. What's the range of an unsigned 16-bit integer, and of a signed 8-bit integer?
6. Write −1 and −100 in 8-bit two's complement, and check them with the weights.
7. In unsigned 8-bit arithmetic, what is 200 + 100? In signed 8-bit arithmetic, what is −100 − 50?
8. Why does two's complement have only one zero, while sign and magnitude has two?
9. Is 0.625 stored exactly as a float? Is 0.2?
10. Why is `0.1 + 0.2 == 0.3` false, and how should the comparison be written?
11. What's the difference between a Unicode code point and an encoding?
12. How many bytes does "€5" take in UTF-8?
13. What two things does the size of a CPU's registers determine?
14. A CPU runs at 2 GHz, doing about one operation per cycle. Roughly how long does an algorithm with $`4 \times 10^{11}`$ steps take?
15. Can running an exponential-time algorithm on 64 cores make it polynomial? Why or why not?
16. Order these from fastest to slowest, and say which keep their data without power: hard disk, registers, RAM, SSD, cache.
17. An algorithm performs $`10^5`$ random reads. Roughly how long does it take if each read goes to RAM (100 ns), and if each goes to an SSD (100 µs)?
18. Memory is aligned to 8-byte words. What is the next word address after 1F8h? An array of 8-byte values starts at 2000h: where is element 10?
19. What does "word" mean in computer architecture, and how is that different from its meaning in text mining?
20. What two things happen when Python executes `y = 3.5`?
21. Why does an integer like 5347 take more memory in Python than its 8 bytes of raw data?
22. After `a = 1000` and `b = a`, how many integer objects exist? Then `a = a + 1` runs. What is `b` now, and why?
23. A function uses a variable called `x`, and there's also a global variable called `x`. Do they interfere with each other?
24. Roughly how much memory do 5 million integers take as a Python list, and as a NumPy `int64` array?
25. Why is `append` amortized $`O(1)`$, while `insert(0, x)` is $`\Theta(n)`$?
26. Explain the output of `grid = [[0] * 2] * 2; grid[0][0] = 1; print(grid)`.
27. Which structure would you use for each: (a) checking whether words belong to a large vocabulary; (b) keeping the tokens of a document in their original order; (c) counting how often each term appears?
28. Why can't a list be used as a dictionary key?
29. You check 2,000,000 tokens against a stop list of 300 words. Roughly how many operations does it take with the stop list stored as a list, and as a set?
30. What's the worst-case cost of a set lookup, and when would it happen?

---

## Answers

1. **Binary:** 200 = 128 + 64 + 8 = `11001000`. **Hex:** split into `1100 1000` = **C8**.
2. $`1 \cdot 16^2 + 10 \cdot 16 + 3 = 256 + 160 + 3 = 419`$.
3. $`\lceil \log_2 10^6 \rceil = 20`$, since $`2^{20} = 1{,}048{,}576 \ge 10^6`$ and $`2^{19} = 524{,}288`$ is too few.
4. 32 bits = 4 bytes, so $`50 \times 10^6 \times 4 = 200`$ MB.
5. **Unsigned 16-bit:** 0 to 65,535. **Signed 8-bit:** −128 to 127.
6. **−1:** 1 = `0000 0001` → invert `1111 1110` → add 1 → **`1111 1111`**; check: −128 + 127 = −1 ✓. **−100:** 100 = `0110 0100` → invert `1001 1011` → add 1 → **`1001 1100`**; check: −128 + 16 + 8 + 4 = −100 ✓.
7. **Unsigned:** 300 exceeds 255, so it wraps to 300 − 256 = **44**. **Signed:** −150 is below −128, so it wraps to −150 + 256 = **106**. Both are overflow.
8. In sign and magnitude, `0000 0000` (+0) and `1000 0000` (−0) both mean zero. In two's complement, `1000 0000` means −128, and negating zero gives `1 0000 0000`, which wraps back to `0000 0000`: only one pattern means zero.
9. **0.625 = 5/8** has a power-of-2 denominator, so it's **exact** ($`2^{-1} + 2^{-3}`$). **0.2 = 1/5** isn't, so it's stored approximately.
10. 0.1, 0.2, and 0.3 are all rounded when stored, and the rounding errors don't cancel, so the stored sum differs slightly from the stored 0.3. Write `math.isclose(0.1 + 0.2, 0.3)` (or `np.isclose` for arrays).
11. The **code point** is the number Unicode assigns to a character (which character it is, e.g., € = U+20AC). The **encoding** is the rule for writing code points as bytes (how it's stored, e.g., € = E2 82 AC in UTF-8).
12. € takes 3 bytes and "5" takes 1 (it's ASCII), so **4 bytes**, for 2 characters.
13. **How large the numbers are** that the CPU handles in one step (the word size), and **how much memory it can address**.
14. $`4 \times 10^{11} / (2 \times 10^9) = 200`$ seconds, about **3.3 minutes**.
15. **No.** 64 cores give at most a 64-fold speedup, a constant factor. An exponential running time divided by a constant is still exponential.
16. **Registers → cache → RAM → SSD → hard disk.** Only the **SSD and the hard disk** keep their data without power; registers, cache, and RAM are volatile.
17. **RAM:** $`10^5 \times 10^{-7}`$ s = **0.01 s**. **SSD:** $`10^5 \times 10^{-4}`$ s = **10 s**, a thousand times slower.
18. 1F8h + 8 = **200h** (F8h = 248, and 248 + 8 = 256 = 100h, so 1F8h + 8h = 200h). Element 10: offset 8 × 10 = 80 = **50h**, so 2000h + 50h = **2050h**.
19. In computer architecture, a **word** is the amount of data the processor handles in one operation (64 bits = 8 bytes on a 64-bit machine), whatever that data is. In text mining, a word is a word of text, which MRS calls a **token** or **term**. The two meanings are unrelated.
20. Python **creates a float object** holding 3.5 (plus internal information) at a free location in memory, and **stores its address** under the name `y` in the table of variable names.
21. A Python integer is an **object**: besides the value, it holds internal information such as its type and bookkeeping data, so it takes about 28 bytes instead of 8.
22. **One** object, with two names referring to it. After `a = a + 1`, Python creates a **new** object for 1001 and points `a` to it. Integers are immutable, so the original object is unchanged and **`b` is still 1000**.
23. **No.** Each function call has its own **namespace**, separate from the global one, so the two `x`s are different variables. (Assigning to `x` inside the function creates a local `x`, unless the function declares `global x`.)
24. **List:** 5 million × 8 bytes = 40 MB of slots, plus 5 million × 28 bytes = 140 MB of objects: about **180 MB**. **NumPy:** 5 million × 8 bytes = **40 MB**.
25. `append` writes into a spare slot at the end; when the slots run out, the list grows by a constant factor, so the copying averages out to $`O(1)`$ per append. `insert(0, x)` must shift **every** existing element one position, so it always costs Θ(n).
26. It prints `[[1, 0], [1, 0]]`. `[[0] * 2] * 2` creates **two references to the same inner list**, so changing `grid[0][0]` changes "both" rows. Use `[[0] * 2 for _ in range(2)]` for separate rows.
27. (a) **Set** (fast membership). (b) **List** (keeps order and duplicates). (c) **Dictionary** from term to count (or `collections.Counter`).
28. Lists are **mutable**. A key's slot is computed from its hash; if the key changed, its hash would change, and Python would look in the wrong slot. So lists aren't hashable.
29. **List:** up to 2,000,000 × 300 = **6 × 10⁸** comparisons. **Set:** about **2 × 10⁶** operations, since each check is $`O(1)`$ on average.
30. **Θ(n)**, when many keys **collide** in the same slots. With a good hash function (such as Python's built-in ones) this essentially never happens.

---

## Connections

| Topic in this lesson | Developed in |
|---|---|
| Encodings and decoding documents | P03L09b, Section 1 (obtaining the character sequence) |
| Case folding (one bit between cases) | P03L09b, Section 2 (normalization) |
| Sets for stop lists and vocabularies | P03L09b, Section 2 (stop words, vocabulary) |
| Dictionaries for term counts and the inverted index | P03L10–P03L11 (tf-idf, inverted indexes) |
| Queues, stacks, and deques | P04L13 (abstract data types) |
| Hash tables, collisions, and their guarantees | P04L14 (the map ADT and hashing) |
| $`10^9`$ steps per second; constant factors versus complexity | P01L03 (analysis of algorithms) |
| Geometric sums and amortized cost | P01L03 (summations) |
| $`\log_2 N`$ bits of information | P01L03 (binary search lower bound) |
| RAM versus disk, MapReduce, data streams | P01L01 (scalability) |
| Sparse storage of large matrices | P01L02 (sparsity), P03L10 (tf-idf vectors) |
