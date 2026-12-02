# P01L03 · Analysis of Algorithms

**Part 1:** Foundations · **Lesson:** 03 of 23 · **Dates:** September 28 – October 1
**Readings:** Professor's notes (Anagnostopoulos, *Some Basic Computer-Science Concepts for Data Scientists*), Sections 5.0–5.5
**Previous:** P01L02, Types of data · **Next:** P01L04, Computational complexity

---

## Learning objectives

After this lesson you should be able to:

1. Define an algorithm, and analyze one in three steps: **correctness, efficiency, optimality**.
2. Prove a loop correct with a **loop invariant**.
3. Count an algorithm's steps as a function of the input size, and distinguish **best, worst, and average case**.
4. Define **O, Ω, and Θ** formally, prove bounds from the definitions, and use the practical rules.
5. Analyze **nested loops** with summation formulas.
6. Recognize a **gap** between an algorithm and a lower bound, and know the three ways it can be closed.
7. Write and solve **recurrences** for recursive algorithms (factorial, Fibonacci, binary search).

---

## 1. Algorithms and how we evaluate them

An **algorithm** is a finite sequence of unambiguous instructions that solves a **computational problem**. Three terms should be kept apart:

| Term | Meaning | Example |
|---|---|---|
| **Problem** | A specification of the input and the required output | Input: an array of $`n`$ numbers. Output: the largest one. |
| **Instance** | One specific input | $`[4, 9, 2, 7]`$ |
| **Algorithm** | A method that produces the correct output for **every** instance | MaxFind |

Algorithms are written in **pseudocode**: precise enough to analyze, independent of any programming language. In the notes, arrays are indexed from 1 and ← denotes assignment.

Evaluating an algorithm means answering three questions, **in this order**:

1. **Correctness:** does it always return the right answer?
2. **Efficiency:** how does its cost grow with the input size?
3. **Optimality:** could any algorithm be asymptotically faster?

---

## 2. Correctness: MaxFind and loop invariants

### 2.1 The algorithm (Notes, Figure 5)

```
1.  Function MaxFind(A)
2.  Input: A, an array of size n
3.  Output: the maximum among the values in A
4.  max ← A[1]
5.  for i = 2 to n:
6.      if A[i] > max:
7.          max ← A[i]
8.      end if
9.  end for
10. return max
```

The idea: keep the largest value seen so far, and update it whenever a larger one appears.

### 2.2 Proof by loop invariant

The notes prove correctness by induction over the loop. The statement being proved is a **loop invariant**, a property that holds at the end of every iteration:

> **Invariant.** At the end of iteration $`i`$, `max` equals $`\max\lbrace A[1], \dots, A[i]\rbrace`$.

A loop-invariant proof always has three parts:

| Part | What to show | For MaxFind |
|---|---|---|
| **Initialization** | The invariant holds at the start | Before the loop, `max = A[1]`, the maximum of the one-element prefix. (If $`n = 1`$, the loop doesn't run and A[1] is returned, which is correct.) |
| **Maintenance** | If it holds after iteration $`i'`$, it holds after $`i' + 1`$ | Two cases. If $`A[i'+1] \le`$ `max`, nothing changes, and `max` is still at least every element up to $`i'+1`$. If $`A[i'+1] >`$ `max`, then $`A[i'+1]`$ exceeds all earlier elements, and line 7 makes it the new `max`. |
| **Termination** | When the loop ends, the invariant gives the result | After $`i = n`$, `max` is the maximum of $`A[1..n]`$, the whole array. |

The notes present the first two parts as a base case and inductive step, and the third at the end. This three-part structure is the standard way to prove loops correct, and it will be reused for binary search and the sorting algorithms (P04L12).

---

## 3. Efficiency: counting steps

### 3.1 Why we count steps instead of measuring time

A program's running time depends on the input, the programming language, the quality of the implementation, and the hardware. To evaluate the **algorithm itself**, we count the number of **elementary steps** it performs, as a function of the **input size** $`n`$.

**The model (a complement to the notes).** We assume each basic operation (an assignment, a comparison, an arithmetic operation, or an array access) takes **one step**, a constant amount of time. This is called the **RAM model** of computation. It's an idealization: very large numbers, for example, don't fit in one machine word (see the factorial caveat in Section 7.2).

### 3.2 Counting MaxFind

- Lines 4 and 10 run **once** each.
- The loop runs $`n - 1`$ times. Each iteration executes the loop control (line 5) and the comparison (line 6), and **possibly** the update (line 7).

How often line 7 runs depends on the input, which leads to three different analyses:

| Case | When | Line 7 runs | Total steps |
|---|---|---|---|
| **Best** | $`A[1]`$ is the maximum | 0 times | $`2(n-1) + 2 = 2n`$ |
| **Worst** | $`A`$ is sorted in increasing order (all distinct) | $`n - 1`$ times | $`3(n-1) + 2 = 3n - 1`$ |
| **Average** (complement) | Random order | about $`\ln n`$ times | about $`2n + \ln n`$ |

**Where the average case comes from.** In a random ordering, element $`i`$ is the largest of the first $`i`$ with probability $`1/i`$, so the expected number of updates is $`\tfrac12 + \tfrac13 + \dots + \tfrac1n = H_n - 1 \approx \ln n`$, where $`H_n`$ is the harmonic number.

**We analyze the worst case by default**, because it's a **guarantee**: the algorithm never takes longer, whatever the input. From now on, $`T(n)`$ denotes the worst-case running time unless stated otherwise.

### 3.3 Exact counts depend on the description

The notes rewrite MaxFind with a `while` loop (Figure 6), and the count becomes $`4(n-1) + 3 = 4n - 1`$ instead of $`3n - 1`$. It's the **same algorithm**, but a different description gives a different number.

Exact constants therefore aren't meaningful properties of an algorithm. The **rate of growth** is: both versions grow **linearly** in $`n`$. Asymptotic notation captures exactly this.

---

## 4. Asymptotic notation

### 4.1 Big O: upper bound

> **Definition.** $`T(n) = O(g(n))`$ if there exist constants $`c > 0`$ and $`n_0 \ge 1`$ such that
> ```math
> T(n) \le c \cdot g(n) \quad \text{for all } n \ge n_0.
> ```

- The constant $`c`$ lets us **ignore constant factors**.
- The threshold $`n_0`$ lets us **ignore small inputs**.

Together they mean we only care about growth for **large $`n`$**, which is why this is called **asymptotic** notation.

### 4.2 Proving a Big O bound

Find explicit $`c`$ and $`n_0`$, and check the inequality.

**Example 1 (from the notes).** $`T(n) = 7n^3 + 50n^2 - 10n + 4`$. Show $`T(n) = O(n^3)`$.
- $`7n^3`$: keep it.
- $`50n^2 \le n^3`$ when $`n \ge 50`$.
- $`-10n \le 0`$ for $`n \ge 0`$, so drop it.
- $`4 \le n^3`$ when $`n \ge 2`$.

So for $`n \ge 50`$: $`T(n) \le 7n^3 + n^3 + 0 + n^3 = 9n^3`$. With $`c = 9`$ and $`n_0 = 50`$, $`T(n) = O(n^3)`$. Any valid pair works; finding the smallest $`c`$ doesn't matter.

**Example 2.** MaxFind: $`T(n) = 3n - 1 \le 3n`$ for $`n \ge 1`$, so $`T(n) = O(n)`$ with $`c = 3`$, $`n_0 = 1`$.

**Example 3 (a disproof).** Is $`n^2 = O(n)`$? Suppose $`n^2 \le cn`$ for all $`n \ge n_0`$. Dividing by $`n`$ gives $`n \le c`$, which fails for every $`n > c`$. No constant works, so $`n^2 \ne O(n)`$.

### 4.3 Practical rules

You rarely need the definition directly. These rules cover most cases:

1. **Constant factors:** $`k \cdot f(n) = O(f(n))`$ for any constant $`k > 0`$.
2. **Dominant term:** a sum is bounded by its fastest-growing term. $`n^3 + 1000n^2 + n = O(n^3)`$.
3. **Sums (sequential code):** if $`f = O(h)`$ and $`g = O(h)`$, then $`f + g = O(h)`$. Two loops one after the other: $`O(n) + O(n) = O(n)`$.
4. **Products (nested code):** if $`f = O(a)`$ and $`g = O(b)`$, then $`f \cdot g = O(ab)`$. A loop of $`n`$ iterations doing $`O(n)`$ work each costs $`O(n^2)`$.
5. **Logarithms:** the base doesn't matter, since $`\log_a n = \log_b n / \log_b a`$ differs by a constant factor. Write $`O(\log n)`$.

The notes' growth rules (with $`a, b, c, d`$ positive constants):
- $`n^c = O(n^d)`$ for $`c \le d`$
- $`\log^c n = O(n^d)`$: any power of a log grows slower than any power of $`n`$
- $`n^c = O(d^n)`$ for $`d > 1`$: any polynomial grows slower than any exponential
- more generally, $`n^c = O(d^{\,a n^b})`$ for $`d > 1`$

### 4.4 The growth hierarchy

From the notes, slowest to fastest:

```math
1 \;\le\; \log\log n \;\le\; \log n \;\le\; \log^2 n \;\le\; \sqrt n \;\le\; n \;\le\; n\log\log n \;\le\; n\log n \;\le\; n\sqrt n \;\le\; n^2 \;\le\; n^3 \;\le\; 2^n
```

**What the hierarchy means in practice** (a complement), assuming about $`10^9`$ steps per second:

| $`g(n)`$ | $`n = 10`$ | $`n = 1{,}000`$ | $`n = 10^6`$ | Time at $`n = 10^6`$ |
|---|---|---|---|---|
| $`\log_2 n`$ | 3 | 10 | 20 | instant |
| $`n`$ | 10 | $`10^3`$ | $`10^6`$ | 1 ms |
| $`n \log_2 n`$ | 33 | $`10^4`$ | $`2 \times 10^7`$ | 20 ms |
| $`n^2`$ | 100 | $`10^6`$ | $`10^{12}`$ | about 17 minutes |
| $`n^3`$ | $`10^3`$ | $`10^9`$ | $`10^{18}`$ | about 32 years |
| $`2^n`$ | 1,024 | about $`10^{301}`$ | — | impossible |

On data-mining-sized inputs, $`O(n \log n)`$ is effortless, $`O(n^2)`$ is painful, and $`O(2^n)`$ is hopeless even for $`n = 100`$.

The notes include matplotlib code (Figure 7) to plot these functions. Plotting them is worth doing once, with and without a logarithmic y-axis.

### 4.5 Big Ω: lower bound

> **Definition.** $`T(n) = \Omega(g(n))`$ if there exist constants $`c > 0`$ and $`n_0 \ge 1`$ such that
> ```math
> T(n) \ge c \cdot g(n) \quad \text{for all } n \ge n_0.
> ```

This is the mirror image of O: from some point on, $`T`$ is **at least** a constant multiple of $`g`$. It's used, in particular, to state that **no algorithm** for a problem can run faster than $`g(n)`$.

### 4.6 Big Θ: tight bound

> **Definition.** $`T(n) = \Theta(g(n))`$ if $`T(n) = O(g(n))`$ **and** $`T(n) = \Omega(g(n))`$.

This says $`T`$ grows **exactly like** $`g`$, up to constant factors.

For $`T(n) = 7n^3 + 50n^2 - 10n + 4`$:
- **Upper bounds** (can be loose): $`O(n^3)`$, $`O(n^4)`$, $`O(2^n)`$
- **Lower bounds** (can be loose): $`\Omega(n^3)`$, $`\Omega(n^2)`$, $`\Omega(\log n)`$
- **Tight bound:** $`\Theta(n^3)`$, and only this one

The notes also mention **little-o** and **little-ω** (strict bounds). $`T(n) = o(g(n))`$ means $`T(n)/g(n) \to 0`$ as $`n \to \infty`$. They aren't used in the course.

### 4.7 Three common misunderstandings

1. **"O means worst case."** No. O bounds a **function**. Best, worst, and average case are **which function** we bound. One can state a Θ bound on the worst case or an O bound on the best case.
2. **"O(n²) means quadratic."** Not necessarily. MaxFind is also $`O(n^2)`$, which is true but uninformative. When the exact growth is known, state the tight bound with **Θ**.
3. **The "=" sign.** $`T(n) = O(n)`$ means $`T`$ **belongs to** the set of functions growing at most linearly. It's one-directional: writing $`O(n) = T(n)`$ makes no sense.

---

## 5. Optimality

### 5.1 MaxFind is optimal

MaxFind runs in $`O(n)`$. Can any algorithm do better?

**No.** Every correct algorithm must examine **every element**. If an algorithm never looked at $`A[k]`$, then on an input where $`A[k]`$ is the largest value, it would return a wrong answer. So any correct algorithm takes $`\Omega(n)`$ steps.

The upper bound of the algorithm matches the lower bound of the problem, so **MaxFind is asymptotically optimal**.

### 5.2 Upper bounds versus lower bounds

| | Describes | Meaning |
|---|---|---|
| **Upper bound** $`O(g)`$ | One **algorithm** | "This algorithm never takes more than about $`g(n)`$ steps." |
| **Lower bound** $`\Omega(g)`$ | The **problem** | "Every possible algorithm takes at least about $`g(n)`$ steps." |

When the two match, the problem is solved optimally. The argument used above, "any algorithm must read the whole input," is the simplest lower-bound technique.

### 5.3 The downside of asymptotics

Asymptotic notation hides constants, and sometimes they matter. Two $`\Theta(n)`$ algorithms can differ by a factor of 10 in practice. Precise analysis is occasionally needed, but asymptotic analysis gives the right picture in the vast majority of cases, in theory and usually in practice.

---

## 6. Prefix sums: closing a gap

### 6.1 The problem

Given an array $`A[1..n]`$, compute the **prefix-sum array** $`S`$, where
```math
S[i] = \sum_{j=1}^{i} A[j] = A[1] + A[2] + \dots + A[i], \qquad i \in [n] = \lbrace 1, \dots, n\rbrace .
```

Example: $`A = [3, 1, 4, 1, 5]`$ gives $`S = [3, 4, 8, 9, 14]`$.

### 6.2 The direct algorithm (Notes, Figure 8)

```
1.  Function PrefixSum(A)
4.  for i = 1 to n:
5.      S[i] ← 0
6.      for j = 1 to i:
7.          S[i] ← S[i] + A[j]
8.      end for
9.  end for
10. return S
```

**Correctness** is immediate: the inner loop applies the definition of $`S[i]`$ directly.

**Running time.** The most frequently executed step is line 7, inside both loops. For a given $`i`$ it runs $`i`$ times, and $`i`$ ranges from 1 to $`n`$:
```math
\sum_{i=1}^{n} i = \frac{n(n+1)}{2} = \Theta(n^2).
```

The analysis is **tight**: $`n(n+1)/2 \ge n^2/2`$, so the algorithm really does take quadratic time, not just at most quadratic.

### 6.3 The gap

Is PrefixSum optimal? As with MaxFind, any algorithm must read all of $`A`$, so the problem has a lower bound of $`\Omega(n)`$. But the algorithm takes $`\Theta(n^2)`$. There's a **gap** between the best known algorithm and the best known lower bound.

When such a gap exists, at least one of three things is true, and possibly more than one:

| | Possibility | How researchers attack it |
|---|---|---|
| 1 | **The analysis isn't tight**: the algorithm is actually faster than the bound we proved | Analyze more carefully to lower the upper bound, or find an input where the algorithm really takes that long, which proves the analysis tight |
| 2 | **A faster algorithm exists** | Design a better algorithm, by combining known techniques or inventing new ones |
| 3 | **The lower bound isn't tight**: the problem is genuinely harder than we've shown | Prove a stronger lower bound, using combinatorics, information theory, probability, or communication complexity |

Pursuing one direction often informs another. Failing to find a faster algorithm, for example, can reveal why the problem is hard and lead to a better lower bound. Many important problems still have open gaps.

### 6.4 Closing the gap: PrefixSumFast (Notes, Figure 9)

For prefix sums, possibility 2 holds. The key observation is that each prefix sum extends the previous one:
```math
S[i] = S[i-1] + A[i].
```

```
1. Function PrefixSumFast(A)
4. S[1] ← A[1]
5. for i = 2 to n:
6.     S[i] ← S[i-1] + A[i]
7. end for
8. return S
```

**Correctness** follows by induction on $`i`$. **Running time:** one loop of $`n - 1`$ iterations with constant work, so $`\Theta(n)`$.

This matches the lower bound, so **PrefixSumFast is optimal** and the gap is closed. The direct algorithm wasted work by recomputing each sum from scratch, the same kind of waste that dynamic programming eliminates (P02L08).

> **Course link.** Prefix sums come back in the 1D k-means DP (P06L18): with prefix sums of $`x`$ and $`x^2`$, the cost of any cluster can be computed in $`O(1)`$.

---

## 7. Recursion

### 7.1 What recursion is

A **recursive** function calls itself on a smaller input. (More generally, a chain of functions can call each other in a cycle, but the course only uses direct self-calls.) Recursion often makes algorithms much more natural to describe, though it's never strictly necessary.

Every recursive function needs a **base case**, a condition under which it returns without recursing. Otherwise it would call itself forever.

**Analyzing recursion.** The running time of a recursive algorithm depends on itself, so it's described by a **recurrence relation**: an equation expressing $`T(n)`$ in terms of $`T`$ on smaller inputs. Solving the recurrence gives the running time.

**A standard way to solve recurrences** (the method used in the notes):
1. **Unroll** the recurrence several times until a pattern appears.
2. **Guess** the closed form from the pattern.
3. **Prove** the guess by induction (the **substitution method**).

### 7.2 Factorial: a linear recurrence

```
1. Function Factorial(n)
4. if n = 0:
5.     return 1
6. end if
7. return n · Factorial(n − 1)
```

**Correctness** follows from $`n! = n \cdot (n-1)!`$ and $`0! = 1`$.

**Input size.** Here the input is a single number, and the running time depends on its **value** $`n`$, not on a number of elements. So $`T(n)`$ is the time to compute $`n!`$.

**Recurrence.** Line 4 costs 1 step. If $`n = 0`$, line 5 adds 1 more. Otherwise, line 7 makes a call costing $`T(n-1)`$, plus 1 multiplication and 1 return:
```math
T(n) = \begin{cases} 2 & \text{if } n = 0, \\ T(n-1) + 3 & \text{otherwise.} \end{cases}
```

The specific constants 2 and 3 don't matter. What matters is that each call does a **constant** amount of work besides the recursive call.

**Unrolling:**
```math
T(n) = T(n-1) + 3 = T(n-2) + 3\cdot2 = T(n-3) + 3\cdot3 = \dots = T(n-i) + 3i = \dots = T(0) + 3n = 3n + 2.
```

**Proof by induction.** For $`n = 0`$: $`T(0) = 2 = 3\cdot0 + 2`$. ✓ Assuming $`T(n-1) = 3(n-1) + 2`$:
```math
T(n) = T(n-1) + 3 = 3(n-1) + 2 + 3 = 3n + 2. \checkmark
```

So $`T(n) = 3n + 2 = \Theta(n)`$.

> **Caveat (the notes' footnote).** We assumed multiplication takes constant time. But $`n!`$ grows very fast and soon doesn't fit in a CPU register, and multiplying large numbers takes time that depends on their length. This is an advanced point, and the course ignores it.

### 7.3 Fibonacci: an exponential recurrence

The Fibonacci numbers are $`F_0 = 0`$, $`F_1 = 1`$, and $`F_n = F_{n-2} + F_{n-1}`$ for $`n \ge 2`$, giving 0, 1, 1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144, …

**The direct recursive algorithm** (Notes, Figure 11):

```
1. Function Fibonacci(n)
4. if n ≤ 1:
5.     return n
6. end if
7. return Fibonacci(n − 2) + Fibonacci(n − 1)
```

It applies the definition directly, so it's correct. Its recurrence is
```math
T(n) = \begin{cases} 2 & \text{if } n \le 1, \\ T(n-2) + T(n-1) + 3 & \text{otherwise.} \end{cases}
```

This looks almost like factorial's, but having **two** recursive calls, each reducing $`n`$ by only a **constant**, makes it **exponential**.

**Lower bound.** Since $`T(n-1) \ge T(n-2)`$:
```math
T(n) \ge 2\,T(n-2) \ge 4\,T(n-4) \ge 8\,T(n-6) \ge \dots \ge 2^i\,T(n-2i) \ge \dots \ge 2^{n/2}\,T(0) = 2^{n/2+1}
```
(for even $`n`$; odd $`n`$ is similar). So $`T(n) = \Omega(2^{n/2})`$.

> **Complement.** The exact growth rate is $`\Theta(\varphi^n)`$, where $`\varphi = (1+\sqrt5)/2 \approx 1.618`$ is the golden ratio. The number of calls made is exactly $`2F_{n+1} - 1`$, so computing $`F_{25}`$ this way makes 242,785 calls.

**Why it's slow: repeated work.** Computing $`F_n`$ requires $`F_{n-1}`$ and $`F_{n-2}`$, and computing $`F_{n-1}`$ requires $`F_{n-2}`$ **again**. So $`F_{n-2}`$ is computed twice, $`F_{n-4}`$ about four times, and so on. The duplication grows exponentially.

**Fixes:**
- **Memoization:** keep the recursion, but store each result the first time it's computed and look it up afterward. This is the top-down form of **dynamic programming** (P02L08).
- **Tail recursion:** another technique, mentioned in the notes but not covered.
- **Iteration** (the simplest fix, Notes Figure 12):

```
1.  Function FibonacciIterative(n)
4.  if n ≤ 1: return n
7.  previousValue ← 0
8.  currentValue ← 1
9.  for i = 2 to n:
10.     newValue ← previousValue + currentValue
11.     previousValue ← currentValue
12.     currentValue ← newValue
13. end for
14. return currentValue
```

This runs in $`O(n)`$ time, an exponential improvement, using only three variables.

### 7.4 Binary search: a logarithmic recurrence

**Problem.** Given an array $`A`$ sorted in **nondecreasing** order and a value $`x`$, return an index where $`x`$ occurs, or $`-1`$ if it doesn't.

A linear scan solves it in $`O(n)`$ but ignores the sorting. Binary search uses it, the same way you search a dictionary: look at the **middle** element. If it's $`x`$, you're done. If $`x`$ is smaller, search only the **left half**; if larger, only the **right half**. Each step discards half of the remaining candidates.

**The algorithm (Notes, Figure 13).** The first call is `BinarySearch(A, 1, n, x)`.

```
1.  Function BinarySearch(A, low, high, x)
7.  if high < low:
8.      return −1
9.  end if
10. mid ← ⌊(low + high) / 2⌋
11. if x = A[mid]:
12.     return mid
13. else if x < A[mid]:
14.     return BinarySearch(A, low, mid − 1, x)
15. else:
16.     return BinarySearch(A, mid + 1, high, x)
17. end if
```

**Correctness.** This proof is less obvious than the earlier ones, so the notes give it explicitly, in two cases.

- **If $`x \notin A`$:** line 11 is never true, so line 12 never runs. While $`\text{high} \ge \text{low}`$, each recursive call strictly decreases $`\text{high} - \text{low}`$. Eventually $`\text{high} < \text{low}`$, line 7 is true, and the function correctly returns $`-1`$.
- **If $`x \in A`$:** the algorithm maintains the **invariant** $`A[\text{low}] \le x \le A[\text{high}]`$ (lines 13–16 always keep $`x`$ inside the range searched). Combined with the sorting, this means $`\text{high} < \text{low}`$ never happens, so line 8 never runs. Since $`\text{high} - \text{low}`$ decreases with every call, eventually $`A[\text{mid}] = x`$ (at the latest when $`\text{low} = \text{high}`$), and line 12 returns a correct index.

**Running time.** Each call does constant work $`c`$ and recurses on at most half the range. For $`n = 1`$, $`T(1) = c'`$. For $`n > 1`$:
```math
T(n) \le T\!\left(\left\lceil \frac{n-1}{2} \right\rceil\right) + c \le T\!\left(\frac n2\right) + c,
```
since $`\lceil (n-1)/2 \rceil \le n/2`$. Big O lets us be slightly loose with floors and ceilings. Unrolling:
```math
T(n) \le T\!\left(\frac n2\right) + c \le T\!\left(\frac n4\right) + 2c \le T\!\left(\frac n8\right) + 3c \le \dots \le T\!\left(\frac{n}{2^i}\right) + ic.
```

The range reaches size 1 when $`n / 2^i = 1`$, that is, after $`i = \log_2 n`$ halvings:
```math
T(n) \le T(1) + c\log_2 n = c' + c\log_2 n = O(\log n).
```

**Binary search is exponentially faster than linear search**: $`\log_2 n`$ versus $`n`$. For $`n = 10^6`$ that's about 20 steps instead of a million. The price is that the input must already be **sorted**, and sorting costs $`\Theta(n \log n)`$ (P04L12). Sorting once pays off when many searches follow.

**Optimality.** Binary search is optimal among comparison-based search algorithms. The notes sketch an **information-theoretic** argument: the algorithm must identify one index out of $`n`$ possibilities, which takes $`\log_2 n`$ bits of information, and each comparison provides at most about one bit. So $`\Omega(\log n)`$ comparisons are needed.

> **Complement: the decision-tree view.** Any comparison-based search can be drawn as a tree, where each internal node is a comparison and each leaf is an answer. The tree needs at least $`n`$ leaves (one per possible index), and a binary tree with $`n`$ leaves has height at least $`\log_2 n`$. The height is the worst-case number of comparisons. (With three-way comparisons, $`<`$, $`=`$, $`>`$, the bound becomes $`\log_3 n`$, which is still $`\Omega(\log n)`$.) The same argument gives the $`\Omega(n \log n)`$ lower bound for sorting in P04L12.

---

## 8. Reference: tools for analyzing running time

### What this section is for

The notes analyze each algorithm by hand. In practice, almost every analysis comes down to **two translations**:

1. **A loop becomes a sum.** The number of times the innermost step runs is a sum over the loop variables. For PrefixSum, line 7 runs $`i`$ times for each $`i`$, so the total is $`\sum_{i=1}^{n} i`$.
2. **A recursive algorithm becomes a recurrence.** Its running time is an equation in terms of itself on smaller inputs. For binary search, $`T(n) = T(n/2) + c`$.

Once the translation is done, what's left is to find the **closed form** (the order of growth) of the sum or recurrence. The same handful of sums and recurrences come up again and again in this course. This section collects them, with an explanation of each, so you can **recognize** them instead of re-deriving them every time. It's a reference to come back to when analyzing new algorithms in later lessons, not new theory.

It has three parts, each matching one step of an analysis:

| Part | Use it when | It answers |
|---|---|---|
| 8.1 Summations | You've written the cost of a loop as a sum | "What is this sum in closed form?" |
| 8.2 Loop patterns | You're looking at loop code and want the cost directly | "How many times does this loop structure run?" |
| 8.3 Recurrences | You've written the cost of a recursive algorithm | "What does this recurrence grow like?" |

### 8.1 Summations: from loops to closed forms

| Sum | Closed form | Order | Where it appears |
|---|---|---|---|
| $`\sum_{i=1}^{n} 1`$ | $`n`$ | $`\Theta(n)`$ | Any single loop with constant work (MaxFind) |
| $`\sum_{i=1}^{n} i`$ | $`\frac{n(n+1)}{2}`$ | $`\Theta(n^2)`$ | Inner loop depends on outer index (PrefixSum) |
| $`\sum_{i=1}^{n} i^2`$ | $`\frac{n(n+1)(2n+1)}{6}`$ | $`\Theta(n^3)`$ | Three nested dependent loops |
| $`\sum_{i=0}^{k} 2^i`$ | $`2^{k+1} - 1`$ | $`\Theta(2^k)`$ | Number of nodes in a recursion tree that doubles at each level |
| $`\sum_{i=0}^{\infty} r^i`$, for $`0 < r < 1`$ | $`\frac{1}{1-r}`$ | $`\Theta(1)`$ | Work that shrinks by a constant factor each step |
| $`\sum_{i=1}^{n} \frac1i`$ (harmonic number $`H_n`$) | $`\approx \ln n`$ | $`\Theta(\log n)`$ | Average case of MaxFind |
| $`\sum_{i=1}^{n} \log i = \log n!`$ | $`\approx n\log n`$ | $`\Theta(n\log n)`$ | Lower bound for sorting (P04L12) |

**What the rows tell you:**

- **Arithmetic sum $`\sum i`$.** Pair the first and last terms: $`1 + n`$, then $`2 + (n-1)`$, and so on. There are $`n/2`$ pairs, each summing to $`n + 1`$, so the total is $`n(n+1)/2`$. The intuition: a loop whose inner part grows by one each time does about **half the work of a full square**, which is still quadratic.
- **Geometric sums.** When each term is a constant multiple of the previous one, the **largest term dominates**. If the terms double, the sum is about twice the last term: $`1 + 2 + \dots + 2^k < 2^{k+1}`$. If they halve, the sum is at most twice the first term: $`n + n/2 + n/4 + \dots \le 2n`$. So shrinking work adds up to only a constant multiple of the first step.
- **Harmonic sum.** It grows very slowly, like $`\ln n`$. It appears whenever step $`i`$ happens with probability $`1/i`$, as in the average number of updates in MaxFind.
- **$`\log n!`$.** Each of the $`n`$ terms is at most $`\log n`$, and half of them are at least $`\log(n/2)`$, so the sum is $`\Theta(n\log n)`$. It comes up in the sorting lower bound.

**Worked example.** How many times does the innermost line run?
```
for i = 1 to n:
    for j = 1 to i:
        for k = 1 to j:
            (constant work)
```
For fixed $`i`$ and $`j`$, the innermost loop runs $`j`$ times. So the total is $`\sum_{i=1}^{n} \sum_{j=1}^{i} j = \sum_{i=1}^{n} \frac{i(i+1)}{2}`$. That is about $`\frac12 \sum i^2 = \Theta(n^3)`$.

### 8.2 Loop patterns: reading the cost from the code

Most loops fall into a few shapes. What matters is **how the loop variable changes**:

- If it moves by a **constant amount** (i ← i + 1), the loop runs about $`n`$ times.
- If it's **multiplied or divided by a constant** (i ← 2i, or j ← j / 2), it runs about $`\log n`$ times, because it takes $`\log_2 n`$ doublings to get from 1 to $`n`$.

For nested loops:

- If the inner loop's range **doesn't depend** on the outer variable, **multiply** the iteration counts.
- If it **does depend** on it, **add up** the inner counts with a sum from 8.1.

| Pattern | Iterations | Order | Example |
|---|---|---|---|
| `for i = 1 to n` | $`n`$ | $`\Theta(n)`$ | MaxFind, PrefixSumFast |
| `for i = 1 to n:` `for j = 1 to n` | $`n \cdot n`$ | $`\Theta(n^2)`$ | Comparing all pairs of records |
| `for i = 1 to n:` `for j = 1 to i` | $`\sum i = \frac{n(n+1)}{2}`$ | $`\Theta(n^2)`$ | PrefixSum |
| `for i = 1 to n:` `for j = 1 to m` | $`n \cdot m`$ | $`\Theta(nm)`$ | Filling the edit-distance table (P02L08) |
| `while n > 1: n ← n / 2` | $`\log_2 n`$ | $`\Theta(\log n)`$ | Binary search, as a loop |
| `for i = 1 to n:` with a halving loop inside | $`n \cdot \log_2 n`$ | $`\Theta(n\log n)`$ | Self-check question 11 |

**Worked example.**
```
i ← 1
while i < n:
    for j = 1 to n:
        (constant work)
    i ← 2 · i
```
The outer loop doubles $`i`$, so it runs about $`\log_2 n`$ times. The inner loop's range doesn't depend on $`i`$, so it always runs $`n`$ times. Multiply: $`\Theta(n \log n)`$.

### 8.3 Recurrences: from recursive algorithms to running times

For a recursive algorithm, look at three things:

1. **How many** recursive calls each call makes.
2. **How much smaller** the input gets: reduced by a constant ($`n - 1`$), or divided by a constant ($`n/2`$).
3. **How much extra work** each call does besides the recursive calls: constant, or proportional to $`n`$.

These three answers determine the growth:

| Recurrence | Calls | Shrinks by | Extra work | Solution | Example |
|---|---|---|---|---|---|
| $`T(n) = T(n-1) + c`$ | 1 | $`-1`$ | constant | $`\Theta(n)`$ | Factorial |
| $`T(n) = T(n-1) + cn`$ | 1 | $`-1`$ | linear | $`\Theta(n^2)`$ | Recursive selection sort: find the maximum of $`n`$ elements, then sort the remaining $`n - 1`$ |
| $`T(n) = T(n/2) + c`$ | 1 | $`\div 2`$ | constant | $`\Theta(\log n)`$ | Binary search |
| $`T(n) = 2T(n/2) + cn`$ | 2 | $`\div 2`$ | linear | $`\Theta(n\log n)`$ | Mergesort (P04L12) |
| $`T(n) = T(n-1) + T(n-2) + c`$ | 2 | $`-1`$, $`-2`$ | constant | $`\Theta(\varphi^n)`$ | Naive Fibonacci |
| $`T(n) = 2T(n-1) + c`$ | 2 | $`-1`$ | constant | $`\Theta(2^n)`$ | Naive edit distance, worst case (P02L08) |

**Where each solution comes from**, by unrolling as in Section 7:

- **$`T(n-1) + c`$:** a chain of $`n`$ calls, each costing $`c`$, so $`cn`$.
- **$`T(n-1) + cn`$:** the calls cost $`cn + c(n-1) + \dots + c`$, the arithmetic sum from 8.1, so $`\Theta(n^2)`$.
- **$`T(n/2) + c`$:** the input halves $`\log_2 n`$ times before reaching size 1, at cost $`c`$ each, so $`c\log_2 n`$.
- **$`2T(n/2) + cn`$:** draw the **recursion tree**. Level 0 has one call doing $`cn`$ work; level 1 has two calls on $`n/2`$, doing $`cn`$ in total; level 2 has four calls on $`n/4`$, again $`cn`$ in total. Every level costs $`cn`$, and there are $`\log_2 n`$ levels, so $`\Theta(n\log n)`$.
- **$`2T(n-1) + c`$:** the number of calls doubles at every level, and there are $`n`$ levels, so the total is the geometric sum $`1 + 2 + 4 + \dots + 2^n = \Theta(2^n)`$.

**The rule of thumb to remember:**
- One call that **subtracts** a constant gives **polynomial** time.
- **Two or more** calls that subtract a constant give **exponential** time, because the recursion tree branches without the input shrinking much. This is the situation dynamic programming fixes (P02L08).
- **Dividing** the input gives **logarithmic** factors.

**Worked example.** A recursive algorithm splits its input into two halves, recurses on **only one** of them, and does linear work to decide which half: $`T(n) = T(n/2) + cn`$. Unrolling gives $`cn + cn/2 + cn/4 + \dots \le 2cn`$, the halving geometric sum from 8.1. So $`T(n) = \Theta(n)`$. Even though it recurses $`\log n`$ times, the first call's work dominates.

---

## Glossary

| Term | Meaning |
|---|---|
| Algorithm | Finite sequence of unambiguous instructions that solves a problem for every instance |
| Instance | One specific input of a problem |
| Pseudocode | Language-independent description of an algorithm |
| Loop invariant | A property true at the end of every iteration; proved by initialization, maintenance, termination |
| RAM model | Cost model where each elementary operation takes one step |
| Worst / best / average case | Maximum / minimum / expected running time over inputs of size $`n`$ |
| $`O(g)`$ | Asymptotic upper bound: $`T(n) \le c\,g(n)`$ for $`n \ge n_0`$ |
| $`\Omega(g)`$ | Asymptotic lower bound: $`T(n) \ge c\,g(n)`$ for $`n \ge n_0`$ |
| $`\Theta(g)`$ | Tight bound: both $`O(g)`$ and $`\Omega(g)`$ |
| Asymptotically optimal | An algorithm whose upper bound matches the problem's lower bound |
| Gap | Difference between the best known algorithm and the best known lower bound |
| Prefix sum | $`S[i] = A[1] + \dots + A[i]`$ |
| Recursion | A function calling itself on a smaller input |
| Base case | The input on which a recursive function returns without recursing |
| Recurrence relation | An equation expressing $`T(n)`$ in terms of $`T`$ on smaller inputs |
| Unrolling | Repeatedly substituting a recurrence into itself to find a pattern |
| Substitution method | Proving a guessed solution of a recurrence by induction |
| Memoization | Storing results of recursive calls to avoid recomputation |

---

## Key takeaways

1. Evaluate algorithms in three steps: **correctness → efficiency → optimality**.
2. **Loop invariants** (initialization, maintenance, termination) are the standard proof of correctness for loops.
3. Count **elementary steps** as a function of **input size**, by default in the **worst case**.
4. **O** is an upper bound, **Ω** a lower bound, **Θ** both. Constants and lower-order terms are ignored, because they depend on the description, not on the algorithm.
5. An algorithm is **optimal** when its upper bound meets the problem's lower bound, as for MaxFind and PrefixSumFast. A **gap** means the analysis, the algorithm, or the lower bound can be improved.
6. Recursive algorithms are analyzed with **recurrences**, solved by unrolling and then proved by induction.
7. **Two recursive calls that reduce $`n`$ by a constant** give exponential time (Fibonacci). **Halving** gives logarithmic time (binary search). **Avoiding recomputation** is the key idea of dynamic programming.

---

## Self-check questions

1. What are the three parts of a loop-invariant proof? Apply them to MaxFind.
2. Why does the notes' `while` version of MaxFind give $`4n - 1`$ steps instead of $`3n - 1`$, and why doesn't it matter?
3. $`T(n) = 4n^2 + 100\,n\log_2 n + 7`$. Give the tight Θ bound, and find explicit $`c`$ and $`n_0`$ proving the O part.
4. True or false, with a reason: (a) $`3n + 5 = O(n^2)`$; (b) $`n^2 = \Omega(n)`$; (c) $`2^{n+1} = O(2^n)`$; (d) $`2^{2n} = O(2^n)`$.
5. Why is MaxFind optimal? What general lower-bound argument does this use?
6. The direct PrefixSum takes $`\Theta(n^2)`$, and the lower bound is $`\Omega(n)`$. Which of the three gap possibilities holds, and how is the gap closed?
7. Write the recurrence for Factorial, solve it by unrolling, and prove the result by induction.
8. Why is the naive Fibonacci recursion exponential, while Factorial is linear, even though both reduce $`n`$ by a constant?
9. State the invariant used to prove binary search correct when $`x \in A`$.
10. Binary search on $`10^9`$ sorted elements: roughly how many comparisons are needed in the worst case?
11. What is the running time of this code?
    ```
    for i = 1 to n:
        j ← n
        while j > 1:
            j ← j / 2
    ```

---

## Answers

1. **Initialization:** before the loop, `max = A[1]`, the maximum of $`A[1..1]`$. **Maintenance:** if `max` is the maximum of $`A[1..i']`$, then after iteration $`i'+1`$ it's the maximum of $`A[1..i'+1]`$, whether or not line 7 runs. **Termination:** after $`i = n`$, `max` is the maximum of the whole array.
2. The `while` loop adds an explicit counter initialization and an increment per iteration, so each iteration costs 4 steps instead of 3. It doesn't matter because both counts grow linearly: constants depend on how the algorithm is written, not on the algorithm itself. Both are $`\Theta(n)`$.
3. **$`\Theta(n^2)`$.** For O: $`n\log_2 n \le n^2`$ for $`n \ge 1`$ (since $`\log_2 n \le n`$), and $`7 \le n^2`$ for $`n \ge 3`$. So for $`n \ge 3`$, $`T(n) \le 4n^2 + 100n^2 + n^2 = 105n^2`$, giving $`c = 105`$, $`n_0 = 3`$. For Ω: $`T(n) \ge 4n^2`$ for all $`n \ge 1`$.
4. (a) **True**: $`3n + 5 \le 8n \le 8n^2`$ for $`n \ge 1`$ (a loose upper bound). (b) **True**: $`n^2 \ge n`$ for $`n \ge 1`$. (c) **True**: $`2^{n+1} = 2 \cdot 2^n`$, a constant factor. (d) **False**: $`2^{2n} = 4^n`$, and $`4^n / 2^n = 2^n`$ grows without bound, so no constant $`c`$ works.
5. Every correct algorithm must read every element. Otherwise, the unread element could be the maximum. So the problem is $`\Omega(n)`$, which matches MaxFind's $`O(n)`$. The argument is "**the algorithm must read the whole input**."
6. Possibility 2: **a faster algorithm exists**. (The direct algorithm's $`\Theta(n^2)`$ analysis is tight, so possibility 1 doesn't apply.) PrefixSumFast uses $`S[i] = S[i-1] + A[i]`$ and runs in $`\Theta(n)`$, matching the lower bound.
7. $`T(0) = 2`$; $`T(n) = T(n-1) + 3`$. Unrolling: $`T(n) = T(n-i) + 3i = T(0) + 3n = 3n + 2`$. Induction: $`T(0) = 2`$ ✓, and if $`T(n-1) = 3(n-1) + 2`$, then $`T(n) = 3(n-1) + 2 + 3 = 3n + 2`$ ✓. So $`\Theta(n)`$.
8. Factorial makes **one** recursive call, so the recursion is a chain of $`n`$ calls. Fibonacci makes **two**, each reducing $`n`$ by only 1 or 2, so the recursion tree branches and roughly doubles every two levels. It recomputes the same values many times, giving $`\Omega(2^{n/2})`$.
9. $`A[\text{low}] \le x \le A[\text{high}]`$: $`x`$ always stays inside the range being searched.
10. About $`\log_2 10^9 \approx 30`$ comparisons.
11. The outer loop runs $`n`$ times. The inner loop halves $`j`$ from $`n`$ down to 1, which takes about $`\log_2 n`$ iterations. Total: **$`\Theta(n\log n)`$**.

---

## Connections to later lessons

| Topic in this lesson | Developed in |
|---|---|
| Polynomial versus exponential time | P01L04 (P versus NP, NP-completeness) |
| Exponential recursion and recomputation | P02L08 (dynamic programming, edit distance) |
| $`\Theta(nm)`$ nested loops | P02L08 (edit-distance DP table) |
| Why list operations can cost $`\Theta(n)`$ | P03L09a, Section 3 (Python types and memory) |
| Divide and conquer, $`\Theta(n\log n)`$, decision-tree lower bound | P04L12 (mergesort, quicksort) |
| Logarithmic-time operations | P04L13 (heaps) |
| Prefix sums for $`O(1)`$ cluster costs | P06L18 (1D k-means DP) |
