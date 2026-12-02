# P01L04 · Computational Complexity

**Part 1:** Foundations · **Lesson:** 04 of 23 · **Dates:** October 1–5
**Readings:** Professor's notes (Anagnostopoulos, *Some Basic Computer-Science Concepts for Data Scientists*), Sections 6.0–6.1
**Previous:** P01L03, Analysis of algorithms · **Next:** P02L05, Approximation algorithms and heuristics

---

## Learning objectives

After this lesson you should be able to:

1. Explain what **polynomial time** means and why it's the standard for "efficient."
2. Define the classes **P** and **NP**, and explain the difference between **solving** a problem and **verifying** a solution.
3. Explain why **P ⊆ NP**, and describe the two possible answers to the **P versus NP** question.
4. Define a **polynomial-time reduction**, and use one to compare the difficulty of two problems.
5. Define **NP-complete** and **NP-hard** problems, and explain why NP-completeness is strong evidence that a problem is hard.
6. State the six NP-complete problems from the notes precisely.
7. Explain what NP-completeness does and doesn't say about solving a problem in practice.

---

## 1. From algorithms to problems

P01L03 asked how fast a **particular algorithm** is. This lesson asks a different question: how hard is a **problem**, meaning how fast can **any** algorithm solve it?

Every problem in P01L03 had a **polynomial-time** algorithm: finding the maximum ($`O(n)`$), prefix sums ($`O(n)`$), binary search ($`O(\log n)`$), Fibonacci with the iterative algorithm ($`O(n)`$). But for many important problems, nobody knows a polynomial-time algorithm, or whether one can exist at all. **Complexity theory** studies the hardness of problems by grouping them into **complexity classes**.

### 1.1 Polynomial time

An algorithm runs in **polynomial time** if its worst-case running time is $`O(n^k)`$ for some constant $`k`$, where $`n`$ is the **size of the input**. Examples are $`O(n)`$, $`O(n \log n)`$, $`O(n^2)`$, and $`O(n^{10})`$. Running times like $`O(2^n)`$ and $`O(n!)`$ are **not** polynomial.

**Why polynomial time is the dividing line** (a complement to the notes):
- **The growth gap is huge.** P01L03's table showed that $`n^3`$ is slow but feasible for moderate $`n`$, while $`2^n`$ is hopeless even at $`n = 100`$.
- **It's robust.** Composing polynomial-time steps gives polynomial time: a polynomial number of calls to a polynomial-time routine is still polynomial. The class doesn't change between reasonable models of computation either.
- **It works in practice.** Most natural polynomial-time algorithms have small exponents (2 or 3), while exponential algorithms become unusable very quickly.

Polynomial time isn't the same as "fast": an $`O(n^{50})`$ algorithm is useless. But "no polynomial-time algorithm" reliably means "infeasible for large inputs."

### 1.2 Input size is measured in bits

"The size of the input" means the **number of bits** needed to write the input down. For an array of $`n`$ numbers of bounded size, that's proportional to $`n`$. But when the input contains a **large number**, its size is only about $`\log_2`$ of its value.

This is the point behind the knapsack DP in your DP notebook. It runs in $`O(nW)`$ for capacity $`W`$, and since $`W`$ takes only $`\log_2 W`$ bits to write, $`O(nW)`$ is **exponential** in the input size. It's **pseudo-polynomial**, not polynomial, and that's why it doesn't contradict knapsack being NP-complete (Section 5).

### 1.3 Some problems can't be solved at all

The notes mention, as an aside, that some problems can **never** be solved by any algorithm, however much time it's given. The classic example (a complement) is the **halting problem**: deciding, for an arbitrary program and input, whether the program eventually stops. Alan Turing proved in 1936 that no algorithm can do this for all programs. Such problems are **undecidable**. The course doesn't study them; the problems in this lesson are all solvable, and the question is only how fast.

---

## 2. The classes P and NP

### 2.1 Decision problems

Complexity classes are defined for **decision problems**, problems whose answer is **yes or no** (a complement that makes the notes' definitions precise). Optimization problems have natural decision versions:

| Optimization version | Decision version |
|---|---|
| Find the shortest tour through all cities | Is there a tour of total length **at most $`L`$**? |
| Find the most valuable subset fitting in the knapsack | Is there a subset of weight at most $`W`$ and value **at least $`V`$**? |

The two versions are closely related. If you can solve the optimization version, you can answer the decision version by comparing the optimum with the threshold. Conversely, solving the decision version for different thresholds (for example, by binary search over $`L`$) usually recovers the optimum.

### 2.2 The class P

> **Class P:** the problems that can be **solved** in polynomial time.

Everything in P01L03 belongs here: finding the maximum of an array, finding the index of a value in a sorted array, computing the $`n`$-th Fibonacci number (in their decision versions).

### 2.3 The class NP

> **Class NP:** the problems for which, **given a proposed solution**, we can **verify** in polynomial time whether it's correct.

The proposed solution is often called a **certificate** or **witness**. NP is about **checking**, not finding.

**Example: Sudoku.** Solving a Sudoku can be hard. But checking a filled-in grid is easy: confirm that every row, every column, and every block contains each digit exactly once. Sudoku generalizes to grids with $`n = k^2`$ numbers (a $`k^2 \times k^2`$ grid of $`k \times k`$ blocks), and checking a proposed solution takes $`O(n^2)`$ time, polynomial in the grid size. So generalized Sudoku is in **NP**.

The same pattern holds for every problem in Section 5. Finding a short tour, a heavy clique, or a good knapsack packing may be hard, but checking a proposed one is easy.

> **Note on the name.** NP stands for **nondeterministic polynomial time**, not "not polynomial." The name comes from an equivalent definition using a theoretical "nondeterministic" machine that can guess a solution and then verify it. Every problem in P is also in NP, so NP definitely doesn't mean "not in P."

### 2.4 P ⊆ NP

**Every problem in P is also in NP.** If a problem can be solved in polynomial time, then a proposed solution can be verified in polynomial time: solve the problem yourself and compare the result with the proposal. (The notes give this as the intuition; a fully formal proof needs more technical definitions.)

### 2.5 P versus NP

Is the inclusion strict? Are there problems in NP that are **not** in P, problems whose solutions are easy to check but hard to find? After about 50 years of research, **nobody knows**. There are two possibilities:

| Scenario | Meaning |
|---|---|
| **P ≠ NP** | Some problems in NP can't be solved in polynomial time, even though their solutions can be verified in polynomial time. P is a strict subset of NP, and the NP-complete problems lie in NP but outside P. |
| **P = NP** | Every problem whose solution can be checked quickly can also be solved quickly. The classes P, NP, and NP-complete all coincide. |

This is arguably the most important open problem in theoretical computer science, and one of the most important in all of mathematics. The Clay Mathematics Institute lists it among its seven **Millennium Prize Problems**, with one million US dollars for a solution. (Others on the list are the Riemann hypothesis and the Poincaré conjecture, which was solved in 2003.)

A proof that P = NP would have profound consequences for mathematics, cryptography, economics, and philosophy. Much of modern cryptography, for example, relies on certain problems being hard to solve even though solutions are easy to check.

**Most researchers believe P ≠ NP.** The strongest reason comes from NP-complete problems, explained next.

---

## 3. Reductions

### 3.1 Definition

> A problem $`P_1`$ **reduces in polynomial time** to a problem $`P_2`$ (written $`P_1 \le_p P_2`$) if there's a polynomial-time procedure that transforms any instance of $`P_1`$ into an instance of $`P_2`$ such that the answer to the new instance gives the answer to the original one.

**Why reductions matter.** Suppose $`P_1 \le_p P_2`$ and we have a polynomial-time algorithm for $`P_2`$. To solve an instance of $`P_1`$, transform it (polynomial time), then solve the resulting $`P_2`$ instance (polynomial time). The total is polynomial, so **$`P_1`$ can be solved in polynomial time too**.

**How to read it:** $`P_1 \le_p P_2`$ means "**$`P_2`$ is at least as hard as $`P_1`$**," up to polynomial factors. If the harder one is easy, so is the easier one. And read the other way: if $`P_1`$ is hard, then $`P_2`$ must be hard as well.

### 3.2 Example from the notes: maximum and sorting

**Maximum reduces to sorting.** To find the maximum of $`n`$ numbers, sort them and take the last element. Converting the problem is trivial, so finding the maximum is no harder than sorting.

**Sorting reduces to maximum.** The notes leave this as an exercise ("find out how"). Here's the answer: find the maximum, put it in the last position, remove it, and repeat on the remaining $`n - 1`$ numbers. After $`n`$ calls to the maximum-finding routine, the numbers are sorted. A polynomial number of calls to a polynomial-time routine is still polynomial, so this is a valid polynomial-time reduction. (This algorithm is selection sort, and it takes $`\Theta(n^2)`$ time, matching the recurrence $`T(n) = T(n-1) + cn`$ in P01L03, Section 8.3.)

So each problem reduces to the other, and they're equally hard **up to polynomial factors**. That's all a polynomial-time reduction can show: it can't distinguish $`O(n)`$ from $`O(n^2)`$.

### 3.3 Example: Hamiltonian cycle reduces to TSP (complement)

A more typical reduction goes between problems that look different.

- **Hamiltonian cycle:** given a graph $`G`$ with $`n`$ nodes, is there a cycle that visits every node exactly once?
- **TSP (decision version):** given $`n`$ cities with distances and a bound $`L`$, is there a tour of all the cities with total length at most $`L`$?

**The transformation.** Use the nodes of $`G`$ as cities. Set the distance between two cities to **1** if they're connected by an edge in $`G`$, and **2** otherwise. Set $`L = n`$.

**Why it works.** A tour visits $`n`$ cities using $`n`$ legs, each of length at least 1, so its length is at least $`n`$. It has length exactly $`n`$ if and only if every leg has length 1, meaning every leg is an edge of $`G`$, and that's exactly a Hamiltonian cycle in $`G`$. So $`G`$ has a Hamiltonian cycle **if and only if** there's a tour of length at most $`n`$.

The transformation takes $`O(n^2)`$ time (one distance per pair of nodes). So **Hamiltonian cycle $`\le_p`$ TSP**: TSP is at least as hard as finding Hamiltonian cycles.

---

## 4. NP-complete and NP-hard problems

### 4.1 NP-complete problems

> A problem $`P`$ is **NP-complete** if:
> 1. $`P \in`$ NP, and
> 2. **every** problem in NP reduces to $`P`$ in polynomial time.

NP-complete problems are the **hardest problems in NP**. Each one "contains" all of NP. That leads to their key property:

> **If any single NP-complete problem can be solved in polynomial time, then every problem in NP can be, and P = NP.**

*Why:* any problem in NP reduces to the NP-complete problem, which we could then solve in polynomial time.

It's not obvious that such problems should exist at all, but they do. **Stephen Cook (1971) and Leonid Levin (1973)** independently proved that **SAT** is NP-complete. SAT asks whether a Boolean formula over $`n`$ binary variables can be made true by some assignment of the variables.

Once one NP-complete problem is known, others are found by reduction:

> To prove a problem $`Q`$ NP-complete, show that $`Q \in`$ NP, and **reduce a known NP-complete problem to $`Q`$**.

This works because reductions compose: every NP problem reduces to SAT, SAT reduces to $`Q`$, so every NP problem reduces to $`Q`$. Thousands of problems have been shown NP-complete this way, including all six in Section 5.

**Note the direction of the reduction.** To show $`Q`$ is hard, reduce a **known hard** problem **to** $`Q`$. Reducing $`Q`$ to a hard problem shows nothing, since anything easy also reduces to something hard. This is the most common mistake with reductions. In Section 3.3, TSP is shown hard because the known-hard Hamiltonian cycle reduces **to** it.

### 4.2 Why NP-completeness suggests real hardness

For about 50 years, many researchers have tried to find polynomial-time algorithms for NP-complete problems such as TSP, set cover, and knapsack, without success. A polynomial-time algorithm for **any one** of them would immediately give one for **all** of them. Given this, most researchers believe **P ≠ NP**, meaning none of these problems has a polynomial-time algorithm.

This is why it's important to **recognize** an NP-complete problem when you meet one. In that case, trying to solve it optimally and efficiently is almost always hopeless, and the right move is to accept a non-optimal solution found another way: an **approximation algorithm** or a **heuristic** (P02L05). Experience with algorithms makes recognizing NP-complete problems easier.

### 4.3 NP-hard problems

> A problem is **NP-hard** if every problem in NP reduces to it in polynomial time.

The only difference from NP-complete is that an NP-hard problem **doesn't have to be in NP**. It can be even harder. So:

```math
\text{NP-complete} = \text{NP-hard} \cap \text{NP}.
```

There's also a technical difference in what the classes contain. **NP-complete** contains **decision** problems ("is there a tour of length at most $`L`$?"). **NP-hard** can also contain **optimization** problems ("find the shortest tour"). That's why we say TSP's **optimization** version is NP-hard, while its **decision** version is NP-complete.

> **Course link.** Finding the clustering that exactly minimizes the k-means objective is NP-hard in general (P05L16). That's why k-means is solved in practice with Lloyd's heuristic (P05L17), and why it's notable that the 1D case can be solved exactly with DP (P06L18).

### 4.4 Hardness means worst-case hardness

"A problem can be solved in polynomial time" means there's **one algorithm** that solves **every** instance in polynomial time. "No polynomial-time algorithm is known" means that for every known algorithm, **some** instances take super-polynomial time.

This **doesn't** mean every instance is hard. Many instances of NP-complete problems that arise in practice are easy. The catch is that there's no guarantee: we can't be sure every instance we encounter will be an easy one.

### 4.5 The picture

| Class | Contains | Relationship |
|---|---|---|
| **P** | Problems solvable in polynomial time | P ⊆ NP |
| **NP** | Problems whose solutions can be verified in polynomial time | Contains P and the NP-complete problems |
| **NP-complete** | The hardest problems in NP | NP-complete ⊆ NP; if P ≠ NP, disjoint from P |
| **NP-hard** | At least as hard as every NP problem, possibly outside NP | NP-complete = NP-hard ∩ NP |

If P ≠ NP (the scenario most researchers believe): P and the NP-complete problems are two separate regions inside NP. If P = NP: P, NP, and the NP-complete problems are all the same class.

---

## 5. Common NP-complete problems (Notes 6.1)

These problems come up often in practice. The standard reference is Garey and Johnson's *Computers and Intractability* (1979), and the notes also point to an online compendium of NP optimization problems.

For each problem, the table below gives the optimization version from the notes, the decision version that is NP-complete, and what a **brute-force** search would have to try (a complement), which shows why exhaustive search is hopeless.

### 5.1 Traveling salesman problem (TSP)

**Given** $`n`$ points and the distances between them, **find** a tour that visits every point and returns to the start, minimizing the total distance.

- **Decision version:** is there a tour of length at most $`L`$?
- **Verification:** given a tour, check it visits each point once and add up its length, in $`O(n)`$.
- **Brute force:** there are $`(n-1)!/2`$ distinct tours. For $`n = 20`$, that's about $`6 \times 10^{16}`$.
- **Practice:** delivery companies like DHL plan delivery routes every day, which is the motivating example the notes use for approximation algorithms and heuristics (P02L05).

### 5.2 Hamiltonian path

**Given** a graph, **find** a path that visits every node exactly once.

- **Verification:** check the path uses each node once and every step is an edge, in $`O(n)`$.
- **Brute force:** up to $`n!`$ orderings of the nodes.
- The closely related **Hamiltonian cycle** problem (return to the start) is also NP-complete, and Section 3.3 reduced it to TSP.

### 5.3 Knapsack

**Given** a budget (capacity) $`W \in \mathbb{Z}^+`$ and $`n`$ elements $`U = \lbrace e_1, \dots, e_n\rbrace`$, where element $`e_i`$ has value $`v_i`$ and weight $`w_i`$ (positive integers), **select** a subset $`S \subseteq U`$ that

```math
\text{maximizes} \sum_{e_i \in S} v_i \quad \text{subject to} \quad \sum_{e_i \in S} w_i \le W.
```

- **Decision version:** is there a subset with weight at most $`W`$ and value at least $`V`$?
- **Verification:** add up the weights and values of the proposed subset, in $`O(n)`$.
- **Brute force:** $`2^n`$ subsets.
- **Pseudo-polynomial DP:** $`O(nW)`$, which is polynomial in the **value** $`W`$ but exponential in its **bit length** (Section 1.2; DP notebook, Section 4).

### 5.4 Set cover

**Given** a universe $`U = \lbrace e_1, \dots, e_n\rbrace`$ of $`n`$ elements and $`m`$ subsets $`\mathcal{S} = \lbrace S_1, \dots, S_m\rbrace`$ with each $`S_i \subseteq U`$, **find** a collection $`\mathcal{C} \subseteq \mathcal{S}`$ with **as few sets as possible** that covers every element:

```math
\bigcup_{S \in \mathcal{C}} S = U.
```

- **Decision version:** can $`U`$ be covered with at most $`k`$ of the sets?
- **Verification:** take the union of the proposed sets and compare it with $`U`$.
- **Brute force:** $`2^m`$ collections.
- **Example:** choosing the fewest locations for fire stations so that every neighborhood is within reach of at least one.

### 5.5 Maximum clique

**Given** a graph, **find** the largest set of nodes in which **every pair** is directly connected (a complete subgraph, or **clique**).

- **Decision version:** is there a clique with at least $`k`$ nodes?
- **Verification:** check that every pair of proposed nodes is connected, in $`O(k^2)`$.
- **Brute force:** $`\binom{n}{k}`$ sets of $`k`$ nodes for each $`k`$.
- **Course link:** in a social network, a clique is a group of people who all know each other. Finding cliques is part of community detection (LRU 10.3.1).

### 5.6 Subset sum

**Given** a list of integers (positive and negative allowed), **find** a **nonempty** subset whose elements sum to 0.

- A common equivalent form gives positive integers and a target value $`T`$, and asks for a subset summing exactly to $`T`$.
- **Verification:** add up the proposed subset.
- **Brute force:** $`2^n`$ subsets.
- Like knapsack, it has a pseudo-polynomial DP, which is fast only when the numbers involved are small.

### Summary of the six problems

| Problem | Input | Goal | Brute force tries |
|---|---|---|---|
| TSP | $`n`$ points, distances | Shortest tour through all points | $`(n-1)!/2`$ tours |
| Hamiltonian path | Graph with $`n`$ nodes | Path visiting every node once | up to $`n!`$ orderings |
| Knapsack | $`n`$ items, capacity $`W`$ | Most valuable subset within capacity | $`2^n`$ subsets |
| Set cover | Universe $`U`$, $`m`$ subsets | Fewest subsets covering $`U`$ | $`2^m`$ collections |
| Maximum clique | Graph with $`n`$ nodes | Largest fully connected node set | up to $`2^n`$ node sets |
| Subset sum | $`n`$ integers | Nonempty subset summing to 0 | $`2^n`$ subsets |

In all six, a proposed solution is easy to check, which places them in NP, but no known algorithm finds one in polynomial time.

---

## 6. What to do with a hard problem

NP-completeness doesn't make a problem disappear. Delivery routes still have to be planned. When we must solve an NP-complete problem, there are two main approaches, covered in **P02L05** (Notes 6.2):

- **Approximation algorithms** run in polynomial time and **guarantee** a solution within a known factor of the optimum.
- **Heuristics** are simple, natural methods that often work well in practice but **don't guarantee** anything.

Besides these, an exact exponential-time algorithm can still be practical when instances are small, or when the instances that arise in practice happen to be easy (Section 4.4).

---

## Glossary

| Term | Meaning |
|---|---|
| Polynomial time | Worst-case running time $`O(n^k)`$ for a constant $`k`$, where $`n`$ is the input size in bits |
| Pseudo-polynomial time | Polynomial in the numeric values in the input, but exponential in their bit length |
| Undecidable problem | A problem no algorithm can solve, such as the halting problem |
| Decision problem | A problem with a yes/no answer |
| Certificate (witness) | A proposed solution that a verifier checks |
| P | Problems solvable in polynomial time |
| NP | Problems whose proposed solutions can be verified in polynomial time ("nondeterministic polynomial") |
| P versus NP | The open question of whether P = NP |
| Polynomial-time reduction $`P_1 \le_p P_2`$ | A polynomial-time transformation of $`P_1`$ instances into $`P_2`$ instances that preserves the answer |
| NP-complete | In NP, and every NP problem reduces to it |
| NP-hard | Every NP problem reduces to it; it need not be in NP |
| SAT | Whether a Boolean formula can be made true; the first problem proved NP-complete (Cook–Levin) |
| Worst-case hardness | Hard on some instances, not necessarily on all |

---

## Key takeaways

1. **Polynomial time** is the standard for "efficient," with input size measured in **bits**.
2. **P** contains problems we can **solve** quickly; **NP** contains problems whose solutions we can **check** quickly. **P ⊆ NP**.
3. Whether **P = NP** is open, and most researchers believe **P ≠ NP**.
4. A **reduction** $`P_1 \le_p P_2`$ shows $`P_2`$ is at least as hard as $`P_1`$. To prove a problem hard, reduce a known hard problem **to** it.
5. **NP-complete** problems are the hardest in NP. A polynomial-time algorithm for **one** would solve **all** of NP, which is why they're believed to have none.
6. **NP-hard** problems are at least that hard but needn't be in NP. **NP-complete = NP-hard ∩ NP**.
7. NP-hardness is about the **worst case**, and recognizing it tells you to switch to **approximation algorithms or heuristics** (P02L05).

---

## Self-check questions

1. What does "polynomial time" mean, and why is input size measured in bits?
2. Explain the difference between P and NP using Sudoku.
3. Why is every problem in P also in NP?
4. Does NP stand for "not polynomial"? Explain.
5. What does $`P_1 \le_p P_2`$ allow you to conclude if (a) $`P_2`$ has a polynomial-time algorithm, (b) $`P_1`$ is known to be NP-complete?
6. Show that sorting reduces to finding the maximum.
7. A classmate says: "I reduced my problem Q to SAT, so Q is NP-complete." What's wrong with this argument?
8. What would follow if someone found a polynomial-time algorithm for set cover?
9. What's the difference between NP-complete and NP-hard? Give an example of a problem that's NP-hard but stated in a form that isn't NP-complete.
10. The knapsack DP runs in $`O(nW)`$. Why doesn't this prove P = NP?
11. TSP is NP-complete. Does that mean every TSP instance is hard to solve?
12. For each problem, describe how to verify a proposed solution: maximum clique; set cover; subset sum.

---

## Answers

1. The worst-case running time is $`O(n^k)`$ for some constant $`k`$, where $`n`$ is the input size. Size is measured in bits because that's how much information the input actually contains. A number with value $`W`$ takes only about $`\log_2 W`$ bits, so an algorithm running in time proportional to $`W`$ is exponential in the input size.
2. Checking a filled-in Sudoku is easy: verify each row, column, and block, which takes $`O(n^2)`$ for a generalized grid. So Sudoku is in **NP**. Finding a solution may be hard, and no polynomial-time algorithm for generalized Sudoku is known, so it's not known to be in **P**.
3. To verify a proposed solution of a problem in P, solve the problem in polynomial time and compare the result with the proposal.
4. No. NP means **nondeterministic polynomial time**, from an equivalent definition using a theoretical machine that guesses and then verifies. Every problem in P is in NP, so "not polynomial" would be wrong.
5. (a) $`P_1`$ also has a polynomial-time algorithm: transform, then solve. (b) $`P_2`$ is **NP-hard**, at least as hard as an NP-complete problem. If $`P_2`$ is also in NP, it's NP-complete.
6. Repeatedly find the maximum, move it to the end, and remove it from the remaining numbers. After $`n`$ calls to the maximum routine, the numbers are sorted. A polynomial number of calls to a polynomial-time routine is polynomial.
7. The reduction is in the wrong direction. $`Q \le_p`$ SAT only shows that SAT is at least as hard as Q, which is true even for easy problems. To show Q is NP-hard, a known NP-complete problem (such as SAT) must be reduced **to** Q. And to be NP-complete, Q must also be shown to be in NP.
8. Set cover is NP-complete, so every problem in NP would be solvable in polynomial time: **P = NP**. TSP, knapsack, clique, and all other NP-complete problems would become polynomial-time solvable.
9. NP-complete problems must be in NP (and are decision problems). NP-hard problems need only be at least as hard as everything in NP, and can be harder or be optimization problems. Example: "find the **shortest** TSP tour" is NP-hard; its decision version, "is there a tour of length at most $`L`$?", is NP-complete.
10. $`O(nW)`$ is **pseudo-polynomial**: polynomial in the value $`W`$ but exponential in its $`\log_2 W`$ bits. It isn't a polynomial-time algorithm in the input size.
11. No. NP-completeness is about the **worst case**: no known algorithm handles **every** instance in polynomial time. Many practical instances are easy, but there's no guarantee that all will be.
12. **Maximum clique:** check that every pair of the proposed nodes is connected by an edge, and count them. **Set cover:** compute the union of the proposed sets, compare it with $`U`$, and count the sets. **Subset sum:** check the subset is nonempty and add up its elements.

---

## Connections to later lessons

| Topic in this lesson | Developed in |
|---|---|
| What to do with NP-hard problems | P02L05 (approximation algorithms and heuristics) |
| Pseudo-polynomial knapsack DP | P02L08 (dynamic programming; DP notebook, Section 4) |
| Lower bounds versus upper bounds | P04L12 (sorting lower bound) |
| NP-hardness of exact k-means | P05L16 (the k-means optimization problem) |
| Heuristics for k-means | P05L17 (Lloyd's algorithm, k-means++) |
| An NP-hard problem solved exactly in a special case | P06L18 (1D k-means with DP) |
