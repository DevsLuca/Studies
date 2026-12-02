# P02L06 · Distance Measures

**Part 2:** Distances and dynamic programming · **Lesson:** 06 of 23 · **Date:** October 8
**Readings:** Leskovec, Rajaraman, Ullman, *Mining of Massive Datasets* (LRU), Sections 3.5.0–3.5.3 and 3.5.6. Section 3.5.4 (cosine distance) is included here because the text-mining block relies on it.
**Previous:** P02L05, Approximation algorithms and heuristics · **Next:** P02L07, Edit distance

---

## Learning objectives

After this lesson you should be able to:

1. State the four **axioms of a distance measure** and check whether a function satisfies them.
2. Compute the **$`L_1`$, $`L_2`$, and $`L_\infty`$** distances, and explain how the $`L_r`$ family relates them.
3. Compute the **Jaccard similarity and distance** of two sets, and prove that Jaccard distance is a metric.
4. Compute the **cosine distance** of two vectors, and explain why it suits text.
5. Compute the **Hamming distance** of two vectors, and relate it to the other measures.
6. Recognize functions that are **not** metrics, such as squared Euclidean distance.
7. Choose an appropriate distance measure for a given data type.

---

## 1. Why distances matter

Most of the course depends on a single notion: how **similar** two objects are. Clustering groups similar objects (P05L15–P05L17). Outlier detection finds objects unlike all others. Information retrieval ranks documents by their similarity to a query (P03L10). Recommendation finds users with similar tastes. In every case, the result depends on how similarity is measured.

A **distance measure** quantifies **dissimilarity**: small distance means similar, large distance means different. A **similarity measure** does the opposite. The two are often converted into each other, as with Jaccard, where distance is $`1 -`$ similarity.

The right measure depends on the **data type** (P01L02): numeric vectors, sets, text, and strings each call for different measures.

---

## 2. The definition of a distance measure (LRU 3.5.1)

A distance measure is defined on a **space**: a set of points. A **distance measure** on that space is a function $`d(x, y)`$ that takes two points and returns a real number, satisfying four axioms:

| Axiom | Formula | Meaning |
|---|---|---|
| 1. **Non-negativity** | $`d(x, y) \ge 0`$ | Distances are never negative. |
| 2. **Identity** | $`d(x, y) = 0`$ if and only if $`x = y`$ | Only a point and itself are at distance 0. |
| 3. **Symmetry** | $`d(x, y) = d(y, x)`$ | The distance from $`x`$ to $`y`$ equals the distance from $`y`$ to $`x`$. |
| 4. **Triangle inequality** | $`d(x, y) \le d(x, z) + d(z, y)`$ | Going through a third point $`z`$ is never shorter than going directly. |

A function satisfying all four is a **metric**, and the space with it is a **metric space**.

**Why the axioms matter in practice:**
- **Symmetry** ensures "how far is $`x`$ from $`y`$" has a single answer.
- **The triangle inequality** is what many algorithms rely on. In P02L05, it made the 2-approximation for TSP work. In data mining, it lets algorithms **prune**: if $`x`$ is far from $`z`$ and $`z`$ is close to $`y`$, then $`x`$ must be far from $`y`$, without computing that distance.

### Euclidean and non-Euclidean spaces

LRU distinguishes two kinds of spaces:

- In a **Euclidean space**, points are vectors of real numbers, and we can compute **averages** of points (for example, a cluster centroid). The $`L_r`$ distances (Section 3) live here.
- In a **non-Euclidean space**, points don't have an average. Sets, strings, and graphs are examples: the "average" of two strings isn't defined. Jaccard, edit, and Hamming distance are commonly used in such spaces.
- **Vector spaces can go either way.** If vector components can be any real numbers, the space is Euclidean. If they're restricted to **integers**, it isn't: the vectors $`[1, 2]`$ and $`[3, 1]`$ have no average among integer vectors, although as real vectors their average is $`[2.0, 1.5]`$.

This distinction comes back in clustering. K-means needs to compute centroids, so it requires a Euclidean space (P05L16), while hierarchical clustering can work in non-Euclidean spaces too (P05L15).

---

## 3. Euclidean distances (LRU 3.5.2)

Let $`x = [x_1, \dots, x_n]`$ and $`y = [y_1, \dots, y_n]`$ be points in an $`n`$-dimensional Euclidean space.

### 3.1 The $`L_2`$ norm: ordinary Euclidean distance

```math
d(x, y) = \sqrt{\sum_{i=1}^{n} (x_i - y_i)^2}
```

This is ordinary straight-line distance, the length of the segment between the points.

**Why it's a metric:**
- **Non-negativity:** it's a square root of a sum of squares.
- **Identity:** the sum is 0 only if every $`x_i - y_i = 0`$, that is, $`x = y`$.
- **Symmetry:** $`(x_i - y_i)^2 = (y_i - x_i)^2`$.
- **Triangle inequality:** a standard fact of geometry: in any triangle, one side is no longer than the sum of the other two. (Formally, it's the Minkowski inequality.)

### 3.2 The $`L_r`$ family

The $`L_2`$ norm is one member of a family, defined for any $`r \ge 1`$:

```math
d_r(x, y) = \left( \sum_{i=1}^{n} |x_i - y_i|^r \right)^{1/r}
```

Three members are especially important:

| Name | $`r`$ | Formula | Meaning |
|---|---|---|---|
| **$`L_1`$**, Manhattan distance | 1 | $`\sum_i \lvert x_i - y_i\rvert`$ | Distance traveled along a grid of streets, moving only parallel to the axes |
| **$`L_2`$**, Euclidean distance | 2 | $`\sqrt{\sum_i (x_i - y_i)^2}`$ | Straight-line distance |
| **$`L_\infty`$** | $`\to \infty`$ | $`\max_i \lvert x_i - y_i\rvert`$ | The largest difference in any single coordinate |

**Why $`L_\infty`$ is the maximum.** As $`r`$ grows, the largest term $`|x_i - y_i|^r`$ dominates the sum more and more, and taking the $`r`$-th root recovers that largest difference.

**Worked example.** $`x = (1, 2, 3)`$ and $`y = (4, 0, 3)`$. The coordinate differences are $`(3, -2, 0)`$.
- $`L_1 = 3 + 2 + 0 = 5`$
- $`L_2 = \sqrt{9 + 4 + 0} = \sqrt{13} \approx 3.61`$
- $`L_\infty = \max(3, 2, 0) = 3`$

**LRU's example (Example 3.13).** In the plane, take $`(2, 7)`$ and $`(6, 4)`$. The differences are 4 and 3, so $`L_2 = \sqrt{4^2 + 3^2} = 5`$, $`L_1 = 4 + 3 = 7`$, and $`L_\infty = \max(4, 3) = 4`$.

In general, $`L_\infty \le L_2 \le L_1`$. Larger $`r`$ gives smaller (or equal) distances.

### 3.3 The geometry: unit "circles"

The set of points at distance 1 from the origin looks different in each norm (in two dimensions):
- **$`L_1`$:** a **diamond**, a square rotated 45°, with corners at $`(\pm1, 0)`$ and $`(0, \pm1)`$.
- **$`L_2`$:** an ordinary **circle**.
- **$`L_\infty`$:** an **axis-aligned square** with corners at $`(\pm1, \pm1)`$.

So the choice of norm changes which points count as "near," and therefore the shape of the clusters an algorithm will find.

### 3.4 Functions that are not metrics

Two cases are worth knowing, because both are easy to use by mistake:

- **$`L_r`$ with $`r < 1`$ isn't a metric.** It violates the triangle inequality. With $`r = 1/2`$, take $`x = (0, 0)`$, $`z = (1, 0)`$, $`y = (1, 1)`$. Then $`d(x, z) = 1`$ and $`d(z, y) = 1`$, but $`d(x, y) = (1^{1/2} + 1^{1/2})^2 = 4 > 1 + 1`$.
- **Squared Euclidean distance isn't a metric.** Take the points 0, 1, and 2 on a line. The squared distances are $`d(0, 1) = 1`$ and $`d(1, 2) = 1`$, but $`d(0, 2) = 4 > 1 + 1`$.

Squared Euclidean distance is still extremely useful. It's exactly what **k-means minimizes** (the sum of squared errors, P05L16), because squares are easier to optimize and the mean is the point minimizing them. Just don't use it where an algorithm relies on the triangle inequality.

### 3.5 Practical issues (complement)

**Scaling.** $`L_r`$ distances add up differences across coordinates, so a feature measured in large units dominates. If age is in years (range about 0–100) and income is in euros (range about 0–100,000), income differences swamp age differences completely. Features are usually **normalized** first: for example, rescaled to $`[0, 1]`$, or standardized to mean 0 and standard deviation 1.

**High dimensionality.** As the number of dimensions grows, the distances between random points tend to become **similar to each other**: the nearest and farthest neighbors of a point end up at nearly the same distance. This **curse of dimensionality** (LRU 7.1.3, P05L15) makes distance-based methods less discriminative. Lower values of $`r`$ (such as $`L_1`$) tend to suffer somewhat less from it than $`L_2`$, and reducing the dimension with PCA (P06L18–P06L20) is a common remedy.

---

## 4. Jaccard distance (LRU 3.5.3)

### 4.1 Definition

For two **sets** $`A`$ and $`B`$, the **Jaccard similarity** is the size of their intersection divided by the size of their union:

```math
\text{SIM}(A, B) = \frac{|A \cap B|}{|A \cup B|}
```

It ranges from 0 (no elements in common) to 1 (identical sets). The **Jaccard distance** is

```math
d(A, B) = 1 - \text{SIM}(A, B) = 1 - \frac{|A \cap B|}{|A \cup B|}.
```

**Worked example.** $`A = \lbrace 1, 2, 3, 4\rbrace`$ and $`B = \lbrace 3, 4, 5\rbrace`$. Then $`A \cap B = \lbrace 3, 4\rbrace`$ (size 2) and $`A \cup B = \lbrace 1, 2, 3, 4, 5\rbrace`$ (size 5). So $`\text{SIM}(A, B) = 2/5 = 0.4`$ and $`d(A, B) = 0.6`$.

Jaccard is the natural measure for **set data**, including **transaction data** (P01L02): shopping baskets, the set of words in a document, the set of items a user has rated, or the set of shingles of a document (LRU 3.2).

### 4.2 Why Jaccard distance is a metric

- **Non-negativity:** the intersection is never larger than the union, so the ratio is at most 1, and $`1 - \text{SIM} \ge 0`$.
- **Identity:** $`d(A, B) = 0`$ means $`|A \cap B| = |A \cup B|`$, which happens only when $`A = B`$. (By convention, $`d(\emptyset, \emptyset) = 0`$, since a set is at distance 0 from itself.)
- **Symmetry:** intersection and union are symmetric.
- **Triangle inequality:** this is the subtle one. LRU proves it with a probabilistic argument based on **minhashing** (LRU 3.3):
  1. Take a random ordering of all the elements, and let $`h(S)`$ be the first element of set $`S`$ in that order. The key fact is $`\Pr[h(A) = h(B)] = \text{SIM}(A, B)`$. *Why:* the first element of $`A \cup B`$ in the random order is equally likely to be any element of the union, and $`h(A) = h(B)`$ exactly when it lies in $`A \cap B`$. So $`\Pr[h(A) \ne h(B)] = d(A, B)`$.
  2. If $`h(A) \ne h(C)`$, then at least one of $`h(A) \ne h(B)`$ or $`h(B) \ne h(C)`$ must hold. Otherwise, all three would be equal.
  3. So $`\Pr[h(A) \ne h(C)] \le \Pr[h(A) \ne h(B)] + \Pr[h(B) \ne h(C)]`$, which says exactly that $`d(A, C) \le d(A, B) + d(B, C)`$.

This argument is also the foundation of **locality-sensitive hashing** (LRU 3.4), which finds similar documents among billions without comparing every pair.

### 4.3 Jaccard on binary vectors

A set can be written as a 0/1 vector over the universe of possible elements (P01L02). In that form,
```math
\text{SIM}(x, y) = \frac{\text{number of positions where both are } 1}{\text{number of positions where at least one is } 1}.
```
Positions where **both are 0 are ignored**. That's the key property for sparse data, explained in Section 7.

---

## 5. Cosine distance (LRU 3.5.4)

> This section isn't assigned for this lesson, but the text-mining block (P03L10–P03L11) depends on it.

### 5.1 Definition

Cosine distance applies to spaces where points are **vectors**: Euclidean spaces, and also spaces of integer or Boolean vectors. Two vectors can be thought of as directions from the origin. The **cosine distance** is the **angle** between them, computed through its cosine:

```math
\cos \theta = \frac{x \cdot y}{\Vert x\Vert _2\,\Vert y\Vert _2} = \frac{\sum_i x_i y_i}{\sqrt{\sum_i x_i^2}\;\sqrt{\sum_i y_i^2}}, \qquad d(x, y) = \theta = \arccos\!\left(\frac{x \cdot y}{\Vert x\Vert _2\,\Vert y\Vert _2}\right)
```

The angle lies between 0° (same direction) and 180° (opposite directions). For vectors with no negative entries, such as word counts, it's at most 90°.

**Worked example.** $`x = (1, 2, 0)`$ and $`y = (2, 1, 1)`$.
- Dot product: $`1\cdot2 + 2\cdot1 + 0\cdot1 = 4`$
- Lengths: $`\Vert x\Vert  = \sqrt{1 + 4 + 0} = \sqrt5`$, $`\Vert y\Vert  = \sqrt{4 + 1 + 1} = \sqrt6`$
- $`\cos\theta = 4/\sqrt{30} \approx 0.730`$, so $`\theta \approx 43.1°`$

### 5.2 Why cosine distance suits text

Cosine measures the **direction** of a vector and ignores its **length**. Multiplying a vector by a positive constant doesn't change the angle. For text represented as word-count vectors (P01L02), that's exactly the right behavior:

- **Example.** Let $`x`$ be a document, and $`y`$ the same document repeated twice, so $`y = 2x`$. Their Euclidean distance is $`\Vert x\Vert`$, which can be large, but they're at cosine distance **0**: they say exactly the same thing in the same proportions.

Long and short documents about the same topic should be similar, and cosine treats them so. In information retrieval, documents and queries are compared with **cosine similarity** ($`\cos\theta`$ itself) on tf-idf vectors (P03L10).

### 5.3 Is it a metric?

The **angle** is a metric (where vectors pointing in the same direction are treated as the same point). Its triangle inequality follows from geometry: rotating from $`x`$ to $`y`$ can't take a larger angle than rotating from $`x`$ to $`z`$ and then from $`z`$ to $`y`$.

The commonly used **$`1 - \cos\theta`$**, however, is **not** a metric, because it violates the triangle inequality. It's still widely used as a dissimilarity score in practice, especially when only the ranking of distances matters.

---

## 6. Hamming distance (LRU 3.5.6)

### 6.1 Definition

For two vectors of the same length, the **Hamming distance** is the **number of positions in which they differ**. It's used most often for **Boolean vectors** (entries 0 and 1), but it applies to vectors over any alphabet.

**Worked example.** $`x = 10101`$ and $`y = 11110`$. Compare position by position:

| Position | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| $`x`$ | 1 | 0 | 1 | 0 | 1 |
| $`y`$ | 1 | 1 | 1 | 1 | 0 |
| Differ? | | ✓ | | ✓ | ✓ |

The vectors differ in 3 positions, so the Hamming distance is **3**.

### 6.2 Why it's a metric

- **Non-negativity:** it's a count.
- **Identity:** it's 0 exactly when no position differs, that is, when $`x = y`$.
- **Symmetry:** "$`x_i \ne y_i`$" is the same condition as "$`y_i \ne x_i`$."
- **Triangle inequality:** check it position by position. If $`x`$ and $`y`$ differ in position $`i`$, then $`z`$ must differ from at least one of them there: $`z_i`$ can't equal both $`x_i`$ and $`y_i`$. So every position counted in $`d(x, y)`$ is counted at least once in $`d(x, z) + d(z, y)`$.

### 6.3 Relation to the other measures

For **0/1 vectors**, $`|x_i - y_i|`$ is 1 where they differ and 0 where they agree. So:
- Hamming distance **equals** the $`L_1`$ distance.
- Hamming distance equals the **square** of the $`L_2`$ distance.

Hamming distance also compares **strings of equal length**, counting the positions with different characters. Unlike edit distance (P02L07), it can't handle strings of different lengths or characters that have shifted position: "abcd" and "bcda" have Hamming distance 4, though one is just a rotation of the other.

---

## 7. Jaccard versus Hamming on sparse data

Jaccard and Hamming both compare 0/1 vectors, but they treat **shared zeros** very differently, and for sparse data the difference is decisive.

**Example.** A store sells 10,000 products. Customer 1 bought only product $`a`$; customer 2 bought only product $`b`$. As 0/1 vectors of length 10,000, they differ in just 2 positions:
- **Hamming distance = 2** out of 10,000 positions. The customers look almost identical, because they "agree" on not buying 9,998 products.
- **Jaccard distance = 1** (similarity $`0/2 = 0`$). The customers have nothing in common.

The Jaccard answer matches intuition. Not buying the same products says little about two customers, since almost nobody buys almost anything. Jaccard **ignores positions where both vectors are 0**, and that's why it's preferred for sparse set data such as baskets and documents. The same reasoning explains why cosine is preferred over Euclidean distance for sparse text vectors.

---

## 8. Choosing a distance measure

| Data type (P01L02) | Typical measure | Why |
|---|---|---|
| Numeric features, comparable scales | **$`L_2`$** (Euclidean) | Natural geometric distance; supports averages (centroids) |
| Numeric features, robustness wanted | **$`L_1`$** (Manhattan) | Less dominated by a single large difference; somewhat better in high dimensions |
| Numeric, "worst coordinate" matters | **$`L_\infty`$** | Only the largest difference counts |
| Sets, transactions, sparse 0/1 data | **Jaccard** | Ignores shared absences |
| Text, sparse weighted vectors | **Cosine** | Ignores document length; ignores shared zeros |
| Fixed-length codes or binary strings | **Hamming** | Counts mismatched positions |
| Strings of different lengths | **Edit distance** | Allows insertions and deletions (P02L07–P02L08) |

**Before computing any distance**, check the scale of the features. Unnormalized numeric features make $`L_r`$ distances meaningless.

---

## Glossary

| Term | Meaning |
|---|---|
| Distance measure (metric) | A function satisfying non-negativity, identity, symmetry, and the triangle inequality |
| Triangle inequality | $`d(x, y) \le d(x, z) + d(z, y)`$ |
| Euclidean space | A space of real vectors in which points can be averaged |
| Non-Euclidean space | A space without a notion of average point (sets, strings, graphs) |
| $`L_r`$ norm | $`\left(\sum_i \lvert x_i - y_i\rvert^r\right)^{1/r}`$, for $`r \ge 1`$ |
| $`L_1`$ (Manhattan) | Sum of absolute coordinate differences |
| $`L_2`$ (Euclidean) | Square root of the sum of squared differences |
| $`L_\infty`$ | Maximum absolute coordinate difference |
| Jaccard similarity | $`\lvert A \cap B\rvert / \lvert A \cup B\rvert`$ |
| Jaccard distance | $`1 -`$ Jaccard similarity |
| Minhash | First element of a set under a random ordering; $`\Pr[h(A) = h(B)] = \text{SIM}(A, B)`$ |
| Cosine distance | The angle between two vectors, via $`\cos\theta = \frac{x \cdot y}{\Vert x\Vert \,\Vert y\Vert }`$ |
| Hamming distance | Number of positions in which two equal-length vectors differ |
| Normalization | Rescaling features so that no feature dominates a distance |
| Curse of dimensionality | In high dimensions, distances between points become similar to each other |

---

## Key takeaways

1. A **metric** satisfies four axioms: non-negativity, identity, symmetry, and the **triangle inequality**, which many algorithms rely on.
2. The **$`L_r`$ family** includes $`L_1`$ (sum of differences), $`L_2`$ (straight-line distance), and $`L_\infty`$ (largest difference). It's a metric only for $`r \ge 1`$.
3. **Squared Euclidean distance isn't a metric**, but it's what k-means minimizes.
4. **Jaccard distance** compares sets. Its triangle inequality follows from the **minhash** probability argument.
5. **Cosine distance** measures the angle between vectors and ignores their length, which makes it the standard for text.
6. **Hamming distance** counts mismatched positions. On 0/1 vectors it equals $`L_1`$.
7. On **sparse** data, prefer measures that **ignore shared zeros** (Jaccard, cosine) over ones that count them (Hamming, Euclidean).
8. **Normalize** numeric features before computing $`L_r`$ distances.

---

## Self-check questions

1. State the four axioms of a distance measure.
2. Compute $`L_1`$, $`L_2`$, and $`L_\infty`$ for $`x = (2, -1, 4)`$ and $`y = (5, 3, 4)`$.
3. Show that $`L_{1/2}`$ violates the triangle inequality, using a specific example.
4. Why isn't squared Euclidean distance a metric? Why is it still used in k-means?
5. Compute the Jaccard similarity and distance of $`\lbrace a, b, c, d, e\rbrace`$ and $`\lbrace c, d, e, f\rbrace`$.
6. In the minhash argument, why does $`h(A) \ne h(C)`$ imply that $`h(A) \ne h(B)`$ or $`h(B) \ne h(C)`$?
7. Compute the cosine of the angle between $`(1, 0, 1)`$ and $`(1, 1, 0)`$. What is the angle?
8. A document $`x`$ is concatenated with itself to form $`y`$. What are their Euclidean and cosine distances? Which better reflects that they're about the same thing?
9. Compute the Hamming distance between $`1100110`$ and $`1010101`$.
10. Why can Hamming distance make two very different customers look almost identical, while Jaccard doesn't?
11. Which distance measure would you choose for: (a) clustering customers by age, income, and number of visits; (b) comparing shopping baskets; (c) ranking documents by relevance to a query; (d) comparing fixed-length binary fingerprints?

---

## Answers

1. **Non-negativity:** $`d(x, y) \ge 0`$. **Identity:** $`d(x, y) = 0`$ if and only if $`x = y`$. **Symmetry:** $`d(x, y) = d(y, x)`$. **Triangle inequality:** $`d(x, y) \le d(x, z) + d(z, y)`$.
2. The differences are $`(-3, -4, 0)`$. $`L_1 = 3 + 4 + 0 = 7`$. $`L_2 = \sqrt{9 + 16 + 0} = 5`$. $`L_\infty = 4`$.
3. With $`x = (0, 0)`$, $`z = (1, 0)`$, $`y = (1, 1)`$: $`d(x, z) = 1`$, $`d(z, y) = 1`$, but $`d(x, y) = (1 + 1)^2 = 4 > 2`$.
4. On the line, the points 0, 1, 2 give $`d(0, 2) = 4 > d(0, 1) + d(1, 2) = 2`$. K-means uses it because the objective (sum of squared errors) is easy to optimize, and the point minimizing the sum of squared distances to a set of points is their **mean**, which is what makes the centroid update work.
5. Intersection $`\lbrace c, d, e\rbrace`$ (size 3), union $`\lbrace a, b, c, d, e, f\rbrace`$ (size 6). Similarity $`3/6 = 0.5`$, distance $`0.5`$.
6. If both $`h(A) = h(B)`$ and $`h(B) = h(C)`$ held, then $`h(A) = h(C)`$, contradicting the assumption. So at least one of them must fail.
7. Dot product $`1`$; lengths $`\sqrt2`$ and $`\sqrt2`$; $`\cos\theta = 1/2`$, so $`\theta = 60°`$.
8. $`y = 2x`$, so the Euclidean distance is $`\Vert 2x - x\Vert  = \Vert x\Vert`$, possibly large, while the cosine distance is 0. **Cosine** reflects that they have identical content.
9. Positions: 1-1, 1-0 ✓, 0-1 ✓, 0-0, 1-1, 1-0 ✓, 0-1 ✓. The distance is **4**.
10. Hamming counts every position, including the many products neither customer bought, so two customers with no purchases in common still "agree" almost everywhere. Jaccard ignores positions where both are 0 and looks only at items at least one of them bought.
11. (a) **Euclidean** ($`L_2`$), after normalizing the features. (b) **Jaccard**. (c) **Cosine** (on tf-idf vectors). (d) **Hamming**.

---

## Connections to later lessons

| Topic in this lesson | Developed in |
|---|---|
| Distances between strings | P02L07–P02L08 (edit distance, dynamic programming) |
| Cosine similarity, tf-idf vectors | P03L10–P03L11 (vector-space model, inverted indexes) |
| Euclidean versus non-Euclidean spaces in clustering | P05L15 (hierarchical clustering) |
| Curse of dimensionality | P05L15 (LRU 7.1.3) |
| Squared Euclidean distance as an objective | P05L16 (the k-means objective) |
| Reducing dimension to make distances meaningful | P06L18–P06L20 (PCA) |
