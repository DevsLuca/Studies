# P02L08 · Dynamic Programming: Theory and Python

**Part 2:** Distances and dynamic programming · **Lesson:** 08 of 23 · **Date:** October 15
**Readings:** Professor's notes (Anagnostopoulos, *Some Basic Computer-Science Concepts for Data Scientists*), Section 8.1 · Supplementary: CLRS 15, 24.1, 25.2; Aggarwal 3.4.2; LRU 3.5.5
**Previous:** P02L07, Edit distance · **Next:** P03L09a, Data representation
**Related lessons:** P01L03 (recursion, Fibonacci) · P02L07 (edit distance, LCS) · P06L18 (1D k-means) · P07L22–P07L23 (shortest paths)

## Contents

1. Fibonacci
2. Climbing Stairs
3. Coin Change
4. 0/1 Knapsack
5. Longest Increasing Subsequence (LIS)
6. Longest Common Subsequence (LCS)
7. Edit Distance
8. Matrix Chain Multiplication
9. Bellman–Ford
10. Floyd–Warshall
11. 1D k-means

## 0. Foundations of dynamic programming

### 0.1 The idea

**Dynamic programming** (DP) is a technique for solving problems whose solutions can be assembled from solutions to smaller instances of the same problem. Its defining feature is that each smaller instance, a **subproblem**, is solved **once**, and its answer is stored and reused. Storing answers in a table is where the method gets its efficiency.

The name is historical. Richard Bellman coined it in the 1950s, and "programming" meant planning, as in "linear programming." It has nothing to do with writing code.

### 0.2 When DP applies

A problem is a good candidate for DP when it has two properties.

**1. Optimal substructure.** An optimal solution to the problem contains optimal solutions to its subproblems. For edit distance: if the cheapest way to turn $`S`$ into $`T`$ ends by deleting the last character of $`S`$, then the operations before it must be a cheapest way to turn $`S`$ without that character into $`T`$. If they weren't, we could replace them with cheaper ones and get a cheaper overall solution, which contradicts optimality.

This replacement argument is called **cut-and-paste**, and it's the standard way to prove optimal substructure. We use it throughout the notebook.

**2. Overlapping subproblems.** A direct recursion would solve the same subproblems many times. This is exactly why the notes' naive `Fibonacci` and `EditDistanceRecursive` take exponential time (Notes 5.5 and 8.1). DP removes the repetition, so the cost depends on the number of *distinct* subproblems rather than the number of recursive calls.

If a problem has optimal substructure but no overlapping subproblems, plain **divide and conquer** is enough. Mergesort is an example: its two halves never share work.

### 0.3 Two implementation styles

| | **Top-down (memoization)** | **Bottom-up (tabulation)** |
|---|---|---|
| Method | Write the recursion; before computing a subproblem, check a cache | Fill a table starting from the base cases, in an order that respects dependencies |
| Advantages | Stays close to the recurrence; only computes subproblems actually needed | No recursion overhead or depth limits; easy to reduce memory |
| Drawbacks | Recursion depth (Python's default limit is about 1,000 calls) | Requires an explicit fill order; may compute unneeded entries |

Both styles have the same asymptotic running time. Exams and textbooks usually present the bottom-up table, as the notes do for edit distance.

### 0.4 A design recipe

1. **Define the subproblem precisely, in words.** For example: "$`D[i][j]`$ is the edit distance between the first $`i`$ characters of $`S`$ and the first $`j`$ characters of $`T`$." Most DP mistakes come from a vague subproblem definition.
2. **Derive the recurrence** by asking what the **last decision** of an optimal solution could be, and taking the best over all possibilities.
3. **State the base cases**: the smallest subproblems, whose answers are immediate.
4. **Choose a fill order** in which every entry's dependencies are computed before the entry itself.
5. **Locate the answer** in the table, and **reconstruct** the actual solution if needed, by recording choices or tracing back.

### 0.5 Proving a DP correct

Correctness is proved by **induction over the fill order**. Assume every entry computed earlier holds its correct value. Then show the recurrence produces the correct value for the current entry. That requires two things:

- the cases in the recurrence **cover every possible last decision** (exhaustive), and
- each case is **computed correctly** from smaller entries, which is where optimal substructure comes in.

### 0.6 Complexity

```math
\text{running time} = (\text{number of distinct subproblems}) \times (\text{time to compute one from its dependencies})
```

Space is the size of the table, which can often be reduced by keeping only the rows or columns still needed.

### 0.7 The graph view

Every DP defines a **directed acyclic graph** (DAG): one node per subproblem, and an edge from each subproblem to every subproblem that uses it. The fill order is a **topological order** of this DAG. Many DPs are literally shortest- or longest-path computations on it. LIS (Section 5) is a longest path, and Bellman–Ford and Floyd–Warshall (Sections 9–10) apply the same principle to shortest paths in general graphs, where cycles must be handled with care.

```python
# Shared imports
from functools import lru_cache
import math
import pandas as pd

def show_table(table, row_labels, col_labels):
    # Display a DP table as a DataFrame for easy reading
    return pd.DataFrame(table, index=row_labels, columns=col_labels)
```

---
## 1. Fibonacci

### Problem

Compute the $`n`$-th Fibonacci number, defined by
```math
F_0 = 0, \qquad F_1 = 1, \qquad F_n = F_{n-1} + F_{n-2} \ \ (n \ge 2).
```

The sequence begins 0, 1, 1, 2, 3, 5, 8, 13, 21, 34, 55, …

### Why the direct recursion is exponential

Translating the definition directly into a recursive function (the notes' `Fibonacci`, Figure 11) gives a running time satisfying
```math
T(n) = T(n-1) + T(n-2) + c, \qquad T(0), T(1) = O(1).
```

Since $`T`$ is increasing, $`T(n-1) \ge T(n-2)`$, so
```math
T(n) \ge 2\,T(n-2) \ge 4\,T(n-4) \ge \dots \ge 2^{k}\,T(n - 2k),
```
and taking $`k = n/2`$ gives $`T(n) = \Omega(2^{n/2})`$. This is the notes' argument. The true growth rate is $`\Theta(\varphi^n)`$, with $`\varphi = (1+\sqrt5)/2 \approx 1.618`$ the golden ratio.

In fact, the number of calls is exactly $`2F_{n+1} - 1`$. For $`n = 25`$ that's 242,785 calls to compute one number, as the code below confirms.

**The cause is overlapping subproblems.** Draw the recursion tree for $`F_6`$: $`F_4`$ is computed twice, $`F_3`$ three times, and $`F_2`$ five times. The multiplicities are themselves Fibonacci numbers, so the duplicated work grows exponentially.

### The DP solution

- **Subproblem:** $`F_i`$, for $`i = 0, 1, \dots, n`$. There are $`n + 1`$ distinct subproblems.
- **Recurrence:** $`F_i = F_{i-1} + F_{i-2}`$.
- **Base cases:** $`F_0 = 0`$, $`F_1 = 1`$.
- **Fill order:** increasing $`i`$, since each entry depends only on the two before it.

**Memoization (top-down).** Keep the recursion, but store each $`F_i`$ the first time it's computed. Each subproblem is then computed once, and every later request is a table lookup, so the time is $`O(n)`$.

**Tabulation (bottom-up).** Fill $`F_0, F_1, \dots, F_n`$ in order. Since $`F_i`$ needs only the previous two values, only two variables are required. That gives $`O(n)`$ time and $`O(1)`$ space, which is exactly the notes' `FibonacciIterative` (Figure 12).

### Worked example

| $`i`$ | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| $`F_i`$ | 0 | 1 | 1 | 2 | 3 | 5 | 8 | 13 |

Each entry is the sum of the two to its left, computed once.

### Complexity

| Method | Time | Space |
|---|---|---|
| Naive recursion | $`\Theta(\varphi^n)`$ | $`O(n)`$ for the call stack |
| Memoization | $`O(n)`$ | $`O(n)`$ |
| Bottom-up, two variables | $`O(n)`$ | $`O(1)`$ |

**Caveat** (the same as the notes' footnote on factorial): $`F_n`$ has about $`0.694\,n`$ bits, so for very large $`n`$ each addition is no longer constant time. In the usual model we treat arithmetic as $`O(1)`$.

### Why this problem matters

Fibonacci has no optimization in it, but it isolates the mechanism that makes DP work: replacing an exponential recursion tree with a linear chain of subproblems.

```python
# Naive recursion, with a counter to show the explosion
calls = 0
def fib_naive(n):
    global calls
    calls += 1
    if n <= 1:
        return n
    return fib_naive(n - 1) + fib_naive(n - 2)

# Top-down: memoization with a dictionary
def fib_memo(n, memo=None):
    if memo is None:
        memo = {}
    if n <= 1:
        return n
    if n not in memo:
        memo[n] = fib_memo(n - 1, memo) + fib_memo(n - 2, memo)
    return memo[n]

# Bottom-up: O(n) time, O(1) space (the notes' FibonacciIterative)
def fib_iter(n):
    if n <= 1:
        return n
    prev, curr = 0, 1
    for _ in range(2, n + 1):
        prev, curr = curr, prev + curr
    return curr

for n in [10, 20, 25]:
    calls = 0
    value = fib_naive(n)
    print(f"n={n:>2}: F_n={value:>6}, naive calls={calls:>7,}")

assert fib_memo(50) == fib_iter(50) == 12586269025
print("\nF_50 =", fib_iter(50), "(memo and iterative agree)")
```

**Output:**

```text
n=10: F_n=    55, naive calls=    177
n=20: F_n=  6765, naive calls= 21,891
n=25: F_n= 75025, naive calls=242,785

F_50 = 12586269025 (memo and iterative agree)
```

---
## 2. Climbing Stairs

### Problem

A staircase has $`n`$ steps. Each move climbs either 1 or 2 steps. Count the number of distinct **sequences of moves** that reach exactly step $`n`$.

For $`n = 4`$ there are five: 1+1+1+1, 1+1+2, 1+2+1, 2+1+1, 2+2.

### Deriving the recurrence

- **Subproblem:** $`W(i)`$ = the number of move sequences that reach step $`i`$ exactly.
- **Classify by the last move.** Every sequence reaching step $`i`$ ends with either a 1-step move from step $`i-1`$ or a 2-step move from step $`i-2`$. These two cases are:
  - **disjoint**, because a sequence has only one last move, and
  - **exhaustive**, because no other last move is possible.

  Removing the last move gives a one-to-one correspondence between the sequences in each case and the sequences reaching $`i-1`$ (or $`i-2`$). So
```math
W(i) = W(i-1) + W(i-2).
```
- **Base cases:** $`W(0) = 1`$ and $`W(1) = 1`$.

**Why $`W(0) = 1`$?** There is exactly one way to "reach" the starting position: the empty sequence of moves. This isn't a convention chosen to make the formula work. It follows from the definition, and it makes $`W(2) = W(1) + W(0) = 2`$ come out right (1+1 and 2). Getting base cases from the definition, rather than guessing them, is a habit worth building.

### Connection to Fibonacci

The recurrence is Fibonacci's, shifted by one: $`W(n) = F_{n+1}`$. For $`n = 4`$, $`F_5 = 5`$, matching the five sequences above.

### Generalization

If the allowed step sizes form a set $`K`$, the same last-move argument gives
```math
W(i) = \sum_{k \in K,\ k \le i} W(i - k), \qquad W(0) = 1,
```
which runs in $`O(n\,|K|)`$ time.

### Complexity

$`O(n)`$ time. Space is $`O(n)`$ with a table, or $`O(\max K)`$ keeping only the last few values.

### Order matters here: contrast with coin change

Climbing stairs counts **ordered sequences**: 1+2 and 2+1 are different. Section 3b counts **combinations**, where 1+2 and 2+1 are the same. The recurrences look almost identical, and the difference lies entirely in the order of the loops. This is a common source of errors.

```python
def climb_stairs(n, steps=(1, 2)):
    W = [0] * (n + 1)
    W[0] = 1
    for i in range(1, n + 1):
        W[i] = sum(W[i - k] for k in steps if k <= i)
    return W[n]

for n in range(1, 8):
    print(f"n={n}: {climb_stairs(n)} ways  (F_{n+1} = {fib_iter(n + 1)})")

print("\nWith steps {1,2,3}, n=5:", climb_stairs(5, steps=(1, 2, 3)))
assert all(climb_stairs(n) == fib_iter(n + 1) for n in range(1, 30))
```

**Output:**

```text
n=1: 1 ways  (F_2 = 1)
n=2: 2 ways  (F_3 = 2)
n=3: 3 ways  (F_4 = 3)
n=4: 5 ways  (F_5 = 5)
n=5: 8 ways  (F_6 = 8)
n=6: 13 ways  (F_7 = 13)
n=7: 21 ways  (F_8 = 21)

With steps {1,2,3}, n=5: 13
```

---
## 3. Coin Change

### Problem

Given coin denominations $`c_1, \dots, c_k`$ (positive integers, with an **unlimited supply** of each) and a target amount $`A`$, two classic questions arise:

- **(a)** What is the **minimum number of coins** whose values sum to exactly $`A`$?
- **(b)** In **how many ways** can $`A`$ be formed, counting combinations (multisets) rather than ordered sequences?

### 3a. Minimum number of coins

**Subproblem.** $`C(a)`$ = the minimum number of coins summing to exactly $`a`$, for $`0 \le a \le A`$. If no combination works, $`C(a) = \infty`$.

**Optimal substructure (cut-and-paste).** Take an optimal solution for amount $`a`$, and let $`c`$ be any coin in it. Removing $`c`$ leaves coins summing to $`a - c`$. That remainder must be optimal for $`a - c`$: if a smaller set formed $`a - c`$, adding $`c`$ back would form $`a`$ with fewer coins, contradicting optimality.

**Recurrence (classify by the last coin used).**
```math
C(a) = 1 + \min_{j\,:\,c_j \le a} C(a - c_j), \qquad C(0) = 0.
```
(If no coin fits, the minimum over an empty set is $`\infty`$.)

**Fill order:** $`a = 1, 2, \dots, A`$.

**Reconstruction:** record which coin achieved the minimum at each amount, then walk back from $`A`$.

**Worked example:** coins $`\lbrace 1, 3, 4\rbrace`$, $`A = 6`$.

| $`a`$ | 0 | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|---|
| $`C(a)`$ | 0 | 1 | 2 | 1 | 1 | 2 | 2 |
| last coin | – | 1 | 1 | 3 | 4 | 4 | 3 |

For example, $`C(6) = 1 + \min\lbrace C(5), C(3), C(2)\rbrace  = 1 + \min\lbrace 2, 1, 2\rbrace  = 2`$, using coin 3 and leading back to $`C(3)`$, so the answer is 3 + 3.

**Why greedy fails.** Always taking the largest coin that fits picks 4, then 1, then 1, for 3 coins. DP finds 3 + 3, with 2. Greedy is optimal only for special **canonical** coin systems (most real currencies, including the euro, are canonical). DP is correct for every system, because it considers every possible last coin.

### 3b. Number of ways (combinations)

**Subproblem.** $`N_j(a)`$ = the number of ways to form $`a`$ using only the first $`j`$ coin types.

**Recurrence (classify by whether coin type $`j`$ is used at all).**
```math
N_j(a) = N_{j-1}(a) + N_j(a - c_j), \qquad N_j(0) = 1, \quad N_0(a) = 0 \text{ for } a > 0.
```

- The first term counts combinations that use no coin of type $`j`$.
- The second counts those that use at least one: remove one coin $`c_j`$, and any number of $`c_j`$ coins may remain, so the index stays $`j`$.

Because each coin type is considered in a fixed order, every multiset is counted exactly once.

**Collapsing to one dimension.** Process coin types in the outer loop, and inside it update $`N(a) \mathrel{+}= N(a - c_j)`$ for increasing $`a`$. That's the code below. If the loops are swapped (amounts outside, coins inside), the recurrence becomes the climbing-stairs one and counts **ordered sequences** instead.

**Worked example:** coins $`\lbrace 1, 2, 5\rbrace`$, $`A = 5`$. The array $`N(0..5)`$ after each coin type:

| after coin | $`N(0)`$ | $`N(1)`$ | $`N(2)`$ | $`N(3)`$ | $`N(4)`$ | $`N(5)`$ |
|---|---|---|---|---|---|---|
| 1 | 1 | 1 | 1 | 1 | 1 | 1 |
| 2 | 1 | 1 | 2 | 2 | 3 | 3 |
| 5 | 1 | 1 | 2 | 2 | 3 | **4** |

The four ways: 5; 2+2+1; 2+1+1+1; 1+1+1+1+1.

### Complexity

Both variants take $`O(A \cdot k)`$ time and $`O(A)`$ space.

### Pseudo-polynomial time

$`O(Ak)`$ looks polynomial, but the input contains $`A`$ as a **number**, written with only about $`\log_2 A`$ bits. As a function of the input's length, $`A = 2^{\log_2 A}`$ is exponential. Algorithms that are polynomial in the *numeric values* of the input but not in its *bit length* are called **pseudo-polynomial**. They're efficient when the numbers are small. The same issue explains how knapsack can have a DP and still be NP-complete (Section 4).

```python
def min_coins(coins, A):
    INF = math.inf
    C = [0] + [INF] * A
    last = [None] * (A + 1)          # last coin used, for reconstruction
    for a in range(1, A + 1):
        for c in coins:
            if c <= a and C[a - c] + 1 < C[a]:
                C[a] = C[a - c] + 1
                last[a] = c
    if C[A] == INF:
        return None, []
    used, a = [], A                  # walk back through the 'last' choices
    while a > 0:
        used.append(last[a])
        a -= last[a]
    return C[A], used

def count_ways(coins, A):
    N = [1] + [0] * A
    for c in coins:                  # coins outside: counts combinations
        for a in range(c, A + 1):
            N[a] += N[a - c]
    return N[A]

def greedy_coins(coins, A):
    used = []
    for c in sorted(coins, reverse=True):
        while A >= c:
            used.append(c)
            A -= c
    return used if A == 0 else None

print("Coins {1,3,4}, amount 6")
print("  greedy :", greedy_coins([1, 3, 4], 6))
print("  DP     :", min_coins([1, 3, 4], 6))
print("\nWays to make 5 with {1,2,5}:", count_ways([1, 2, 5], 5))

assert min_coins([1, 3, 4], 6)[0] == 2
assert count_ways([1, 2, 5], 5) == 4      # 5, 2+2+1, 2+1+1+1, 1+1+1+1+1
assert min_coins([2], 3) == (None, [])
```

**Output:**

```text
Coins {1,3,4}, amount 6
  greedy : [4, 1, 1]
  DP     : (2, [3, 3])

Ways to make 5 with {1,2,5}: 4
```

---
## 4. 0/1 Knapsack

### Problem (Notes 6.1)

There are $`n`$ items, and item $`i`$ has a positive integer **weight** $`w_i`$ and a **value** $`v_i`$. The knapsack has capacity $`W`$. Choose a subset $`S \subseteq \lbrace 1, \dots, n\rbrace`$ that

```math
\text{maximizes } \sum_{i \in S} v_i \quad \text{subject to} \quad \sum_{i \in S} w_i \le W.
```

"0/1" means each item is either taken whole or not at all. That's what separates it from the **fractional** knapsack, where items can be split and a greedy choice by value per unit of weight is optimal. Greedy fails for 0/1 knapsack. In the example below, item 1 has the best value-to-weight ratio (6 per unit), but the optimal solution leaves it out.

### Subproblem

```math
K[i][w] = \text{the best value achievable using only items } 1, \dots, i \text{ with capacity } w,
```
for $`0 \le i \le n`$ and $`0 \le w \le W`$. Using **two indices** is essential. "Best value with items $`1..i`$" alone isn't enough, because whether item $`i`$ fits depends on how much capacity remains.

### Recurrence: classify by item $`i`$

An optimal solution for $`(i, w)`$ either excludes item $`i`$ or includes it.

- **Exclude** item $`i`$: the rest is an optimal solution for $`(i-1, w)`$, which has value $`K[i-1][w]`$.
- **Include** item $`i`$ (only possible if $`w_i \le w`$): the rest must be an optimal solution for $`(i-1, w - w_i)`$, by cut-and-paste. That gives value $`v_i + K[i-1][w - w_i]`$.

```math
K[i][w] = \begin{cases} K[i-1][w] & \text{if } w_i > w, \\ [4pt] \max\big(K[i-1][w],\ v_i + K[i-1][w - w_i]\big) & \text{if } w_i \le w. \end{cases}
```

**Base cases:** $`K[0][w] = 0`$ (no items) and $`K[i][0] = 0`$ (no capacity).
**Fill order:** row by row in increasing $`i`$; within a row, any order of $`w`$.
**Answer:** $`K[n][W]`$.

### Reconstruction

Start at $`(n, W)`$. If $`K[i][w] \ne K[i-1][w]`$, item $`i`$ was taken: record it and move to $`(i-1, w - w_i)`$. Otherwise move to $`(i-1, w)`$. Continue until $`i = 0`$.

### Worked example

Weights $`(10, 20, 30)`$, values $`(60, 100, 120)`$, $`W = 50`$.

| Subset | Weight | Value |
|---|---|---|
| {1, 2} | 30 | 160 |
| {1, 3} | 40 | 180 |
| **{2, 3}** | **50** | **220** |
| {1, 2, 3} | 60 | too heavy |

The DP finds 220 using items 2 and 3, skipping item 1 even though it has the highest value per unit of weight.

### Space optimization and a classic pitfall

Row $`i`$ depends only on row $`i-1`$, so a single array of size $`W + 1`$ is enough, **as long as $`w`$ runs from $`W`$ down to $`w_i`$**. Going downward, $`K[w - w_i]`$ still holds the previous row's value, so item $`i`$ is used at most once. Going *upward* would read values already updated in the current row, which lets the same item be taken repeatedly. That solves the **unbounded** knapsack, a different problem.

### Complexity

$`O(nW)`$ time. Space is $`O(nW)`$ with the full table, which reconstruction needs, or $`O(W)`$ for the value alone.

### Why this doesn't contradict NP-completeness

The notes list knapsack among the NP-complete problems, yet we just solved it in $`O(nW)`$. The resolution is the same as in coin change: $`W`$ is written with about $`\log_2 W`$ bits, so $`O(nW)`$ is **pseudo-polynomial**, exponential in the input's bit length. If the weights are, say, 60-bit numbers, the table would have about $`2^{60}`$ columns. No algorithm polynomial in $`n`$ and $`\log W`$ is known, and finding one would prove P = NP.

```python
def knapsack(weights, values, W):
    n = len(weights)
    K = [[0] * (W + 1) for _ in range(n + 1)]
    for i in range(1, n + 1):
        wi, vi = weights[i - 1], values[i - 1]
        for w in range(W + 1):
            K[i][w] = K[i - 1][w]                       # skip item i
            if wi <= w:
                K[i][w] = max(K[i][w], vi + K[i - 1][w - wi])   # take item i
    chosen, w = [], W                                    # trace back
    for i in range(n, 0, -1):
        if K[i][w] != K[i - 1][w]:
            chosen.append(i)
            w -= weights[i - 1]
    return K[n][W], sorted(chosen)

def knapsack_1d(weights, values, W):
    # Same answer with O(W) memory: iterate w downward so each item is used once
    K = [0] * (W + 1)
    for wi, vi in zip(weights, values):
        for w in range(W, wi - 1, -1):
            K[w] = max(K[w], vi + K[w - wi])
    return K[W]

weights, values, W = [10, 20, 30], [60, 100, 120], 50
best, items = knapsack(weights, values, W)
print(f"Best value: {best}, items chosen (1-indexed): {items}")
assert best == knapsack_1d(weights, values, W) == 220
assert items == [2, 3]
```

**Output:**

```text
Best value: 220, items chosen (1-indexed): [2, 3]
```

---
## 5. Longest Increasing Subsequence (LIS)

### Problem

Given a sequence $`a_1, \dots, a_n`$, find the longest **subsequence** $`a_{i_1}, a_{i_2}, \dots, a_{i_\ell}`$ with $`i_1 < i_2 < \dots < i_\ell`$ and $`a_{i_1} < a_{i_2} < \dots < a_{i_\ell}`$.

A **subsequence** keeps the original order but may skip elements. A **substring** (or subarray) must be contiguous. That distinction matters again in Section 6.

Example: for $`[10, 9, 2, 5, 3, 7, 101, 18]`$, the LIS has length 4, for instance $`[2, 3, 7, 18]`$ or $`[2, 5, 7, 101]`$. The LIS isn't unique, but its length is.

### Choosing the subproblem

The natural first attempt, "the LIS of the first $`i`$ elements," doesn't give a recurrence. To decide whether $`a_i`$ can extend a subsequence, we need to know that subsequence's **last value**, and this definition loses it. The fix is to **fix where the subsequence ends**:

```math
L[i] = \text{the length of the longest increasing subsequence that ends exactly at position } i.
```

This is a general DP technique: if the recurrence needs information the subproblem doesn't carry, refine the subproblem until it does.

### Recurrence

An increasing subsequence ending at $`i`$ is either $`a_i`$ alone, or an increasing subsequence ending at some earlier position $`j`$ with $`a_j < a_i`$, extended by $`a_i`$. By cut-and-paste, the part ending at $`j`$ should be as long as possible:

```math
L[i] = 1 + \max\lbrace \, L[j] \;:\; j < i,\ a_j < a_i \,\rbrace , \qquad \text{with } \max\emptyset = 0.
```

**Answer:** $`\max_{1 \le i \le n} L[i]`$. The LIS can end anywhere, which is easy to forget.
**Reconstruction:** store the index $`j`$ that achieved the maximum (the predecessor), then follow predecessors back from the best end.

### Worked example

| $`i`$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| $`a_i`$ | 10 | 9 | 2 | 5 | 3 | 7 | 101 | 18 |
| $`L[i]`$ | 1 | 1 | 1 | 2 | 2 | 3 | 4 | 4 |

For instance, $`L[6]`$: the earlier values smaller than 7 are 2, 5, 3, with $`L = 1, 2, 2`$, so $`L[6] = 1 + 2 = 3`$.

**Complexity:** $`n`$ subproblems, each scanning up to $`n`$ predecessors: **$`O(n^2)`$** time and $`O(n)`$ space.

### Graph interpretation

Make a node per position and an edge $`j \to i`$ whenever $`j < i`$ and $`a_j < a_i`$. All edges point forward, so the graph is a **DAG**, and an increasing subsequence is exactly a path in it. **LIS is the longest path in this DAG**, and the recurrence above is the standard longest-path DP processed in topological order (left to right).

### The $`O(n \log n)`$ refinement

Maintain an array `tails`, where `tails[k]` is the **smallest possible last value** of an increasing subsequence of length $`k + 1`$ among the elements seen so far.

- **Invariant:** `tails` is strictly increasing. A subsequence of length $`k + 2`$ contains one of length $`k + 1`$ ending at a smaller value.
- **Update:** for each new element $`x`$, find the first position $`k`$ with `tails[k]` $`\ge x`$ by binary search (Notes 5.5). If no such $`k`$ exists, append $`x`$, since it extends the longest subsequence. Otherwise, set `tails[k] = x`, because $`x`$ is a smaller ending for length $`k + 1`$, which can only help later extensions.
- **Answer:** the final length of `tails`.

Trace on the example: [10] → [9] → [2] → [2, 5] → [2, 3] → [2, 3, 7] → [2, 3, 7, 101] → [2, 3, 7, 18]. The length is 4.

Note that `tails` is **not** in general an actual increasing subsequence of the input. It only records the best ending value for each length. With $`n`$ binary searches of $`O(\log n)`$ each, the total is **$`O(n \log n)`$**.

```python
from bisect import bisect_left

def lis_dp(a):
    n = len(a)
    L, prev = [1] * n, [-1] * n
    for i in range(n):
        for j in range(i):
            if a[j] < a[i] and L[j] + 1 > L[i]:
                L[i], prev[i] = L[j] + 1, j
    end = max(range(n), key=lambda i: L[i])   # reconstruct from the best end
    seq = []
    while end != -1:
        seq.append(a[end])
        end = prev[end]
    return len(seq), seq[::-1]

def lis_length_fast(a):
    tails = []
    for x in a:
        k = bisect_left(tails, x)     # binary search: O(log n)
        if k == len(tails):
            tails.append(x)
        else:
            tails[k] = x
    return len(tails)

a = [10, 9, 2, 5, 3, 7, 101, 18]
length, seq = lis_dp(a)
print(f"LIS length {length}: {seq}")
assert length == lis_length_fast(a) == 4
```

**Output:**

```text
LIS length 4: [2, 5, 7, 101]
```

---
## 6. Longest Common Subsequence (LCS)

### Problem (Aggarwal 3.4.2.2)

Given strings $`S = S[1..n]`$ and $`T = T[1..m]`$, find a longest string $`Z`$ that is a **subsequence of both**: its characters appear in $`S`$ and in $`T`$ in the same order, not necessarily contiguously.

Example: for $`S = \text{ABCBDAB}`$ and $`T = \text{BDCABA}`$, LCS = 4 (for instance BCBA or BDAB).

LCS measures how much two sequences have in common while allowing gaps. That's why Aggarwal presents it alongside edit distance as a **similarity measure for discrete sequences**.

### Notation

Following the notes, $`S^i = S[1] \cdots S[i]`$ is the prefix of length $`i`$, and $`S^0`$ is the empty string.

### Optimal substructure

Let $`Z`$ be an LCS of $`S^i`$ and $`T^j`$, with $`i, j \ge 1`$.

1. **If $`S[i] = T[j]`$:** some LCS ends with that character, and the rest is an LCS of $`S^{i-1}`$ and $`T^{j-1}`$. If an LCS didn't use the matching pair, we could append it (or swap it in for whatever matched last) without making the LCS shorter.
2. **If $`S[i] \ne T[j]`$:** the two last characters can't both be the final character of $`Z`$. So $`Z`$ is a common subsequence of $`S^{i-1}`$ and $`T^j`$, or of $`S^i`$ and $`T^{j-1}`$, and it's a longest one there.

### Recurrence

With $`L[i][j] = |\text{LCS}(S^i, T^j)|`$:

```math
L[i][j] = \begin{cases} 0 & \text{if } i = 0 \text{ or } j = 0, \\ [2pt] L[i-1][j-1] + 1 & \text{if } S[i] = T[j], \\ [2pt] \max\big(L[i-1][j],\ L[i][j-1]\big) & \text{if } S[i] \ne T[j]. \end{cases}
```

**Fill order:** row by row, left to right. Each cell needs the cell above, the cell to the left, and the cell diagonally up-left.
**Answer:** $`L[n][m]`$, in the bottom-right cell.

### Reconstruction

Start at $`(n, m)`$:
- if $`S[i] = T[j]`$, that character belongs to the LCS; move diagonally to $`(i-1, j-1)`$;
- otherwise, move to whichever of $`(i-1, j)`$ and $`(i, j-1)`$ holds the larger value (breaking ties consistently).

The characters come out in reverse order. Different tie-breaking rules can produce different, equally long LCSs.

### Complexity

$`(n+1)(m+1)`$ cells with $`O(1)`$ work each: **$`O(nm)`$** time and space. If only the length is needed, two rows are enough, so $`O(\min(n, m))`$ space. Reconstruction needs the full table, or a more advanced divide-and-conquer method (Hirschberg's algorithm).

### The link to edit distance

Under the **class definition** of edit distance (insertions and deletions only, Notes 8.1):

```math
\boxed{\ \text{ED}(S, T) = n + m - 2\,|\text{LCS}(S, T)|\ }
```

**Proof.** A sequence of insertions and deletions that turns $`S`$ into $`T`$ leaves some characters of $`S`$ untouched, and those characters, in order, form a common subsequence $`Z`$ of $`S`$ and $`T`$. Every other character of $`S`$ must be deleted ($`n - |Z|`$ deletions), and every character of $`T`$ not in $`Z`$ must be inserted ($`m - |Z|`$ insertions). So the cost is $`n + m - 2|Z|`$. Conversely, any common subsequence $`Z`$ gives a valid transformation with exactly this cost. Minimizing the cost is therefore the same as maximizing $`|Z|`$, which gives the identity.

Example: $`\text{ED}(\text{AMNESTY}, \text{HAMLET}) = 7 + 6 - 2 \cdot 4 = 5`$, matching the notes. Here the LCS has length 4, for example AMET.

```python
def lcs(S, T):
    n, m = len(S), len(T)
    L = [[0] * (m + 1) for _ in range(n + 1)]
    for i in range(1, n + 1):
        for j in range(1, m + 1):
            if S[i - 1] == T[j - 1]:
                L[i][j] = L[i - 1][j - 1] + 1
            else:
                L[i][j] = max(L[i - 1][j], L[i][j - 1])
    out, i, j = [], n, m                       # trace back
    while i > 0 and j > 0:
        if S[i - 1] == T[j - 1]:
            out.append(S[i - 1]); i -= 1; j -= 1
        elif L[i - 1][j] >= L[i][j - 1]:
            i -= 1
        else:
            j -= 1
    return L[n][m], "".join(reversed(out)), L

length, sub, L = lcs("ABCBDAB", "BDCABA")
print(f"LCS length {length}: '{sub}'")
assert length == 4

S, T = "ABCBDAB", "BDCABA"
show_table(L, ["∅"] + list(S), ["∅"] + list(T))
```

**Output:**

```text
LCS length 4: 'BCBA'
   ∅  B  D  C  A  B  A
∅  0  0  0  0  0  0  0
A  0  0  0  0  1  1  1
B  0  1  1  1  1  2  2
C  0  1  1  2  2  2  2
B  0  1  1  2  2  3  3
D  0  1  2  2  2  3  3
A  0  1  2  2  3  3  4
B  0  1  2  2  3  4  4
```

---
## 7. Edit Distance

This is the central DP topic of the course (Notes 8.1, LRU 3.5.5, Aggarwal 3.4.2.1).

### 7.1 Definition used in class

The **edit distance** $`\text{ED}(S, T)`$ is the minimum number of single-character **insertions** or **deletions**, at any position, needed to transform $`S`$ into $`T`$.

Examples from the notes:
- $`\text{ED}(\text{ALGORITHMS}, \text{LOGARITHM}) = 5`$: delete A, O, S and insert O, A in the right places. The trivial transformation (delete everything, then insert everything) costs 19. The edit distance is the **minimum** over all transformations, and several transformations may achieve it.
- $`\text{ED}(\text{AMNESTY}, \text{HAMLET}) = 5`$.

### 7.2 Edit distance is a metric

The notes state that edit distance satisfies the properties of a distance function (LRU 3.5.1). Each one has a short argument:

- **Non-negativity:** $`\text{ED}(S, T) \ge 0`$, since it counts operations.
- **Identity:** $`\text{ED}(S, T) = 0`$ exactly when $`S = T`$. Zero operations change nothing.
- **Symmetry:** $`\text{ED}(S, T) = \text{ED}(T, S)`$. Reverse the transformation: every insertion becomes a deletion and vice versa, and the count stays the same.
- **Triangle inequality:** $`\text{ED}(S, U) \le \text{ED}(S, T) + \text{ED}(T, U)`$. One way to get from $`S`$ to $`U`$ is to go through $`T`$.

This is why edit distance can be used wherever the course needs a distance, such as clustering strings (Aggarwal 1.4.5.2).

### 7.3 The recurrence

Let $`D[i][j] = \text{ED}(S^i, T^j)`$. Consider the **last characters** $`S[i]`$ and $`T[j]`$.

**Base cases.**
- $`D[i][0] = i`$: turning a string of length $`i`$ into the empty string takes $`i`$ deletions.
- $`D[0][j] = j`$: building a string of length $`j`$ from the empty string takes $`j`$ insertions.

**Case $`S[i] = T[j]`$: match them for free.**
```math
D[i][j] = D[i-1][j-1].
```
Matching is always safe, which follows from the LCS identity: when the last characters agree, $`|\text{LCS}(S^i, T^j)| = |\text{LCS}(S^{i-1}, T^{j-1})| + 1`$, so
```math
D[i][j] = i + j - 2\big(|\text{LCS}(S^{i-1}, T^{j-1})| + 1\big) = (i-1) + (j-1) - 2\,|\text{LCS}(S^{i-1}, T^{j-1})| = D[i-1][j-1].
```

**Case $`S[i] \ne T[j]`$: one of the two characters must be handled by an operation.**
- **Delete** $`S[i]`$, then transform $`S^{i-1}`$ into $`T^j`$. The cost is $`1 + D[i-1][j]`$.
- **Insert** $`T[j]`$ at the end, after transforming $`S^i`$ into $`T^{j-1}`$. The cost is $`1 + D[i][j-1]`$.

These two options are exhaustive. If $`S[i]`$ isn't deleted it must survive into $`T^j`$, and since it differs from $`T[j]`$, it can't be the last character, so $`T[j]`$ must be inserted. By cut-and-paste, the remaining work must be optimal. Hence

```math
D[i][j] = \begin{cases} i & \text{if } j = 0, \\ j & \text{if } i = 0, \\ D[i-1][j-1] & \text{if } i, j > 0 \text{ and } S[i] = T[j], \\ 1 + \min\big(D[i-1][j],\ D[i][j-1]\big) & \text{if } i, j > 0 \text{ and } S[i] \ne T[j]. \end{cases}
```

This is exactly Equation (1) in the notes.

### 7.4 Why the direct recursion is exponential

Implemented directly (the notes' `EditDistanceRecursive`, Figure 18), the mismatch case makes **two** recursive calls. With $`N = i + j`$, the worst case satisfies $`T(N) \ge 2\,T(N-1)`$. The recursion continues until one string is empty, which takes at least $`\min(n, m)`$ levels, so $`T = \Omega(2^{\min(n, m)})`$.

As with Fibonacci, the cause is overlapping subproblems: the same pairs of prefixes $`(S^a, T^b)`$ are reached along many different recursion paths. But there are only $`(n+1)(m+1)`$ distinct pairs.

### 7.5 The DP table (Notes, Figures 19–20)

Build a table with $`n + 1`$ rows (prefixes of $`S`$, from $`\emptyset`$ to $`S`$) and $`m + 1`$ columns (prefixes of $`T`$).

1. **Fill row 0 and column 0** with the prefix lengths: $`0, 1, 2, \dots`$
2. **Fill the rest top to bottom, left to right.** Cell $`(i, j)`$ needs only:
   - the **diagonal** cell $`(i-1, j-1)`$, if the characters match;
   - the cells **above** $`(i-1, j)`$ and **to the left** $`(i, j-1)`$, if they don't.

   Both are already filled in this order.
3. **Read the answer** in the bottom-right cell $`(n, m)`$.

Two cells from the notes' walkthrough:
- $`\text{ED}(\text{AMNE}, \text{HAMLE})`$: the last characters are E and E, a match, so we copy the diagonal: $`\text{ED}(\text{AMN}, \text{HAML}) = 3`$.
- $`\text{ED}(\text{AMNE}, \text{HAMLET})`$: the last characters are E and T, a mismatch, so $`1 + \min\lbrace \text{ED}(\text{AMNE}, \text{HAMLE}), \text{ED}(\text{AMN}, \text{HAMLET})\rbrace  = 1 + \min\lbrace 3, 5\rbrace  = 4`$.

**Recovering the operations.** Trace back from $`(n, m)`$. A diagonal move on a match means "keep this character." A move up means "delete $`S[i]`$." A move left means "insert $`T[j]`$."

### 7.6 Complexity

$`(n+1)(m+1)`$ cells with $`O(1)`$ work each: **$`O(nm)`$** time, compared with $`\Omega(2^{\min(n,m)})`$ for the recursion. That's the exponential-to-polynomial improvement the notes highlight. Space is $`O(nm)`$, or $`O(\min(n, m))`$ for the distance alone (two rows).

### 7.7 Aggarwal's general version: substitutions and weighted costs

Aggarwal (3.4.2.1) uses a more general definition, which the syllabus explicitly points out. It allows **substitution** (replacing one character with another) and assigns each operation its own cost: $`c_{\text{ins}}`$, $`c_{\text{del}}`$, and $`c_{\text{sub}}`$.

```math
D[i][j] = \min\begin{cases} D[i-1][j] + c_{\text{del}} & \text{(delete } S[i]) \\ D[i][j-1] + c_{\text{ins}} & \text{(insert } T[j]) \\ D[i-1][j-1] + \begin{cases} 0 & \text{if } S[i] = T[j] \\ c_{\text{sub}} & \text{otherwise} \end{cases} & \text{(match or substitute)} \end{cases}
```

with base cases $`D[i][0] = i \cdot c_{\text{del}}`$ and $`D[0][j] = j \cdot c_{\text{ins}}`$.

Key facts:
- With all costs equal to 1, this is the **Levenshtein distance**. For example, kitten → sitting costs 3 (substitute k→s, substitute e→i, insert g), while the class definition gives 5.
- A substitution can always be imitated by a deletion plus an insertion. So if $`c_{\text{sub}} \ge c_{\text{ins}} + c_{\text{del}}`$, substitution is never useful, and the general version **reduces to the class definition**. The code checks this with $`c_{\text{sub}} = 2`$.
- In general, $`\text{Levenshtein}(S, T) \le \text{ED}_{\text{class}}(S, T)`$, because allowing more operations can only lower the minimum.
- Unequal costs model real applications. In spelling correction, for instance, some substitutions (between neighboring keys) are cheaper than others.
- Symmetry requires $`c_{\text{ins}} = c_{\text{del}}`$. With unequal insertion and deletion costs, $`\text{ED}(S, T)`$ and $`\text{ED}(T, S)`$ can differ.

```python
def edit_distance_class(S, T):
    # Notes 8.1: insertions and deletions only
    n, m = len(S), len(T)
    D = [[0] * (m + 1) for _ in range(n + 1)]
    for j in range(m + 1):
        D[0][j] = j
    for i in range(1, n + 1):
        D[i][0] = i
    for i in range(1, n + 1):
        for j in range(1, m + 1):
            if S[i - 1] == T[j - 1]:
                D[i][j] = D[i - 1][j - 1]
            else:
                D[i][j] = 1 + min(D[i - 1][j], D[i][j - 1])
    return D[n][m], D

def edit_distance_general(S, T, c_ins=1, c_del=1, c_sub=1):
    # Aggarwal 3.4.2.1: substitutions and weighted costs
    n, m = len(S), len(T)
    D = [[0] * (m + 1) for _ in range(n + 1)]
    for i in range(1, n + 1):
        D[i][0] = i * c_del
    for j in range(1, m + 1):
        D[0][j] = j * c_ins
    for i in range(1, n + 1):
        for j in range(1, m + 1):
            sub = 0 if S[i - 1] == T[j - 1] else c_sub
            D[i][j] = min(D[i - 1][j] + c_del,
                          D[i][j - 1] + c_ins,
                          D[i - 1][j - 1] + sub)
    return D[n][m]

# Notes example: AMNESTY -> HAMLET
S, T = "AMNESTY", "HAMLET"
dist, D = edit_distance_class(S, T)
print(f"ED('{S}', '{T}') = {dist}   (notes: 5)")
assert dist == 5
assert edit_distance_class("ALGORITHMS", "LOGARITHM")[0] == 5

# Rows and columns labelled by prefixes, as in the notes' Figure 19
show_table(D, ["∅"] + [S[:i] for i in range(1, len(S) + 1)],
              ["∅"] + [T[:j] for j in range(1, len(T) + 1)])
```

**Output:**

```text
ED('AMNESTY', 'HAMLET') = 5   (notes: 5)
         ∅  H  HA  HAM  HAML  HAMLE  HAMLET
∅        0  1   2    3     4      5       6
A        1  2   1    2     3      4       5
AM       2  3   2    1     2      3       4
AMN      3  4   3    2     3      4       5
AMNE     4  5   4    3     4      3       4
AMNES    5  6   5    4     5      4       5
AMNEST   6  7   6    5     6      5       4
AMNESTY  7  8   7    6     7      6       5
```

```python
# Compare the two definitions, and check the LCS identity
pairs = [("AMNESTY", "HAMLET"), ("ALGORITHMS", "LOGARITHM"), ("kitten", "sitting")]
for S, T in pairs:
    ed_class = edit_distance_class(S, T)[0]
    lev = edit_distance_general(S, T)
    via_lcs = len(S) + len(T) - 2 * lcs(S, T)[0]
    print(f"{S:>10} -> {T:<10}  class={ed_class}  Levenshtein={lev}  n+m-2*LCS={via_lcs}")
    assert ed_class == via_lcs
    # c_sub = 2 makes substitution no better than delete+insert
    assert edit_distance_general(S, T, c_sub=2) == ed_class
```

**Output:**

```text
   AMNESTY -> HAMLET      class=5  Levenshtein=4  n+m-2*LCS=5
ALGORITHMS -> LOGARITHM   class=5  Levenshtein=4  n+m-2*LCS=5
    kitten -> sitting     class=5  Levenshtein=3  n+m-2*LCS=5
```

---
## 8. Matrix Chain Multiplication

### Problem

We want the product $`A_1 A_2 \cdots A_n`$, where $`A_i`$ has dimensions $`p_{i-1} \times p_i`$, so the whole chain is described by $`p_0, p_1, \dots, p_n`$. Multiplying a $`p \times q`$ matrix by a $`q \times r`$ matrix with the standard algorithm takes $`pqr`$ scalar multiplications.

Matrix multiplication is **associative**, so every parenthesization gives the same result, but the costs can differ enormously. The task is to find a parenthesization that minimizes the total number of scalar multiplications. Note that we're choosing an **order**, not computing the product.

### How much the order matters

Take $`A_1: 10 \times 100`$, $`A_2: 100 \times 5`$, $`A_3: 5 \times 50`$.
- $`(A_1 A_2) A_3`$: $`10\cdot100\cdot5 + 10\cdot5\cdot50 = 5{,}000 + 2{,}500 = 7{,}500`$.
- $`A_1 (A_2 A_3)`$: $`100\cdot5\cdot50 + 10\cdot100\cdot50 = 25{,}000 + 50{,}000 = 75{,}000`$.

That's a factor of 10 difference from changing only the parentheses.

### Why not try every order?

The number of parenthesizations of $`n`$ matrices is the Catalan number $`C_{n-1} = \frac{1}{n}\binom{2n-2}{n-1} = \Omega\!\left(4^n / n^{3/2}\right)`$, which is exponential.

### Optimal substructure

Any parenthesization of $`A_i \cdots A_j`$ (with $`i < j`$) has a **last multiplication**, which splits the chain at some $`k`$ with $`i \le k < j`$:
```math
(A_i \cdots A_k)\,(A_{k+1} \cdots A_j).
```
This final step multiplies a $`p_{i-1} \times p_k`$ matrix by a $`p_k \times p_j`$ matrix, costing $`p_{i-1} p_k p_j`$. By cut-and-paste, in an optimal solution the two subchains must themselves be computed optimally.

### Recurrence (interval DP)

```math
M[i][j] = \begin{cases} 0 & \text{if } i = j, \\ [2pt] \displaystyle\min_{i \le k < j} \Big( M[i][k] + M[k+1][j] + p_{i-1}\,p_k\,p_j \Big) & \text{if } i < j. \end{cases}
```

Here $`M[i][j]`$ is the minimum cost of computing $`A_i \cdots A_j`$. A single matrix needs no multiplications.

**Fill order: by increasing chain length** $`\ell = j - i + 1`$, from 2 to $`n`$. An entry depends only on strictly shorter intervals, so filling by length guarantees they're ready. Filling row by row would read entries that haven't been computed yet.

**Answer:** $`M[1][n]`$.

**Reconstruction:** store the best split $`s[i][j] = k`$, then recursively print $`(\text{paren}(i, k)\ \text{paren}(k+1, j))`$.

### Complexity

About $`n^2/2`$ subproblems, each trying up to $`n - 1`$ splits: **$`O(n^3)`$** time and $`O(n^2)`$ space, compared with exponential time for brute force.

### Why it's worth knowing

Matrix chain is the standard example of **interval DP**, where subproblems are contiguous ranges $`[i, j]`$ and the recurrence chooses a split point. The same structure appears in optimal binary search trees, polygon triangulation, and parsing with context-free grammars. The 1D k-means DP (Section 11) also chooses split points, though over prefixes rather than arbitrary intervals.

```python
def matrix_chain(p):
    n = len(p) - 1                               # number of matrices
    M = [[0] * (n + 1) for _ in range(n + 1)]    # 1-indexed
    split = [[0] * (n + 1) for _ in range(n + 1)]
    for length in range(2, n + 1):
        for i in range(1, n - length + 2):
            j = i + length - 1
            M[i][j] = math.inf
            for k in range(i, j):
                cost = M[i][k] + M[k + 1][j] + p[i - 1] * p[k] * p[j]
                if cost < M[i][j]:
                    M[i][j], split[i][j] = cost, k
    def paren(i, j):
        if i == j:
            return f"A{i}"
        k = split[i][j]
        return f"({paren(i, k)}{paren(k + 1, j)})"
    return M[1][n], paren(1, n)

# Classic CLRS example: six matrices
p = [30, 35, 15, 5, 10, 20, 25]
cost, order = matrix_chain(p)
print(f"Minimum cost: {cost:,}   Order: {order}")
assert cost == 15125

# Why order matters: (A1 A2) A3 versus A1 (A2 A3)
p3 = [10, 100, 5, 50]
left = p3[0]*p3[1]*p3[2] + p3[0]*p3[2]*p3[3]
right = p3[1]*p3[2]*p3[3] + p3[0]*p3[1]*p3[3]
print(f"\n(A1A2)A3 = {left:,} multiplications,  A1(A2A3) = {right:,}")
```

**Output:**

```text
Minimum cost: 15,125   Order: ((A1(A2A3))((A4A5)A6))

(A1A2)A3 = 7,500 multiplications,  A1(A2A3) = 75,000
```

---
## 9. Bellman–Ford

### Problem: single-source shortest paths

We have a directed graph $`G = (V, E)`$ with edge weights $`w(u, v) \in \mathbb{R}`$, which **may be negative**, and a source vertex $`s`$. For every vertex $`v`$, we want the shortest-path distance
```math
\delta(s, v) = \min\Big\lbrace  \sum_{\text{edges } e \in P} w(e) \;:\; P \text{ a path from } s \text{ to } v \Big\rbrace .
```

### When shortest paths exist

If a **negative cycle** (a cycle whose total weight is negative) is reachable from $`s`$, going around it repeatedly makes paths arbitrarily cheap, so shortest paths are undefined for every vertex reachable from the cycle. The algorithm must **detect** this.

If there's no such cycle, some shortest path is **simple** (it repeats no vertex), because removing a cycle of non-negative weight never increases the length. A simple path visits at most $`|V|`$ vertices, so it has **at most $`|V| - 1`$ edges**. This fact is the key to the algorithm.

### Why not Dijkstra?

Dijkstra's algorithm finalizes vertices in order of distance and never revisits them. That's correct only when all weights are non-negative. Example: edges $`s \to a`$ (weight 2), $`s \to b`$ (weight 5), $`b \to a`$ (weight $`-4`$). Dijkstra finalizes $`a`$ at distance 2, but the true distance is $`5 - 4 = 1`$.

### The DP formulation

The subproblem is indexed by the **number of edges allowed**:

```math
d_k(v) = \text{the length of the shortest path from } s \text{ to } v \text{ that uses at most } k \text{ edges}.
```

**Base case:** $`d_0(s) = 0`$, and $`d_0(v) = \infty`$ for $`v \ne s`$.

**Recurrence (classify by the last edge).** A shortest path to $`v`$ with at most $`k`$ edges either uses at most $`k - 1`$ edges, or ends with some edge $`(u, v)`$ preceded by a shortest path to $`u`$ with at most $`k - 1`$ edges:
```math
d_k(v) = \min\Big( d_{k-1}(v),\ \min_{(u, v) \in E} \big( d_{k-1}(u) + w(u, v) \big) \Big).
```

**Answer:** $`\delta(s, v) = d_{|V|-1}(v)`$ when there's no negative cycle.

### From the DP to the algorithm: relaxation

Instead of storing a separate row for every $`k`$, Bellman–Ford keeps **one array** $`d`$ and performs $`|V| - 1`$ rounds. In each round it **relaxes** every edge:
```math
\text{if } d[u] + w(u, v) < d[v]: \quad d[v] \leftarrow d[u] + w(u, v), \quad \text{pred}[v] \leftarrow u.
```

**Correctness.** Two facts hold throughout:
1. $`d[v]`$ is always the length of some actual path from $`s`$ to $`v`$ (or $`\infty`$), so $`d[v] \ge \delta(s, v)`$.
2. After round $`k`$, $`d[v] \le d_k(v)`$, by induction on $`k`$. Updating in place can only make values smaller sooner.

After $`|V| - 1`$ rounds, $`d_{|V|-1}(v) = \delta(s, v)`$, so $`\delta(s, v) \le d[v] \le \delta(s, v)`$, and the values are exact.

### Detecting negative cycles

Run **one more round**. If any edge can still be relaxed, a negative cycle is reachable.

*Why:* if no edge can be relaxed, then $`d[v] \le d[u] + w(u, v)`$ for every edge. Summing this inequality around any cycle, the $`d`$ terms cancel, leaving $`0 \le \sum w`$, so no cycle is negative. Conversely, if a reachable cycle were negative, some edge on it would have to violate the inequality.

### Shortest-path tree

The `pred` pointers form a tree rooted at $`s`$. Following them back from $`v`$ gives a shortest path.

### Complexity

$`|V| - 1`$ rounds × $`|E|`$ relaxations = **$`O(|V|\,|E|)`$** time, $`O(|V|)`$ space. Stopping early when a round changes nothing often helps in practice, but the worst case stays the same.

### Where it's used

Distance-vector routing protocols, such as RIP on the Internet, are distributed versions of Bellman–Ford. It's also used for detecting arbitrage in currency exchange: take negative logarithms of the exchange rates, and an arbitrage opportunity becomes a negative cycle.

```python
def bellman_ford(vertices, edges, source):
    # edges: list of (u, v, weight)
    dist = {v: math.inf for v in vertices}
    pred = {v: None for v in vertices}
    dist[source] = 0
    for _ in range(len(vertices) - 1):           # |V| - 1 rounds
        changed = False
        for u, v, w in edges:
            if dist[u] + w < dist[v]:            # relax edge (u, v)
                dist[v], pred[v] = dist[u] + w, u
                changed = True
        if not changed:                          # early stop
            break
    for u, v, w in edges:                        # one extra round
        if dist[u] + w < dist[v]:
            return None, None                    # negative cycle
    return dist, pred

def path_to(pred, v):
    path = []
    while v is not None:
        path.append(v)
        v = pred[v]
    return path[::-1]

# Classic CLRS example with negative edges (no negative cycle)
V = ["s", "t", "x", "y", "z"]
E = [("s","t",6), ("s","y",7), ("t","x",5), ("t","y",8), ("t","z",-4),
     ("x","t",-2), ("y","x",-3), ("y","z",9), ("z","s",2), ("z","x",7)]
dist, pred = bellman_ford(V, E, "s")
for v in V:
    print(f"d(s,{v}) = {dist[v]:>3}   path: {' -> '.join(path_to(pred, v))}")
assert dist == {"s": 0, "t": 2, "x": 4, "y": 7, "z": -2}

# Add an edge that creates a negative cycle: x -> y with weight -10
dist2, _ = bellman_ford(V, E + [("x", "y", -10)], "s")
print("\nWith a negative cycle:", "detected" if dist2 is None else "not detected")
```

**Output:**

```text
d(s,s) =   0   path: s
d(s,t) =   2   path: s -> y -> x -> t
d(s,x) =   4   path: s -> y -> x
d(s,y) =   7   path: s -> y
d(s,z) =  -2   path: s -> y -> x -> t -> z

With a negative cycle: detected
```

---
## 10. Floyd–Warshall

### Problem: all-pairs shortest paths

For a weighted directed graph on vertices $`1, \dots, n`$, with negative edges allowed but no negative cycles, compute $`\delta(i, j)`$ for **every** pair $`(i, j)`$. Negative cycles should be detected.

### The DP formulation

Bellman–Ford limits the **number of edges** in a path. Floyd–Warshall limits **which vertices a path may pass through**. Call the vertices of a path other than its endpoints its **intermediate** vertices.

```math
D^{(k)}[i][j] = \text{the length of the shortest path from } i \text{ to } j \text{ whose intermediate vertices all lie in } \lbrace 1, \dots, k\rbrace .
```

**Base case** ($`k = 0`$, no intermediate vertices, so only direct edges):
```math
D^{(0)}[i][j] = \begin{cases} 0 & \text{if } i = j, \\ w(i, j) & \text{if } (i, j) \in E, \\ \infty & \text{otherwise.} \end{cases}
```

**Recurrence (classify by whether vertex $`k`$ is used).** Take a shortest path from $`i`$ to $`j`$ with intermediate vertices in $`\lbrace 1, \dots, k\rbrace`$. With no negative cycles, it can be taken to be simple. So it either:
- **does not pass through $`k`$**: then its intermediate vertices are in $`\lbrace 1, \dots, k-1\rbrace`$, and its length is $`D^{(k-1)}[i][j]`$; or
- **passes through $`k`$ exactly once**: then it splits into a path $`i \to k`$ and a path $`k \to j`$, each with intermediate vertices in $`\lbrace 1, \dots, k-1\rbrace`$, and by cut-and-paste each must be shortest.

```math
D^{(k)}[i][j] = \min\Big( D^{(k-1)}[i][j],\ D^{(k-1)}[i][k] + D^{(k-1)}[k][j] \Big).
```

**Answer:** $`\delta(i, j) = D^{(n)}[i][j]`$, where every vertex is allowed as an intermediate.

### Updating the table in place

The algorithm keeps a **single** $`n \times n`$ table, updated for $`k = 1, \dots, n`$. This is safe because during round $`k`$, the entries $`D[i][k]`$ and $`D[k][j]`$ don't change. Updating them would mean routing through $`k`$ to reach $`k`$ itself, which costs $`D[k][k] = 0`$ extra when there's no negative cycle. So round $`k`$ reads exactly the values from round $`k - 1`$ that it needs.

### Negative cycles and path reconstruction

- **Detection:** a negative cycle exists if and only if some $`D[i][i] < 0`$ at the end.
- **Reconstruction:** maintain $`\text{next}[i][j]`$, the first vertex after $`i`$ on the current best path to $`j`$. When routing through $`k`$ improves $`D[i][j]`$, set $`\text{next}[i][j] \leftarrow \text{next}[i][k]`$. Then follow `next` pointers from $`i`$ until reaching $`j`$.

### Complexity

Three nested loops over $`k`$, $`i`$, $`j`$: **$`\Theta(n^3)`$** time and **$`\Theta(n^2)`$** space. The order of the loops matters: **$`k`$ must be the outermost loop**, matching the DP index. Putting $`k`$ inside is a classic bug that gives wrong answers.

### Comparison

| Algorithm | Problem | Time | Negative weights |
|---|---|---|---|
| Dijkstra (binary heap) | single source | $`O(\lvert E\rvert \log \lvert V\rvert)`$ | not allowed |
| Bellman–Ford | single source | $`O(\lvert V\rvert\,\lvert E\rvert)`$ | allowed, detects negative cycles |
| Bellman–Ford from every source | all pairs | $`O(\lvert V\rvert^2\,\lvert E\rvert)`$ | allowed |
| Floyd–Warshall | all pairs | $`O(\lvert V\rvert^3)`$ | allowed, detects negative cycles |

For **dense** graphs, where $`|E| \approx |V|^2`$, running Bellman–Ford from every source costs $`O(|V|^4)`$, so Floyd–Warshall's $`O(|V|^3)`$ is clearly better, and its tight loops are fast in practice.

### Link to the course: transitive closure

Replace $`\min`$ with logical OR and $`+`$ with logical AND, and the same recurrence computes **reachability**: whether there's any path from $`i`$ to $`j`$. This is **Warshall's algorithm** for the transitive closure of a graph, a topic in the LRU book (Chapter 10.8, "Transitive Closure and Reachability"). In data mining, all-pairs distances in graphs are used for graph-based similarity measures and for node centrality measures such as closeness (Aggarwal 19.2.5).

```python
def floyd_warshall(n, edges):
    # Vertices 0..n-1; edges: list of (u, v, weight)
    INF = math.inf
    D = [[0 if i == j else INF for j in range(n)] for i in range(n)]
    nxt = [[None] * n for _ in range(n)]          # for path reconstruction
    for u, v, w in edges:
        D[u][v], nxt[u][v] = w, v
    for i in range(n):
        nxt[i][i] = i
    for k in range(n):                             # allow k as an intermediate
        for i in range(n):
            for j in range(n):
                if D[i][k] + D[k][j] < D[i][j]:
                    D[i][j] = D[i][k] + D[k][j]
                    nxt[i][j] = nxt[i][k]
    negative_cycle = any(D[i][i] < 0 for i in range(n))
    return D, nxt, negative_cycle

def fw_path(nxt, i, j):
    if nxt[i][j] is None:
        return []
    path = [i]
    while i != j:
        i = nxt[i][j]
        path.append(i)
    return path

# Classic CLRS example (vertices 1..5 shifted to 0..4)
E = [(0,1,3), (0,2,8), (0,4,-4), (1,3,1), (1,4,7),
     (2,1,4), (3,0,2), (3,2,-5), (4,3,6)]
D, nxt, neg = floyd_warshall(5, E)
labels = [str(v + 1) for v in range(5)]
print("Negative cycle:", neg)
print("Shortest path 1 -> 3:", " -> ".join(str(v + 1) for v in fw_path(nxt, 0, 2)))
assert D[0] == [0, 1, -3, 2, -4]
show_table(D, labels, labels)
```

**Output:**

```text
Negative cycle: False
Shortest path 1 -> 3: 1 -> 5 -> 4 -> 3
   1  2  3  4  5
1  0  1 -3  2 -4
2  3  0 -4  1 -1
3  7  4  0  5  3
4  2 -1 -5  0 -2
5  8  5  1  6  0
```

```python
# Cross-check: Floyd-Warshall agrees with Bellman-Ford from every source
V5 = list(range(5))
for s in V5:
    bf_dist, _ = bellman_ford(V5, E, s)
    assert [bf_dist[v] for v in V5] == D[s]
print("Floyd-Warshall matches Bellman-Ford from all 5 sources.")
```

**Output:**

```text
Floyd-Warshall matches Bellman-Ford from all 5 sources.
```

---
## 11. 1D k-means

This section is part of the syllabus: the Nov 10 lab solves 1D k-means exactly with DP. It also bridges this notebook and the clustering block (Lessons 16–17).

### Problem

Given real numbers $`x_1, \dots, x_n`$ and an integer $`k \le n`$, partition them into $`k`$ non-empty clusters $`C_1, \dots, C_k`$ to minimize the **sum of squared errors**:

```math
\text{SSE}(C_1, \dots, C_k) = \sum_{m=1}^{k} \sum_{x \in C_m} (x - \mu_m)^2, \qquad \mu_m = \frac{1}{|C_m|}\sum_{x \in C_m} x.
```

This is the **k-means objective**. In general dimension $`d`$, minimizing it exactly is **NP-hard**, which is why k-means is usually solved with Lloyd's heuristic (Lesson 17), which may stop at a local optimum. **In one dimension, the problem can be solved exactly in polynomial time** with DP.

### Key structural fact: optimal clusters are contiguous

Sort the points so that $`x_1 \le x_2 \le \dots \le x_n`$.

**Claim.** There's an optimal clustering in which every cluster is a set of **consecutive** points $`\lbrace x_j, x_{j+1}, \dots, x_i\rbrace`$.

**Proof sketch.** In an optimal clustering, every point is assigned to the cluster whose mean is **nearest** to it. Otherwise, moving the point to the nearer mean reduces its squared error, and recomputing the means can only reduce the SSE further. On the real line, the set of points nearest to a given mean $`\mu_m`$ is an **interval** (bounded by the midpoints between $`\mu_m`$ and its neighboring means). So each cluster consists of the sorted points falling in an interval, which are consecutive.

The consequence is big. Instead of searching all partitions into $`k`$ groups (a Stirling number, exponentially many), we only need to choose **$`k - 1`$ split points** in the sorted order, and DP chooses them optimally.

### Cost of one cluster in $`O(1)`$

For a cluster of $`c`$ points, expanding the square gives
```math
\sum (x - \mu)^2 = \sum x^2 - 2\mu\sum x + c\,\mu^2 = \sum x^2 - \frac{\left(\sum x\right)^2}{c}.
```

With **prefix sums** $`P_1[i] = \sum_{t \le i} x_t`$ and $`P_2[i] = \sum_{t \le i} x_t^2`$, computed once in $`O(n)`$, the cost of the interval $`x_j, \dots, x_i`$ is
```math
\text{cost}(j, i) = \big(P_2[i] - P_2[j-1]\big) - \frac{\big(P_1[i] - P_1[j-1]\big)^2}{i - j + 1},
```
which takes **$`O(1)`$** time to compute.

### Recurrence

```math
D[m][i] = \text{the minimum SSE of clustering the first } i \text{ sorted points into exactly } m \text{ clusters}.
```

**Classify by where the last cluster starts.** If the $`m`$-th cluster is $`\lbrace x_j, \dots, x_i\rbrace`$, the first $`j - 1`$ points form $`m - 1`$ clusters, and by cut-and-paste they must be clustered optimally:

```math
D[m][i] = \min_{m \le j \le i} \Big( D[m-1][j-1] + \text{cost}(j, i) \Big).
```

The lower limit $`j \ge m`$ ensures the first $`j - 1`$ points can fill the other $`m - 1`$ clusters, each non-empty.

**Base cases:** $`D[0][0] = 0`$, and $`D[0][i] = \infty`$ for $`i > 0`$, since you can't cluster points into zero clusters.
**Answer:** $`D[k][n]`$. Store the best $`j`$ for each $`(m, i)`$ and trace back to recover the clusters.

### Complexity

Sorting takes $`O(n \log n)`$. The table has $`O(kn)`$ entries, each a minimum over $`O(n)`$ choices with $`O(1)`$ cost evaluation, for **$`O(kn^2)`$** time and $`O(kn)`$ space. Exploiting the fact that the optimal split points move monotonically with $`i`$ leads to faster algorithms, but $`O(kn^2)`$ is the standard version.

### Takeaways

- The DP **guarantees the global optimum**, unlike Lloyd's algorithm, which can get stuck in a local optimum depending on its initialization. This motivates k-means++ (Lesson 17).
- The structure is the same as in every section above: **split by the last decision**, and make each piece's cost cheap to compute.

```python
from itertools import combinations

def kmeans_1d(xs, k):
    x = sorted(xs)
    n = len(x)
    P1, P2 = [0.0] * (n + 1), [0.0] * (n + 1)       # prefix sums
    for i in range(n):
        P1[i + 1] = P1[i] + x[i]
        P2[i + 1] = P2[i] + x[i] ** 2
    def cost(j, i):                                 # SSE of x[j..i], 1-indexed
        s, s2, cnt = P1[i] - P1[j - 1], P2[i] - P2[j - 1], i - j + 1
        return s2 - s * s / cnt
    INF = math.inf
    D = [[INF] * (n + 1) for _ in range(k + 1)]
    start = [[0] * (n + 1) for _ in range(k + 1)]
    D[0][0] = 0.0
    for m in range(1, k + 1):
        for i in range(m, n + 1):
            for j in range(m, i + 1):
                val = D[m - 1][j - 1] + cost(j, i)
                if val < D[m][i]:
                    D[m][i], start[m][i] = val, j
    clusters, i = [], n                              # trace back the intervals
    for m in range(k, 0, -1):
        j = start[m][i]
        clusters.append(x[j - 1:i])
        i = j - 1
    return D[k][n], clusters[::-1]

def kmeans_1d_brute(xs, k):
    # Try every way to cut the sorted list into k contiguous pieces
    x, n, best = sorted(xs), len(xs), math.inf
    for cuts in combinations(range(1, n), k - 1):
        bounds = (0,) + cuts + (n,)
        sse = 0.0
        for a, b in zip(bounds, bounds[1:]):
            seg = x[a:b]
            mu = sum(seg) / len(seg)
            sse += sum((v - mu) ** 2 for v in seg)
        best = min(best, sse)
    return best

pts = [21, 1, 11, 3, 20, 2, 12, 10]
sse, clusters = kmeans_1d(pts, 3)
print(f"Optimal SSE: {sse:.2f}")
for c in clusters:
    print(f"  cluster {c}  mean={sum(c)/len(c):.2f}")
assert abs(sse - kmeans_1d_brute(pts, 3)) < 1e-9
```

**Output:**

```text
Optimal SSE: 4.50
  cluster [1, 2, 3]  mean=2.00
  cluster [10, 11, 12]  mean=11.00
  cluster [20, 21]  mean=20.50
```

---
## Summary

| # | Problem | Subproblem | Split by | Time | Space |
|---|---|---|---|---|---|
| 1 | Fibonacci | $`F_i`$ | last two values | $`O(n)`$ | $`O(1)`$ |
| 2 | Climbing stairs | ways to reach step $`i`$ | last move | $`O(n)`$ | $`O(1)`$ |
| 3 | Coin change | best or count for amount $`a`$ | last coin / coin type | $`O(Ak)`$ | $`O(A)`$ |
| 4 | 0/1 knapsack | items $`\le i`$, capacity $`w`$ | take item $`i`$ or not | $`O(nW)`$ | $`O(W)`$ |
| 5 | LIS | LIS ending at $`i`$ | previous element | $`O(n^2)`$, or $`O(n \log n)`$ | $`O(n)`$ |
| 6 | LCS | prefixes $`S^i, T^j`$ | last characters | $`O(nm)`$ | $`O(nm)`$ |
| 7 | Edit distance | prefixes $`S^i, T^j`$ | last operation | $`O(nm)`$ | $`O(nm)`$ |
| 8 | Matrix chain | interval $`[i, j]`$ | last multiplication | $`O(n^3)`$ | $`O(n^2)`$ |
| 9 | Bellman–Ford | at most $`k`$ edges | last edge | $`O(\lvert V\rvert\lvert E\rvert)`$ | $`O(\lvert V\rvert)`$ |
| 10 | Floyd–Warshall | intermediates $`\le k`$ | use vertex $`k`$ or not | $`O(n^3)`$ | $`O(n^2)`$ |
| 11 | 1D k-means | first $`i`$ points, $`m`$ clusters | start of last cluster | $`O(kn^2)`$ | $`O(kn)`$ |

### Recurring patterns

- **Prefix DP** (Fibonacci, stairs, coin change, LIS): one index; the subproblem concerns "the first $`i`$ items" or "an amount $`a`$."
- **Two-sequence DP** (LCS, edit distance): a 2D table over prefixes of two sequences; each cell depends on its upper, left, and upper-left neighbors.
- **Interval DP** (matrix chain): subproblems are ranges $`[i, j]`$, filled by increasing length.
- **Partition DP** (knapsack, 1D k-means): choose items or split points under a constraint.
- **Graph DP** (Bellman–Ford, Floyd–Warshall): the extra index limits path structure, either the number of edges or the allowed intermediate vertices.
- **Pseudo-polynomial** (coin change, knapsack): polynomial in a numeric value but exponential in its bit length.

### Exam-focused takeaways for this course

1. Be able to **fill the edit-distance table by hand** for the class definition (insertions and deletions only), read off the answer, and trace back the operations.
2. Explain **why the naive recursion is exponential** (overlapping subproblems) and how DP makes it $`O(nm)`$.
3. Know and be able to prove $`\text{ED} = n + m - 2\,|\text{LCS}|`$ for the class definition.
4. Know how **Aggarwal's general edit distance** changes the recurrence, and when it reduces to the class version ($`c_{\text{sub}} \ge c_{\text{ins}} + c_{\text{del}}`$).
5. Understand the **1D k-means DP**: why sorting makes clusters contiguous, the $`O(1)`$ cost via prefix sums, and the $`O(kn^2)`$ recurrence.
