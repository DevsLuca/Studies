# P02L07 · Edit Distance

**Part 2:** Distances and dynamic programming · **Lesson:** 07 of 23 · **Date:** October 12
**Readings:** Leskovec, Rajaraman, Ullman, *Mining of Massive Datasets* (LRU), Section 3.5.5 · Aggarwal, *Data Mining: The Textbook*, Sections 3.4.2.1–3.4.2.2
**Previous:** P02L06, Distance measures · **Next:** P02L08, Dynamic programming (see the DP notebook)

> **How this lesson relates to the DP notebook.** This summary treats edit distance and LCS as **distance and similarity measures**: what they are, how they relate, and when to use them. The full **dynamic programming** treatment (recurrence proofs, filling the table, complexity, and code) is in the DP notebook, Sections 6 (LCS) and 7 (edit distance), which covers P02L08.

---

## Learning objectives

After this lesson you should be able to:

1. Explain why strings need a distance measure beyond Hamming distance.
2. Define **edit distance** as used in class (insertions and deletions only), and compute it on small examples.
3. Explain why edit distance is a **metric**.
4. Distinguish a **subsequence** from a **substring**, and define the **longest common subsequence** (LCS).
5. State and prove the identity $`\text{ED}(x, y) = |x| + |y| - 2\,|\text{LCS}(x, y)|`$, and use it to compute edit distance.
6. Describe Aggarwal's **general edit distance** (Levenshtein, with replacements and weighted costs), and explain how it relates to the class definition.
7. Choose between Hamming distance, edit distance, and LCS for a given task.

---

## 1. Why strings need their own distance

Strings are **discrete sequences** (P01L02): ordered symbols, such as words, DNA, or event logs. Two strings can differ in length, and the "same" content can appear at **shifted positions**.

P02L06's Hamming distance compares strings **position by position**, which fails in both situations:
- It isn't defined for strings of **different lengths**.
- It overreacts to **shifts**. "abcd" and "bcda" differ in all 4 positions, so their Hamming distance is 4, the maximum, even though removing the "a" from the front and adding it at the end turns one into the other.

Edit distance fixes both problems by allowing **insertions and deletions** anywhere in the string. As Aggarwal puts it, in discrete sequences there's usually **no one-to-one mapping between positions**, so a distance must be allowed to align the strings flexibly.

---

## 2. Edit distance: the class definition

> **Definition.** The **edit distance** $`\text{ED}(x, y)`$ between strings $`x`$ and $`y`$ is the **minimum** number of single-character **insertions** and **deletions**, at any positions, needed to transform $`x`$ into $`y`$.

This is the definition used in LRU (3.5.5) and in your professor's notes (8.1). It's also the one examined in the course's DP lesson.

### 2.1 Examples

**Example 1.** $`x = \text{abcde}`$, $`y = \text{acfdeg}`$.
- Delete **b**: abcde → acde
- Insert **f** after c: acde → acfde
- Insert **g** at the end: acfde → acfdeg

That's 3 operations. Fewer isn't possible ($`y`$ contains f and g, which $`x`$ doesn't, so at least two insertions are needed, and $`x`$ contains b, which $`y`$ doesn't, so at least one deletion). So $`\text{ED}(x, y) = 3`$.

**Example 2 (from the notes).** $`\text{ED}(\text{ALGORITHMS}, \text{LOGARITHM}) = 5`$: delete A, O, and S, and insert O and A in the right places.

**Example 3 (from the notes).** $`\text{ED}(\text{AMNESTY}, \text{HAMLET}) = 5`$. This is the example worked through in the DP table (notes, Figure 19).

### 2.2 Bounds

Two simple bounds help check answers:
- **Upper bound:** $`\text{ED}(x, y) \le |x| + |y|`$. You can always delete every character of $`x`$ and then insert every character of $`y`$. For ALGORITHMS and LOGARITHM, that's 19 operations, as the notes mention, far more than the optimum of 5.
- **Lower bound:** $`\text{ED}(x, y) \ge \big|\,|x| - |y|\,\big|`$. Each operation changes the length by exactly 1, and the length has to change from $`|x|`$ to $`|y|`$.

Several different sequences of operations can achieve the minimum. The edit distance is the **minimum count**, not a particular sequence.

---

## 3. Edit distance is a metric

The notes state that edit distance satisfies all the properties of a distance function (P02L06). Each axiom has a short argument:

| Axiom | Argument |
|---|---|
| **Non-negativity** | It counts operations, so it's never negative. |
| **Identity** | $`\text{ED}(x, y) = 0`$ means no operations are needed, so $`x = y`$. |
| **Symmetry** | Reverse any sequence of edits: each deletion becomes an insertion and vice versa, turning $`y`$ back into $`x`$ with the same number of operations. |
| **Triangle inequality** | $`\text{ED}(x, y) \le \text{ED}(x, z) + \text{ED}(z, y)`$: one way to turn $`x`$ into $`y`$ is to turn $`x`$ into $`z`$ and then $`z`$ into $`y`$, so the minimum can't be larger. |

Strings have no meaningful "average," so edit distance defines a **non-Euclidean** space (P02L06). That matters for clustering: strings can be clustered with methods that need only distances, such as hierarchical clustering (P05L15), but not with k-means, which needs centroids.

---

## 4. Computing edit distance through the LCS

### 4.1 Subsequences and substrings

> A **subsequence** of a string is a sequence of its symbols taken **in the same order**, but **not necessarily contiguous**. A **substring** must be **contiguous**.

**Example (from Aggarwal).** Take $`x = \text{agbfcgdhei}`$ and $`y = \text{afbgchdiei}`$.
- "ei" is a **substring** of both, and therefore also a subsequence.
- "abcde" and "fgi" are **subsequences** of both, but **not** substrings: their letters are spread out.

### 4.2 The longest common subsequence

> The **longest common subsequence** $`\text{LCS}(x, y)`$ is a longest string that is a subsequence of both $`x`$ and $`y`$.

Unlike edit distance, the LCS is a **similarity** measure: **longer** means **more similar**.

| Strings | An LCS | Length |
|---|---|---|
| abcde, acfdeg | acde | 4 |
| ALGORITHMS, LOGARITHM | LGRITHM | 7 |
| AMNESTY, HAMLET | AMET | 4 |

An LCS isn't always unique, but its **length** is. LRU's example: $`x = \text{aba}`$ and $`y = \text{bab}`$ have **two** LCSs, "ab" and "ba," each obtained by deleting one symbol from each string. Both have length 2, so $`\text{ED} = 3 + 3 - 2 \cdot 2 = 2`$ (delete the first a, then insert b at the end). Similarly, for ALGORITHMS and LOGARITHM, LORITHM also has length 7.

LRU also notes how to be **sure** an LCS is the longest: for abcde and acfdeg, the LCS acde contains **every symbol that appears in both strings**, and those symbols happen to appear in the same order in both, so no common subsequence can be longer.

The number of subsequences of a string grows **exponentially** with its length ($`2^n`$ for a string of length $`n`$), so trying them all is hopeless. The LCS can nevertheless be computed in **polynomial time**, $`O(nm)`$, with dynamic programming (Section 4.4).

### 4.3 The key identity

> For the class definition of edit distance (insertions and deletions only):
> ```math
> \text{ED}(x, y) = |x| + |y| - 2\,|\text{LCS}(x, y)|
> ```

**Why it holds.** Consider any sequence of insertions and deletions turning $`x`$ into $`y`$. The characters of $`x`$ that are **never deleted** survive into $`y`$, in their original order. So they form a **common subsequence** $`z`$ of $`x`$ and $`y`$. Every other character of $`x`$ must be deleted, which is $`|x| - |z|`$ deletions. Every character of $`y`$ outside $`z`$ must be inserted, which is $`|y| - |z|`$ insertions. The total is
```math
\big(|x| - |z|\big) + \big(|y| - |z|\big) = |x| + |y| - 2|z|.
```

Conversely, any common subsequence $`z`$ gives a valid transformation with exactly that cost: keep $`z`$, delete the rest of $`x`$, insert the rest of $`y`$. So **minimizing the number of operations is the same as maximizing $`|z|`$**, and the minimum is reached at the LCS.

**Checking the examples:**

| $`x`$ | $`y`$ | $`\lvert x\rvert`$ | $`\lvert y\rvert`$ | $`\lvert\text{LCS}\rvert`$ | $`\text{ED} = \lvert x\rvert + \lvert y\rvert - 2\lvert\text{LCS}\rvert`$ |
|---|---|---|---|---|---|
| abcde | acfdeg | 5 | 6 | 4 | $`11 - 8 = 3`$ |
| ALGORITHMS | LOGARITHM | 10 | 9 | 7 | $`19 - 14 = 5`$ |
| AMNESTY | HAMLET | 7 | 6 | 4 | $`13 - 8 = 5`$ |

**A consequence:** $`|x| + |y| - \text{ED}(x, y) = 2\,|\text{LCS}|`$ is always **even**. If you compute an edit distance whose parity doesn't match $`|x| + |y|`$, there's an error.

LRU computes edit distance exactly this way: find the LCS, then apply the identity.

### 4.4 How the LCS is computed (overview)

Following Aggarwal (equation 3.21), let $`\text{LCS}(i, j)`$ be the LCS length of the first $`i`$ symbols of $`x`$ and the first $`j`$ symbols of $`y`$. Look at the last symbols:

- **They match:** it can't hurt to use the match, so $`\text{LCS}(i, j) = \text{LCS}(i-1, j-1) + 1`$.
- **They don't match:** at least one of them isn't part of the common subsequence, so drop one and keep the better result: $`\text{LCS}(i, j) = \max\big(\text{LCS}(i-1, j),\ \text{LCS}(i, j-1)\big)`$.

The boundary values are $`\text{LCS}(i, 0) = \text{LCS}(0, j) = 0`$. Filling the $`(n+1) \times (m+1)`$ table with a nested loop gives the answer in $`O(nm)`$ time.

> **Full treatment:** DP notebook, Section 6 (the proof of the recurrence, the table, and tracing back the subsequence).

### 4.5 How edit distance is computed directly (overview)

The class edit distance has its own recurrence (notes, Equation 1), with $`D(i, j)`$ the distance between the prefixes of length $`i`$ and $`j`$:
- **Last characters equal:** match them at no cost: $`D(i, j) = D(i-1, j-1)`$.
- **Different:** delete the last character of $`x`$, or insert the last character of $`y`$: $`D(i, j) = 1 + \min\big(D(i-1, j),\ D(i, j-1)\big)`$.
- **Base cases:** $`D(i, 0) = i`$ and $`D(0, j) = j`$.

A direct recursive implementation takes **exponential** time, because the same pairs of prefixes are recomputed many times. Filling a table bottom-up takes $`O(nm)`$.

> **Full treatment:** DP notebook, Section 7, and P02L08.

---

## 5. Aggarwal's general edit distance

### 5.1 Definition

Aggarwal (3.4.2.1) defines edit distance more generally. This is the version the syllabus explicitly warns about:

- There are **three** operations: **insertion**, **deletion**, and **replacement** (substituting one symbol for another).
- Each operation has its own **cost**.
- The edit distance is the **minimum total cost** of a sequence of operations turning $`x`$ into $`y`$.

Aggarwal calls this the **Levenshtein distance**. (Strictly, "Levenshtein distance" usually refers to the case where all three operations cost 1. Aggarwal uses the name for the weighted family as well.)

He also notes typical choices of costs:
- **Insertions and deletions** are usually given the **same** cost.
- **Replacements** are often given a **higher** cost than insertions or deletions.

### 5.2 Aggarwal's example

Take $`x = \text{ababababab}`$ and $`y = \text{bababababa}`$, over the alphabet {a, b}.
- One way: **replace every symbol** with the other. That costs 10 replacements.
- A cheaper way: **delete the first symbol** and **insert "a" at the end**. That's 1 deletion and 1 insertion.

The edit distance picks the cheapest transformation. Here the shift makes insertions and deletions far cheaper than replacements, and the class distance is also 2.

### 5.3 The recurrence

Let $`\text{Edit}(i, j)`$ be the minimum cost of transforming the first $`i`$ symbols of $`x`$ into the first $`j`$ symbols of $`y`$, and let $`I_{ij} = 0`$ if $`x_i = y_j`$ and $`1`$ otherwise. Consider what happens to the last symbol $`x_i`$:

1. **It's deleted:** cost $`\text{Edit}(i-1, j) + c_{\text{del}}`$.
2. **A symbol is inserted** at the end to match $`y_j`$: cost $`\text{Edit}(i, j-1) + c_{\text{ins}}`$.
3. **It's matched with $`y_j`$**, replaced if necessary: cost $`\text{Edit}(i-1, j-1) + I_{ij} \cdot c_{\text{rep}}`$. When the symbols are equal, no replacement cost is paid, but progress is still made.

```math
\text{Edit}(i, j) = \min \begin{cases} \text{Edit}(i-1, j) + c_{\text{del}} \\ \text{Edit}(i, j-1) + c_{\text{ins}} \\ \text{Edit}(i-1, j-1) + I_{ij} \cdot c_{\text{rep}} \end{cases}
```

**Base cases:** $`\text{Edit}(i, 0) = i \cdot c_{\text{del}}`$ ($`i`$ deletions) and $`\text{Edit}(0, j) = j \cdot c_{\text{ins}}`$ ($`j`$ insertions).

The same $`O(nm)`$ dynamic programming applies, as either a nested loop or a recursive program with memoization.

### 5.4 Symmetry

When $`c_{\text{ins}} \ne c_{\text{del}}`$, the general edit distance is **asymmetric**: $`\text{Edit}(x, y)`$ can differ from $`\text{Edit}(y, x)`$, because an insertion in one direction is a deletion in the other. It then violates the symmetry axiom and isn't a metric.

When $`c_{\text{ins}} = c_{\text{del}}`$ (the usual choice), it's **symmetric**: any sequence of edits from $`x`$ to $`y`$ can be reversed into one from $`y`$ to $`x`$ with the same cost.

### 5.5 How the general and class definitions relate

- **The class definition is a special case.** If $`c_{\text{rep}} \ge c_{\text{ins}} + c_{\text{del}}`$, a replacement is never cheaper than a deletion followed by an insertion, so replacements are never useful. With $`c_{\text{ins}} = c_{\text{del}} = 1`$ and $`c_{\text{rep}} \ge 2`$, the general distance **equals** the class edit distance.
- **With unit costs**, write $`\text{Lev}`$ for the distance with all three costs equal to 1. Allowing replacements can only lower the minimum, so $`\text{Lev}(x, y) \le \text{ED}(x, y)`$. And each replacement can be imitated by a deletion plus an insertion, so $`\text{ED}(x, y) \le 2\,\text{Lev}(x, y)`$. Together:
```math
\text{Lev}(x, y) \le \text{ED}(x, y) \le 2\,\text{Lev}(x, y).
```

**Example.** kitten → sitting.
- **Levenshtein:** replace k→s, replace e→i, insert g. That's **3**.
- **Class edit distance:** the LCS is "ittn" (length 4), so $`\text{ED} = 6 + 7 - 8 =`$ **5**. That's each of the two replacements done as a deletion plus an insertion (4 operations), plus inserting g.

Both bounds hold: $`3 \le 5 \le 6`$.

### 5.6 Why weighted costs are useful

Different costs model different applications:
- **Spelling correction:** substituting a letter for a **neighboring key** on the keyboard is a common typo, so it can be made cheaper than other substitutions.
- **Biology:** some amino-acid substitutions are biologically likely and others aren't. Substitution costs come from tables built from real data.
- **Transpositions:** some variants also allow **swapping two adjacent characters** as a single operation, a common typing error (the notes mention this as another possible definition).

### 5.7 Beyond strings

Aggarwal notes that both measures extend to **numeric time series**:
- **Edit distance** can be adapted by replacing insert, delete, and replace with transformation rules for **shapes** of a time series. This is more complex, because the allowed transformations and their costs have to be designed, and it hasn't become popular.
- **LCS** can be applied after **discretizing** a time series into a sequence of categorical symbols, for example by coding each value or each movement between time stamps as a symbol.

---

## 6. Comparing the measures

| | Hamming distance | Edit distance (class) | Edit distance (general) | LCS |
|---|---|---|---|---|
| **Type** | Distance | Distance | Distance | **Similarity** |
| **Different lengths** | Not defined | Yes | Yes | Yes |
| **Handles shifts** | No | Yes | Yes | Yes |
| **Operations** | Position-by-position comparison | Insert, delete | Insert, delete, replace (weighted) | Matching in order |
| **Metric?** | Yes | Yes | Yes if $`c_{\text{ins}} = c_{\text{del}}`$ | Not a distance |
| **Cost to compute** | $`O(n)`$ | $`O(nm)`$ (DP) | $`O(nm)`$ (DP) | $`O(nm)`$ (DP) |
| **"abcd" vs "bcda"** | 4 | 2 | 2 | 3 |

**Applications** of edit distance and LCS include spelling correction, DNA and protein comparison, plagiarism detection, `diff` tools that compare file versions (based on the LCS of lines), and **entity resolution**, matching records that refer to the same person despite typos in names (LRU 3.8).

---

## Glossary

| Term | Meaning |
|---|---|
| Edit distance (class definition) | Minimum number of insertions and deletions to transform one string into another |
| Subsequence | Symbols taken in order, not necessarily contiguous |
| Substring | A contiguous block of symbols |
| Longest common subsequence (LCS) | A longest string that is a subsequence of both strings; a similarity measure |
| $`\text{ED} = \lvert x\rvert + \lvert y\rvert - 2\lvert\text{LCS}\rvert`$ | Identity linking the class edit distance and the LCS |
| Replacement (substitution) | Changing one symbol into another |
| Levenshtein distance | Edit distance with insertions, deletions, and replacements (unit costs in the standard version; Aggarwal also uses the name for weighted costs) |
| General (weighted) edit distance | Minimum total cost of edits, with costs $`c_{\text{ins}}`$, $`c_{\text{del}}`$, $`c_{\text{rep}}`$ |
| Indicator $`I_{ij}`$ | 0 if $`x_i = y_j`$, 1 otherwise |
| Transposition | Swapping two adjacent characters (allowed in some variants) |

---

## Key takeaways

1. Strings need a distance that handles **different lengths** and **shifts**, which Hamming distance can't.
2. The **class edit distance** counts the minimum **insertions and deletions**. It's a **metric**, bounded by $`\big|\,|x| - |y|\,\big| \le \text{ED} \le |x| + |y|`$.
3. A **subsequence** need not be contiguous; a **substring** must be. The **LCS** is a similarity measure.
4. **$`\text{ED} = |x| + |y| - 2\,|\text{LCS}|`$**: the characters never deleted form a common subsequence.
5. **Aggarwal's general edit distance** adds **replacements** and **weighted costs**. It's asymmetric when $`c_{\text{ins}} \ne c_{\text{del}}`$, and it reduces to the class definition when $`c_{\text{rep}} \ge c_{\text{ins}} + c_{\text{del}}`$.
6. With unit costs: $`\text{Lev} \le \text{ED} \le 2\,\text{Lev}`$.
7. All of these are computed in **$`O(nm)`$** with **dynamic programming** (P02L08, DP notebook).

---

## Self-check questions

1. Why is Hamming distance unsuitable for comparing "abcd" and "bcda"? What is their edit distance?
2. Compute $`\text{ED}(\text{abcde}, \text{acfdeg})`$ by listing a sequence of operations, and explain why no shorter sequence exists.
3. Explain why edit distance is symmetric (class definition).
4. Is "ace" a subsequence of "abcde"? Is it a substring?
5. Prove that $`\text{ED}(x, y) = |x| + |y| - 2\,|\text{LCS}(x, y)|`$.
6. $`|\text{LCS}(\text{ALGORITHMS}, \text{LOGARITHM})| = 7`$. Use the identity to compute their edit distance.
7. A classmate computes an edit distance of 4 between strings of lengths 7 and 6. Without redoing the work, how do you know there's a mistake?
8. In Aggarwal's general edit distance, what do the three cases of the recurrence correspond to? What does $`I_{ij}`$ do?
9. When is the general edit distance asymmetric? What does that mean for the metric axioms?
10. What choice of costs makes the general edit distance equal to the class definition? Why?
11. Compute the Levenshtein distance and the class edit distance for "kitten" and "sitting". Check that $`\text{Lev} \le \text{ED} \le 2\,\text{Lev}`$.
12. Why can strings be clustered with hierarchical clustering but not directly with k-means?

---

## Answers

1. Hamming compares position by position, so the shift makes all 4 positions differ (distance 4), even though the strings are nearly the same. Edit distance: delete "a" at the front and insert "a" at the end, so **2**.
2. Delete b, insert f after c, insert g at the end: **3** operations. Fewer is impossible: f and g appear only in $`y`$ (at least 2 insertions), and b appears only in $`x`$ (at least 1 deletion).
3. Reverse any sequence of edits from $`x`$ to $`y`$: deletions become insertions and insertions become deletions, giving a sequence from $`y`$ to $`x`$ with the same number of operations. So the minimums are equal.
4. "ace" is a **subsequence** of "abcde" (a, c, e appear in order), but **not a substring** (they aren't contiguous).
5. The characters of $`x`$ never deleted form a common subsequence $`z`$. The transformation needs $`|x| - |z|`$ deletions and $`|y| - |z|`$ insertions, for a total of $`|x| + |y| - 2|z|`$. Every common subsequence gives such a transformation, so the minimum is reached by maximizing $`|z|`$, at the LCS.
6. $`10 + 9 - 2 \cdot 7 = 5`$.
7. $`|x| + |y| - \text{ED}`$ must equal $`2\,|\text{LCS}|`$, an even number. Here $`7 + 6 - 4 = 9`$ is odd, so 4 can't be right.
8. (1) **Deleting** the last symbol of $`x`$; (2) **inserting** a symbol to match the last symbol of $`y`$; (3) **matching** the last symbols, with a replacement if they differ. $`I_{ij}`$ is 0 when $`x_i = y_j`$ (no replacement cost) and 1 otherwise (pay $`c_{\text{rep}}`$).
9. When $`c_{\text{ins}} \ne c_{\text{del}}`$: reversing a transformation swaps insertions and deletions, changing its cost. The distance then violates **symmetry**, so it isn't a metric.
10. $`c_{\text{ins}} = c_{\text{del}} = 1`$ and $`c_{\text{rep}} \ge 2`$ (more generally, $`c_{\text{rep}} \ge c_{\text{ins}} + c_{\text{del}}`$). A replacement then never beats a deletion plus an insertion, so the optimum uses only insertions and deletions.
11. **Levenshtein:** k→s, e→i, insert g, so **3**. **Class:** LCS "ittn" (length 4), so $`6 + 7 - 8 =`$ **5**. Check: $`3 \le 5 \le 6`$. ✓
12. Edit distance defines a **non-Euclidean** space: strings have no average, so a cluster has no centroid. Hierarchical clustering needs only pairwise distances, while k-means needs to compute centroids (P05L15–P05L16).

---

## Connections to later lessons

| Topic in this lesson | Developed in |
|---|---|
| DP recurrences for edit distance and LCS | P02L08 (dynamic programming; DP notebook, Sections 6–7) |
| Why naive recursion is exponential | P02L08 (DP notebook, Sections 1 and 7) |
| Text as sequences versus vectors | P03L09b–P03L10 (text preprocessing, vector-space model) |
| Clustering in non-Euclidean spaces | P05L15 (hierarchical clustering) |
