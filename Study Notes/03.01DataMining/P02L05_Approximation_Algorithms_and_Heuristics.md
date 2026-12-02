# P02L05 · Approximation Algorithms and Heuristics

**Part 2:** Distances and dynamic programming · **Lesson:** 05 of 23 · **Date:** October 8
**Readings:** Professor's notes (Anagnostopoulos, *Some Basic Computer-Science Concepts for Data Scientists*), Section 6.2
**Previous:** P01L04, Computational complexity · **Next:** P02L06, Distance measures

---

## Learning objectives

After this lesson you should be able to:

1. Explain why NP-hard problems still have to be solved in practice, and what the options are.
2. Define an **approximation algorithm** and its **approximation ratio**, for minimization and maximization problems.
3. Explain how an algorithm can guarantee closeness to an optimum **it never computes**.
4. Describe and analyze three approximation algorithms: the **2-approximation for metric TSP**, **greedy set cover**, and a **2-approximation for knapsack**.
5. Define a **heuristic**, and distinguish **constructive** heuristics from **local search**.
6. Explain **local optima**, and how **metaheuristics** (simulated annealing, tabu search, ant colony optimization) try to escape them.
7. Choose between exact algorithms, approximation algorithms, and heuristics for a given situation.

---

## 1. The situation: hard problems we still have to solve

P01L04 showed that many important problems are **NP-hard**: unless P = NP, no algorithm solves them **optimally** in polynomial time on **every** instance. But the problems don't go away. A delivery company such as DHL still has to plan routes every day, which is TSP.

When a problem is NP-hard, we have to give up at least one of three things we'd normally want:

| What we want | What we give up | Approach |
|---|---|---|
| Optimal solution, every instance | Polynomial time | **Exact** algorithm (exponential time; fine for small instances) |
| Polynomial time, every instance | Optimality, but with a **guarantee** | **Approximation algorithm** |
| Polynomial time, good solutions in practice | Any guarantee | **Heuristic** |

The notes focus on the second and third approaches. Both run in polynomial time; they differ in what they promise about the quality of the result.

---

## 2. Approximation algorithms

### 2.1 Definition

An **approximation algorithm** runs in polynomial time and returns a solution **guaranteed** to be within a known factor of the optimum, on **every** instance.

Write $`\text{OPT}`$ for the value of an optimal solution and $`\text{ALG}`$ for the value of the algorithm's solution. The algorithm has **approximation ratio** $`\alpha \ge 1`$, and is called an **$`\alpha`$-approximation**, if on every instance:

| Problem type | Guarantee | Example |
|---|---|---|
| **Minimization** (cost) | $`\text{ALG} \le \alpha \cdot \text{OPT}`$ | A 1.5-approximation for TSP returns a tour at most 50% longer than the shortest one. |
| **Maximization** (value) | $`\text{ALG} \ge \text{OPT} / \alpha`$ | A 2-approximation for knapsack returns at least half the best possible value. |

The closer $`\alpha`$ is to 1, the better. $`\alpha = 1`$ would mean always optimal.

### 2.2 How can we guarantee closeness to an unknown optimum?

The optimum is exactly what we can't compute, so how can an algorithm promise to be within a factor of it? The standard technique (a complement to the notes) is to use a **bound on OPT that is easy to compute**:

1. Find a quantity $`B`$ that can be computed in polynomial time and satisfies $`B \le \text{OPT}`$ (for minimization). $`B`$ is a **lower bound** on the optimum.
2. Show the algorithm's solution costs at most $`\alpha \cdot B`$.
3. Then $`\text{ALG} \le \alpha \cdot B \le \alpha \cdot \text{OPT}`$.

We never learn $`\text{OPT}`$, but we're sandwiched against it. Each algorithm below uses a different bound.

### 2.3 Example: metric TSP

**Metric TSP** is TSP where the distances satisfy the **triangle inequality**:
```math
d(a, c) \le d(a, b) + d(b, c) \quad \text{for all points } a, b, c.
```
Going directly is never longer than making a detour. Road distances and straight-line distances satisfy this. (It's one of the metric axioms, P02L06.)

The notes mention approximation algorithms for this case guaranteeing a tour at most **50% worse** than the optimum, a 1.5-approximation. That's **Christofides' algorithm** (1976). Its proof is beyond this course, but a simpler **2-approximation** shows exactly how such guarantees work.

**The algorithm (double-tree method):**
1. Compute a **minimum spanning tree** (MST) of the points: the cheapest set of edges connecting all points without cycles. This takes polynomial time.
2. Walk around the tree, traversing every edge **twice** (once in each direction), like tracing the outline of the tree with a finger. This walk visits every point and has length $`2 \cdot \text{MST}`$.
3. **Shortcut**: follow the walk, but skip any point already visited, jumping directly to the next new one. Return to the start at the end.

**The guarantee.**
- **Lower bound:** $`\text{MST} \le \text{OPT}`$. Removing one edge from the optimal tour leaves a path through all points, which is a spanning tree. That tree costs at least as much as the *minimum* spanning tree, and less than the full tour (since edge lengths are non-negative).
- **The walk** costs exactly $`2 \cdot \text{MST}`$.
- **Shortcutting** never increases the length, **by the triangle inequality**: jumping directly from $`a`$ to $`c`$ costs at most the detour $`a \to b \to c`$.

So $`\text{ALG} \le 2 \cdot \text{MST} \le 2 \cdot \text{OPT}`$. The tour is at most twice the optimum, on every instance.

**Without the triangle inequality, no guarantee is possible.** For general TSP, there's no $`\alpha`$-approximation for **any** constant $`\alpha`$, unless P = NP. The proof uses the reduction from P01L04 with a twist: give edges of the graph distance 1, and non-edges a huge distance such as $`\alpha n + 1`$. If the graph has a Hamiltonian cycle, the optimal tour costs $`n`$; if not, every tour uses at least one huge edge and costs more than $`\alpha n`$. An $`\alpha`$-approximation would therefore distinguish the two cases, and solve the NP-complete Hamiltonian cycle problem in polynomial time. So the triangle inequality isn't a technicality: it's what makes approximation possible.

### 2.4 Example: greedy set cover

Set cover (P01L04, Section 5.4): cover a universe $`U`$ of $`n`$ elements using as few of the given subsets as possible.

**Greedy algorithm:** repeatedly pick the set that covers the **most not-yet-covered elements**, until everything is covered.

**Guarantee:** greedy is an $`H_n`$-approximation, where $`H_n = 1 + \frac12 + \dots + \frac1n \approx \ln n`$ is the harmonic number (P01L03, Section 8.1). So greedy uses at most about $`\ln n`$ times as many sets as the optimum. Remarkably, this is essentially the best possible: doing significantly better in polynomial time is known to be impossible unless P = NP.

**Worked example: greedy isn't optimal.** $`U = \lbrace 1, 2, 3, 4, 5, 6\rbrace`$, with sets
```math
A = \lbrace 1, 2, 3\rbrace , \qquad B = \lbrace 4, 5, 6\rbrace , \qquad C = \lbrace 1, 2, 4, 5\rbrace .
```
- Greedy first picks $`C`$, because it covers 4 new elements.
- Elements 3 and 6 remain. $`A`$ covers 3, and $`B`$ covers 6, so greedy needs both.
- **Greedy uses 3 sets** ($`C`$, $`A`$, $`B`$). **The optimum uses 2** ($`A`$, $`B`$).

Greedy is still within its guarantee here, but it shows that the locally best choice ("cover the most now") can be globally wasteful.

### 2.5 Example: a 2-approximation for knapsack

Knapsack (P01L04, Section 5.3) is a maximization problem.

**The natural greedy algorithm** sorts items by **value per unit of weight** ($`v_i / w_i`$) and adds them in that order while they fit. On its own, it can be arbitrarily bad. Take two items: item 1 with weight 1 and value 2 (ratio 2), and item 2 with weight $`W`$ and value $`W`$ (ratio 1). Greedy takes item 1 first, and then item 2 no longer fits. It gets value 2, while the optimum is $`W`$.

**The fix:** run greedy, and also consider taking just the **single most valuable item** that fits. Return the better of the two. This is a **2-approximation**: it always gets at least half the optimal value.

*Why (sketch):* greedy fills the knapsack in ratio order until the first item that doesn't fit. Greedy's items plus that one item would be worth at least $`\text{OPT}`$ (they're the best "value per weight" a full knapsack could hold). So either greedy's part or that single item is worth at least $`\text{OPT}/2`$, and the algorithm returns something at least as good as the larger of the two.

**Worked example** (the instance from your DP notebook): weights $`(10, 20, 30)`$, values $`(60, 100, 120)`$, capacity 50. Ratios are 6, 5, and 4.
- Greedy by ratio takes item 1 (weight 10), then item 2 (total weight 30). Item 3 (weight 30) doesn't fit in the remaining 20. Value: **160**.
- Best single item: item 3, value 120.
- The algorithm returns **160**. The optimum (found by the DP) is **220**, and $`160 \ge 220 / 2`$, as guaranteed.

> **Complement.** Knapsack can be approximated much better: for any $`\varepsilon > 0`$, there's an algorithm that achieves value at least $`(1 - \varepsilon)\,\text{OPT}`$ in time polynomial in $`n`$ and $`1/\varepsilon`$. It **rounds the values** to a coarser scale and then runs a DP like the one in your notebook. This is called a **fully polynomial-time approximation scheme** (FPTAS).

### 2.6 The downside of approximation algorithms

The notes point out an important practical limitation. Approximation algorithms are a rich area of theoretical computer science, but some of them, though polynomial, are **impractical**: their running time is a polynomial with a **very high exponent**, which makes them interesting mainly from a theoretical point of view.

This varies a lot between algorithms. Greedy set cover and the double-tree TSP method are simple and fast. Others, especially schemes achieving ratios very close to 1, can have running times like $`O(n^{1/\varepsilon})`$, which becomes unusable as $`\varepsilon`$ shrinks. And even a fast approximation algorithm only promises its worst-case factor. On a particular instance, a heuristic may find a much better solution.

---

## 3. Heuristics

### 3.1 Definition

A **heuristic** is typically a **simple, natural** algorithm that attempts to solve a problem. Heuristics are usually:
- **easy to implement**, and
- **effective in practice**, often returning good solutions.

Their main downside is that they provide **no guarantee** on the quality of the solution. A heuristic may do very well on most instances and badly on a few, and we can't tell in advance which.

### 3.2 Constructive heuristics

A **constructive** heuristic builds a solution step by step, making a sensible choice at each step and never undoing it. Greedy algorithms are the typical example.

**Nearest neighbor for TSP:** start at any point, and repeatedly move to the **nearest unvisited point**. Return to the start at the end.
- It's fast, $`O(n^2)`$, and often gives reasonable tours.
- But it has no constant-factor guarantee, even for metric TSP. Early choices that look cheap can force very long legs at the end, when the only remaining points are far away.

Greedy set cover (Section 2.4) is also a greedy constructive method. It's the uncommon case where a simple greedy rule happens to come with a proven guarantee, which is what makes it an approximation algorithm and not just a heuristic.

### 3.3 Local search

**Local search** starts from some solution and repeatedly **improves** it by making small changes:

1. Start with a solution, for example from a constructive heuristic, or a random one.
2. Look at its **neighbors**: solutions obtained by a small change.
3. If some neighbor is better, move to it. Repeat.
4. Stop when no neighbor is better.

What counts as a "small change" defines the **neighborhood**. For TSP, a standard choice is the **2-opt move**: remove two edges of the tour and reconnect the two resulting paths the other way, which reverses a section of the tour. Whenever the tour crosses itself, a 2-opt move that removes the crossing makes it shorter (in the plane, by the triangle inequality).

### 3.4 Local optima

Local search stops at a **local optimum**: a solution that no neighbor improves. That's generally **not** the **global optimum**, the best solution overall.

The picture to keep in mind is a landscape of hills and valleys, where we're looking for the lowest point (for minimization). Local search only ever walks downhill, so it ends in whichever valley it started near. That valley may be much higher than the deepest one.

> **Course link.** **Lloyd's algorithm for k-means** (P05L17) is a local search. Each step reassigns points to their nearest center and recomputes the centers, and the objective never gets worse. It stops at a local optimum, which depends on the starting centers. That's why the initialization matters, and why **k-means++** (P05L17) chooses the starting centers carefully. In fact, k-means++ comes with a guarantee: its expected cost is within a factor $`O(\log k)`$ of the optimum, which makes it an approximation algorithm in expectation.

### 3.5 Metaheuristics

**Metaheuristics** are generic strategies for optimization problems, not tied to one specific problem. Most of them are ways to **escape local optima**, so the search explores more of the landscape. The notes mention several:

| Metaheuristic | Idea | How it escapes local optima |
|---|---|---|
| **Local search** | Move to a better neighbor until none exists | It doesn't. That's the baseline the others improve on. |
| **Random restarts** (complement) | Run local search many times from different random starting points; keep the best result | Different starts lead to different valleys. |
| **Simulated annealing** | Inspired by statistical physics: the slow cooling of metals lets atoms settle into a low-energy structure | Sometimes accepts a **worse** neighbor. A move that worsens the cost by $`\Delta > 0`$ is accepted with probability $`e^{-\Delta / T}`$, where the **temperature** $`T`$ starts high and gradually decreases. Early on, the search wanders widely; as $`T`$ drops, it settles into a good valley. |
| **Tabu search** | Always move to the best neighbor, even if it's worse | Keeps a **tabu list** of recent moves that are forbidden for a while, so the search can't immediately fall back into the local optimum it just left. |
| **Ant colony optimization** | Inspired by ants marking good paths with pheromone | Many simulated "ants" build solutions at random, biased toward choices marked by **pheromone**. Good solutions deposit more pheromone, so good choices become more likely over time, while randomness keeps exploring. |

Others you may meet include **genetic algorithms**, which combine and mutate a population of solutions.

**All metaheuristics share the trade-off of heuristics:** they're flexible, widely applicable, and often find excellent solutions, but they come with no guarantee on quality and usually require tuning parameters (the cooling schedule, the length of the tabu list, and so on).

---

## 4. Choosing an approach

| Approach | Running time | Quality guarantee | Typical use |
|---|---|---|---|
| **Exact algorithm** | Exponential (worst case) | Optimal | Small instances; when optimality is essential |
| **Exact algorithm for a special case** | Polynomial | Optimal (for that case) | When instances have special structure, such as 1D k-means with DP (P06L18) |
| **Approximation algorithm** | Polynomial | Within factor $`\alpha`$ of the optimum, always | When a worst-case guarantee matters |
| **Constructive heuristic** | Polynomial, usually fast | None | Quick initial solutions |
| **Local search / metaheuristic** | Polynomial per step; run as long as allowed | None | Large real instances; often the best solutions in practice |

In practice these are often **combined**. A constructive heuristic or an approximation algorithm produces a starting solution, and local search or a metaheuristic improves it. The approximation algorithm's guarantee still holds, since improvement can only make the solution better.

---

## Glossary

| Term | Meaning |
|---|---|
| Approximation algorithm | Polynomial-time algorithm with a guaranteed bound on solution quality |
| Approximation ratio $`\alpha`$ | Minimization: $`\text{ALG} \le \alpha\,\text{OPT}`$; maximization: $`\text{ALG} \ge \text{OPT}/\alpha`$ |
| $`\alpha`$-approximation | An approximation algorithm with ratio $`\alpha`$ |
| Lower bound on OPT | An easily computed quantity that is at most the optimal cost, used to prove guarantees |
| Triangle inequality | $`d(a, c) \le d(a, b) + d(b, c)`$ |
| Metric TSP | TSP with distances satisfying the triangle inequality |
| Minimum spanning tree (MST) | Cheapest set of edges connecting all points without cycles |
| Christofides' algorithm | A 1.5-approximation for metric TSP |
| FPTAS | An approximation scheme achieving ratio $`1 + \varepsilon`$ in time polynomial in $`n`$ and $`1/\varepsilon`$ |
| Heuristic | Simple, practical algorithm with no quality guarantee |
| Constructive heuristic | Builds a solution step by step without undoing choices (e.g., nearest neighbor) |
| Local search | Repeatedly moves to a better neighboring solution |
| Neighborhood | The set of solutions reachable by one small change |
| 2-opt | TSP move that removes two edges and reconnects the tour the other way |
| Local optimum | A solution no neighbor improves |
| Global optimum | The best solution overall |
| Metaheuristic | A generic search strategy, usually designed to escape local optima |
| Simulated annealing | Accepts worsening moves with probability $`e^{-\Delta/T}`$, with decreasing temperature $`T`$ |
| Tabu search | Forbids recently used moves to avoid cycling back to local optima |
| Ant colony optimization | Builds solutions guided by pheromone reinforced by good solutions |

---

## Key takeaways

1. NP-hard problems must still be solved. Without P = NP, we give up **optimality**, **polynomial time**, or **guarantees**.
2. An **$`\alpha`$-approximation** runs in polynomial time and is always within a factor $`\alpha`$ of the optimum.
3. Guarantees are proved with an **easily computed bound on OPT**: for metric TSP, $`\text{MST} \le \text{OPT}`$ gives a 2-approximation.
4. Problem structure matters. Metric TSP can be approximated, but general TSP **can't** be approximated within any constant unless P = NP.
5. Some approximation algorithms are simple and fast. Others are polynomial but **impractical** because of very high exponents.
6. **Heuristics** are simple and often effective, but **guarantee nothing**. **Local search** stops at **local optima**.
7. **Metaheuristics** (simulated annealing, tabu search, ant colony) try to escape local optima. **Lloyd's k-means** is a local search, which is why initialization (k-means++) matters.

---

## Self-check questions

1. State the definition of an $`\alpha`$-approximation for a minimization problem and for a maximization problem.
2. How can an approximation algorithm guarantee a bound relative to OPT without ever computing OPT?
3. In the double-tree algorithm for metric TSP, why is $`\text{MST} \le \text{OPT}`$? Where exactly is the triangle inequality used?
4. Why can't general TSP (without the triangle inequality) have a constant-factor approximation unless P = NP?
5. Run greedy set cover on $`U = \lbrace 1, \dots, 6\rbrace`$ with $`A = \lbrace 1, 2, 3\rbrace`$, $`B = \lbrace 4, 5, 6\rbrace`$, $`C = \lbrace 1, 2, 4, 5\rbrace`$. How many sets does it use, and what is the optimum?
6. Why is greedy-by-ratio alone a bad approximation for knapsack, and how does adding the "best single item" option fix it?
7. What's the difference between an approximation algorithm and a heuristic? Is greedy set cover a heuristic or an approximation algorithm?
8. What's a local optimum, and why does plain local search get stuck in one?
9. In simulated annealing, what happens to the probability of accepting a worse move when the temperature is high, and when it's low?
10. Why is Lloyd's algorithm for k-means an example of local search, and what does that imply about its result?
11. A company must route 50,000 deliveries every night and wants good routes quickly. Which approach would you recommend, and why?

---

## Answers

1. **Minimization:** $`\text{ALG} \le \alpha \cdot \text{OPT}`$ on every instance. **Maximization:** $`\text{ALG} \ge \text{OPT}/\alpha`$ on every instance. In both cases $`\alpha \ge 1`$, and the algorithm runs in polynomial time.
2. It uses a quantity that is easy to compute and is a bound on OPT (a lower bound, for minimization). Showing that $`\text{ALG}`$ is at most $`\alpha`$ times that bound gives $`\text{ALG} \le \alpha \cdot \text{OPT}`$.
3. Removing one edge from the optimal tour leaves a spanning path, which is a spanning tree, so it costs at least $`\text{MST}`$, and it costs at most $`\text{OPT}`$. The triangle inequality is used in **shortcutting**: skipping already-visited points replaces a detour $`a \to b \to c`$ with the direct jump $`a \to c`$, which is no longer.
4. Give graph edges distance 1 and non-edges a huge distance (more than $`\alpha n`$). If the graph has a Hamiltonian cycle, the optimal tour costs $`n`$; otherwise every tour costs more than $`\alpha n`$. An $`\alpha`$-approximation would tell the two cases apart, solving Hamiltonian cycle (NP-complete) in polynomial time.
5. Greedy picks $`C`$ (4 new elements), then needs $`A`$ (for 3) and $`B`$ (for 6): **3 sets**. The optimum is **2** ($`A`$ and $`B`$).
6. Greedy by ratio can take a small, high-ratio item that blocks a large, valuable one, giving an arbitrarily small fraction of the optimum. Taking the better of greedy and the single most valuable item guarantees at least $`\text{OPT}/2`$, because greedy's items plus the first item that didn't fit are worth at least $`\text{OPT}`$, so one of the two parts is worth at least half.
7. An approximation algorithm has a **proven** worst-case guarantee; a heuristic doesn't. Greedy set cover is an **approximation algorithm**, because it has a proven $`H_n \approx \ln n`$ guarantee, even though it's also a simple greedy method.
8. A local optimum is a solution that no neighboring solution improves. Plain local search only accepts improving moves, so once it reaches a local optimum it has no move left, even if much better solutions exist elsewhere.
9. At **high** temperature, $`e^{-\Delta/T}`$ is close to 1, so worse moves are often accepted and the search explores widely. At **low** temperature, it's close to 0, so worse moves are rarely accepted and the search behaves like plain local search, settling into a valley.
10. Each step (reassigning points, recomputing centers) never increases the objective, and the algorithm stops when no step improves it. That's local search, so it ends at a **local optimum** that depends on the starting centers, not necessarily the best clustering. This is why careful initialization (k-means++) matters.
11. A **constructive heuristic** (such as nearest neighbor) for a fast initial solution, improved by **local search or a metaheuristic** (2-opt, simulated annealing) within the available time. Exact methods are hopeless at this size. A worst-case approximation guarantee is less important than getting very good routes in practice, which is what heuristics deliver.

---

## Connections to later lessons

| Topic in this lesson | Developed in |
|---|---|
| Triangle inequality | P02L06 (metric axioms for distance measures) |
| DP-based approximation (knapsack FPTAS) | P02L08 (dynamic programming; DP notebook, Section 4) |
| Optimization objectives in data mining | P05L16 (the k-means objective, NP-hard) |
| Local search and local optima | P05L17 (Lloyd's algorithm) |
| An initialization with an approximation guarantee | P05L17 (k-means++) |
| Exact solution of a special case | P06L18 (1D k-means with DP) |
