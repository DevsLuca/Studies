# P03L10 · Vector-Space Model and tf-idf

**Part 3:** Data representation and text mining · **Lesson:** 10 of 23 · **Date:** October 20
**Readings:** Manning, Raghavan, Schütze, *Introduction to Information Retrieval* (MRS), Sections 1.0–1.4 and 6.2–6.3 · Supplementary: MRS 6.4 (variant weighting), 7.1 (efficient scoring); Aggarwal 13.2.1
**Sections:** 1. From Boolean to ranked retrieval · 2. Term frequency and weighting · 3. The vector-space model · 4. Computing scores · 5. Variants of tf-idf
**Previous:** P03L09b, Text preprocessing (its Bridge section builds the inverted index) · **Next:** P03L11, Inverted indexes for queries

---

## Learning objectives

After this lesson you should be able to:

1. Explain why Boolean retrieval is insufficient for most users, and what **ranked retrieval** adds.
2. Define **term frequency**, and explain the **bag-of-words** model and what it loses.
3. Explain why **document frequency** is preferred to collection frequency for weighting, and define **inverse document frequency**.
4. Define **tf-idf**, describe when it's high and low, and compute tf-idf weights and **overlap scores** by hand.
5. Represent documents and queries as **vectors**, and explain why **cosine similarity** is used instead of Euclidean distance.
6. Compute **length-normalized** vectors, cosine similarities, and query scores by hand.
7. Describe the **CosineScore** algorithm: accumulators, term-at-a-time scoring, and selecting the top K with a heap.
8. Recognize common **variants** (sublinear tf, SMART notation such as lnc.ltc) and explain why the base of the logarithm doesn't affect rankings.

---

## The core idea in one paragraph

An index tells us **which** documents contain the query terms. Ranking requires something more: **how well** each document matches. Two intuitions drive the answer. A term that occurs **often in a document** says more about that document (**term frequency**). A term that occurs in **few documents** distinguishes documents better than one that occurs everywhere (**inverse document frequency**). Multiplying the two gives each term a **weight** in each document (**tf-idf**). Treating each document as a **vector** of these weights, and the query as a short document, the best documents are the ones whose vectors point in the **most similar direction** to the query's (**cosine similarity**). And because the vectors are sparse, the inverted index lets us compute these scores while reading only the postings of the query terms.

---

# Section 1: From Boolean to ranked retrieval (MRS 1.1–1.4)

## 1.1 Boolean retrieval

In the **Boolean retrieval model**, a query is a Boolean expression of terms, combined with **AND**, **OR**, and **NOT**, and each document is simply a set of words. A document either **matches** the query or doesn't.

The **term-document incidence matrix** (P03L09b, Bridge) answers Boolean queries with bitwise operations on rows. MRS's example with Shakespeare's plays: *Brutus AND Caesar AND NOT Calpurnia* takes the rows for Brutus and Caesar, and the **complement** of the row for Calpurnia, and ANDs them. In practice, the sparse matrix is replaced by the **inverted index**, and an AND query is answered by **intersecting sorted postings lists** (P03L11).

## 1.2 The limits of Boolean retrieval

Boolean queries are **precise**: a document matches or it doesn't. That precision is also their weakness:

- **No ranking.** All matching documents are equally "good," so there's no way to put the best ones first.
- **"Feast or famine."** *AND* queries tend to return **too few** results, and *OR* queries **too many**. Writing a query that returns a manageable, useful set takes skill.
- **Most users don't write Boolean queries.** On the Web, people type **free text queries**: a few words, with no operators.

Boolean retrieval is still used in professional settings, such as legal search (Westlaw) and library catalogs, where expert users want exact control over what is returned. MRS 1.4 describes **extended Boolean** systems that add operators such as **proximity** ("these terms within 3 words of each other").

## 1.3 Ranked retrieval

**Ranked retrieval** treats the query as a set of words and gives every document a **score** measuring how well it matches. Results are returned in order of decreasing score, usually just the top $`K`$ (often $`K = 10`$, a first page of results). The rest of this lesson builds that score.

---

# Section 2: Term frequency and weighting (MRS 6.2)

## 2.1 Term frequency

The first step beyond Boolean matching: a document that mentions a query term **more often** probably has more to do with the query, and should score higher.

> **Term frequency** $`\text{tf}_{t,d}`$ is the number of occurrences of term $`t`$ in document $`d`$.

The simplest weight of a term in a document is just its term frequency. For a query, a natural score is then the sum, over the query terms, of how well each term matches the document.

## 2.2 The bag-of-words model

Describing a document by its term frequencies means keeping **how many times** each term occurs, but **not their order**. This view is called the **bag-of-words model**.

In this view, *"Mary is quicker than John"* and *"John is quicker than Mary"* are **identical**. Information is lost, but documents with similar bags of words still tend to have similar content, and the model is simple and effective. (It's the vector representation of text from P01L02.)

## 2.3 The problem with raw term frequency

Raw term frequency treats **all terms as equally important**. But some terms have little or no power to **discriminate** between relevant and irrelevant documents. In a collection of documents about the car industry, *auto* probably appears in almost every document, so matching it says little about relevance. Stop words are the extreme case (P03L09b, 2.2).

We need a way to **reduce the weight** of terms that occur too widely in the collection to be informative.

## 2.4 Document frequency versus collection frequency

Two collection statistics could measure how "widespread" a term is (P03L09b, Bridge):

- **Collection frequency** $`\text{cf}_t`$: the total number of **occurrences** of $`t`$ in the collection.
- **Document frequency** $`\text{df}_t`$: the number of **documents** containing $`t`$.

MRS argues that, for scoring, a **document-level** statistic is better, and illustrates it with the Reuters collection:

| Term | cf | df |
|---|---|---|
| *try* | 10,422 | 8,760 |
| *insurance* | 10,440 | 3,997 |

Both terms occur about **equally often** overall, but *insurance* is **concentrated** in far fewer documents. Intuitively, the few documents containing *insurance* are genuinely about insurance, and should get a **bigger boost** for a query on *insurance* than the many documents containing *try* get for a query on *try*. Document frequency captures this difference; collection frequency doesn't.

## 2.5 Inverse document frequency

With $`N`$ the total number of documents in the collection:

```math
\boxed{\ \text{idf}_t = \log \frac{N}{\text{df}_t}\ }
```

**How it behaves:**

| Case | $`\text{df}_t`$ | $`N / \text{df}_t`$ | $`\text{idf}_t`$ |
|---|---|---|---|
| Very **rare** term | small | large | **high** |
| Term in **every** document | $`N`$ | 1 | $`\log 1 =`$ **0** |
| Term in exactly one document, $`N = 10^6`$, base 10 | 1 | $`10^6`$ | **6** |

So idf **rewards rare terms** and drives the weight of ubiquitous terms toward zero.

**Example (MRS, Reuters, $`N = 806{,}791`$ documents, logarithms base 10):**

| Term | $`\text{df}_t`$ | $`\text{idf}_t`$ |
|---|---|---|
| *car* | 18,165 | 1.65 |
| *auto* | 6,723 | 2.08 |
| *insurance* | 19,241 | 1.62 |
| *best* | 25,235 | 1.5 |

For instance, $`\text{idf}_{\text{auto}} = \log_{10}(806{,}791 / 6{,}723) = \log_{10}(120.0) \approx 2.08`$.

**Three properties worth knowing:**

1. **idf is always finite**: every term in the dictionary occurs in at least one document, so $`\text{df}_t \ge 1`$ and $`N / \text{df}_t \le N`$.
2. **A term in every document has idf 0**, so it contributes nothing to any score. idf thus does automatically, and smoothly, what a stop list does by hand (P03L09b, 2.2). This is why modern search engines can keep stop words in the index.
3. **The base of the logarithm doesn't matter for ranking.** Changing the base multiplies every idf by the same constant ($`\log_a x = \log_b x / \log_b a`$), so all scores are scaled by the same factor and the **order** of documents is unchanged.

**Why a logarithm?** (A complement.) $`\text{df}_t / N`$ is the fraction of documents containing $`t`$: the probability that a random document contains it. So $`\text{idf}_t = \log(1 / \text{probability})`$, the standard measure of **information**, or "surprise": a term found in half the documents carries $`\log_2 2 = 1`$ bit, one found in a millionth of them about 20 bits (the same idea as the $`\log_2 N`$ bits of P01L03 and P03L09a). The logarithm also **compresses** the huge range of $`N / \text{df}_t`$, so a term 1,000 times rarer isn't weighted 1,000 times more. MRS gives a probabilistic justification of this form in Chapter 11.

## 2.6 tf-idf weighting

Combining the two:

```math
\boxed{\ \text{tf-idf}_{t,d} = \text{tf}_{t,d} \times \text{idf}_t\ }
```

The weight of term $`t`$ in document $`d`$ is:
1. **highest** when $`t`$ occurs **many times** within a **small number of documents**, which gives those documents high discriminating power;
2. **lower** when the term occurs fewer times in a document, or occurs in many documents;
3. **lowest** when the term occurs in **virtually all** documents.

**A document vector.** Each document can now be seen as a **vector**, with one component per dictionary term, equal to that term's tf-idf weight. Terms not in the document have weight 0. This is the bridge to Section 3.

## 2.7 The overlap score

The simplest ranked score of a document $`d`$ for a query $`q`$ adds up the tf-idf weights of the query terms in $`d`$:

```math
\text{Score}(q, d) = \sum_{t \in q} \text{tf-idf}_{t,d}
```

(Its even simpler ancestor, the **overlap score measure**, adds up the raw term frequencies of the query terms. tf-idf refines it by weighting each term.)

## 2.8 Worked example (MRS Exercise 6.10)

Term frequencies of four terms in three documents, with the Reuters idf values from 2.5:

| Term | idf | tf in Doc1 | tf in Doc2 | tf in Doc3 |
|---|---|---|---|---|
| *car* | 1.65 | 27 | 4 | 24 |
| *auto* | 2.08 | 3 | 33 | 0 |
| *insurance* | 1.62 | 0 | 33 | 29 |
| *best* | 1.5 | 14 | 0 | 17 |

tf-idf weights, $`\text{tf} \times \text{idf}`$:

| Term | Doc1 | Doc2 | Doc3 |
|---|---|---|---|
| *car* | 27 × 1.65 = **44.55** | 4 × 1.65 = **6.60** | 24 × 1.65 = **39.60** |
| *auto* | 3 × 2.08 = **6.24** | 33 × 2.08 = **68.64** | **0** |
| *insurance* | **0** | 33 × 1.62 = **53.46** | 29 × 1.62 = **46.98** |
| *best* | 14 × 1.5 = **21.00** | **0** | 17 × 1.5 = **25.50** |

For the query *car insurance*:
- Doc1: 44.55 + 0 = **44.55**
- Doc2: 6.60 + 53.46 = **60.06**
- Doc3: 39.60 + 46.98 = **86.58**

Doc3 ranks first: it contains **both** terms often. Notice that tf-idf weights are **not bounded by 1**; they're just positive numbers. Notice also that this score favors **long** documents, which contain more occurrences of everything. Section 3 fixes that.

## 2.9 Sublinear term frequency (MRS 6.4.1, supplementary)

Raw term frequency grows **linearly**, but it seems unlikely that 20 occurrences of a term carry **20 times** the significance of one. A common modification is **logarithmic** term frequency:

```math
\text{wf}_{t,d} = \begin{cases} 1 + \log \text{tf}_{t,d} & \text{if } \text{tf}_{t,d} > 0 \\ 0 & \text{otherwise} \end{cases} \qquad\qquad \text{wf-idf}_{t,d} = \text{wf}_{t,d} \times \text{idf}_t
```

| $`\text{tf}_{t,d}`$ | 0 | 1 | 2 | 10 | 25 | 1000 |
|---|---|---|---|---|---|---|
| $`\text{wf}_{t,d}`$ (base 10) | 0 | 1 | 1.30 | 2 | 2.40 | 4 |

Each **tenfold** increase in occurrences adds just **1** to the weight. MRS's basic definition of tf-idf (2.6) uses **raw** tf; the logarithmic version is a variant, though a very common one.

---

# Section 3: The vector-space model (MRS 6.3)

## 3.1 Documents as vectors

The **vector-space model** represents every document as a vector $`\vec V(d)`$ in a common space with **one axis per dictionary term**, usually with tf-idf components. The whole collection becomes a **term-document matrix**: an $`M \times N`$ matrix with one row per term (dimension) and one column per document. (This generalizes the 0/1 incidence matrix: entries are now **weights**.)

This representation is fundamental to many IR operations: scoring documents for a query, classifying documents, and **clustering** them (Part 5 of this course). Like the bag of words, it loses word order. And as always, the indexed terms may be **stemmed** first, so *jealous* and *jealousy* would be the same dimension.

## 3.2 Measuring similarity: why not Euclidean distance?

A first idea would be to measure how far apart two document vectors are, using the magnitude of their **difference** (Euclidean distance, P02L06). This has a serious drawback: two documents with **very similar content** can be far apart simply because **one is much longer**. Their relative distributions of terms may be identical, while their absolute term frequencies differ greatly. (Recall P02L06: a document concatenated with itself is at Euclidean distance $`\Vert \vec V\Vert`$ from the original, but says exactly the same thing.)

## 3.3 Cosine similarity

To compensate for document length, the standard similarity of two documents is the **cosine** of the angle between their vectors:

```math
\boxed{\ \text{sim}(d_1, d_2) = \frac{\vec V(d_1) \cdot \vec V(d_2)}{|\vec V(d_1)|\;|\vec V(d_2)|}\ }
```

- The **numerator** is the **dot product** (inner product): $`\vec x \cdot \vec y = \sum_{i=1}^{M} x_i y_i`$.
- The **denominator** is the product of the **Euclidean lengths**: $`|\vec V(d)| = \sqrt{\sum_{i=1}^{M} V_i^2(d)}`$.

**Length normalization.** Dividing by the lengths turns each vector into a **unit vector**, $`\vec v(d) = \vec V(d) / |\vec V(d)|`$, so the formula becomes simply
```math
\text{sim}(d_1, d_2) = \vec v(d_1) \cdot \vec v(d_2).
```
Normalizing removes the effect of length entirely: only the **direction** of the vector, the **proportions** of the terms, matters.

For vectors with non-negative components, such as term weights, the cosine lies between **0** (no terms in common) and **1** (same proportions of terms).

> **Complement: cosine versus Euclidean distance on unit vectors.** For unit vectors, $`|\vec u - \vec v|^2 = 2 - 2\,\vec u \cdot \vec v`$. So **after length normalization**, ranking by Euclidean distance and ranking by cosine similarity give exactly the **same order**. The problem in 3.2 is caused by lengths, and normalization removes it.

## 3.4 Worked example: normalizing (MRS Example 6.2)

Take the raw tf values of the three documents in 2.8. Their Euclidean lengths:
- Doc1: $`\sqrt{27^2 + 3^2 + 0^2 + 14^2} = \sqrt{934} \approx 30.56`$
- Doc2: $`\sqrt{4^2 + 33^2 + 33^2 + 0^2} = \sqrt{2194} \approx 46.84`$
- Doc3: $`\sqrt{24^2 + 0^2 + 29^2 + 17^2} = \sqrt{1706} \approx 41.30`$

Dividing each component by its document's length gives the normalized vectors:

| Term | Doc1 | Doc2 | Doc3 |
|---|---|---|---|
| *car* | 0.88 | 0.09 | 0.58 |
| *auto* | 0.10 | 0.71 | 0 |
| *insurance* | 0 | 0.71 | 0.70 |
| *best* | 0.46 | 0 | 0.41 |

Each column now has length 1.

## 3.5 Worked example: three novels (MRS Example 6.3)

Occurrences of three terms in Jane Austen's *Sense and Sensibility* (SaS) and *Pride and Prejudice* (PaP), and Emily Brontë's *Wuthering Heights* (WH):

| Term | SaS | PaP | WH |
|---|---|---|---|
| *affection* | 115 | 58 | 20 |
| *jealous* | 10 | 7 | 11 |
| *gossip* | 2 | 0 | 6 |

Normalized to unit length (raw tf, as if these were the only three terms):

| Term | SaS | PaP | WH |
|---|---|---|---|
| *affection* | 0.996 | 0.993 | 0.847 |
| *jealous* | 0.087 | 0.120 | 0.466 |
| *gossip* | 0.017 | 0 | 0.254 |

Cosine similarities:
- $`\text{sim}(\text{SaS}, \text{PaP}) = 0.996 \cdot 0.993 + 0.087 \cdot 0.120 + 0.017 \cdot 0 \approx`$ **0.999**
- $`\text{sim}(\text{SaS}, \text{WH}) \approx`$ **0.888**

The two Austen novels are almost identical in their use of these terms, and both differ from Brontë's. This is the idea behind finding **"more like this"** documents: compute the cosine between a given document and every other one, and return the highest.

(As MRS notes, *affection* and *jealous* occur in all three documents, so their tf-idf weight would be **0** in most formulations. The example uses raw tf only, to keep the arithmetic visible.)

## 3.6 Queries as vectors

The decisive step: a **query** can be represented as a vector in the **same space**, by treating it as a very short document (a bag of words). The score of a document is then its cosine similarity with the query:

```math
\boxed{\ \text{score}(q, d) = \frac{\vec V(q) \cdot \vec V(d)}{|\vec V(q)|\;|\vec V(d)|}\ }
```

**Example.** The query *jealous gossip* becomes the vector $`(0, 1, 1)`$ on the axes (affection, jealous, gossip), normalized to $`\vec v(q) = (0, 0.707, 0.707)`$. Its dot products with the novels' unit vectors from 3.5:

| Novel | Score |
|---|---|
| WH | $`0.707 \times 0.466 + 0.707 \times 0.254 \approx`$ **0.509** |
| PaP | $`0.707 \times 0.120 + 0.707 \times 0 \approx`$ **0.085** |
| SaS | $`0.707 \times 0.087 + 0.707 \times 0.017 \approx`$ **0.074** |

*Wuthering Heights* ranks first, by far.

**Two properties of cosine scoring:**
- A document can score well **even if it doesn't contain every query term**. Unlike Boolean AND, ranking degrades gracefully.
- In practice, the number of dimensions equals the vocabulary size $`M`$, often hundreds of thousands, not three.

---

# Section 4: Computing scores (MRS 6.3.3)

## 4.1 Different weights for queries and documents (MRS Example 6.4)

The weights of the query vector and the document vectors don't have to be computed the same way. MRS's example: the query *best car insurance*, on a collection of $`N = 1{,}000{,}000`$ documents.

- **Query weights:** just the **idf** of each query term (0 for terms not in the query).
- **Document weights:** raw tf, **no idf**, with **Euclidean normalization**.

| Term | Query tf | df | idf | $`w_{t,q}`$ | Doc tf | Doc wf | $`w_{t,d}`$ (normalized) | $`w_{t,q} \times w_{t,d}`$ |
|---|---|---|---|---|---|---|---|---|
| *auto* | 0 | 5,000 | 2.3 | 0 | 1 | 1 | 0.41 | 0 |
| *best* | 1 | 50,000 | 1.3 | 1.3 | 0 | 0 | 0 | 0 |
| *car* | 1 | 10,000 | 2.0 | 2.0 | 1 | 1 | 0.41 | 0.82 |
| *insurance* | 1 | 1,000 | 3.0 | 3.0 | 2 | 2 | 0.82 | 2.46 |

The document's length is $`\sqrt{1^2 + 0^2 + 1^2 + 2^2} = \sqrt 6 \approx 2.45`$, so its normalized weights are $`1/2.45 \approx 0.41`$ and $`2/2.45 \approx 0.82`$. The score is $`0 + 0 + 0.82 + 2.46 =`$ **3.28** (3.27 without rounding).

Note how *insurance*, the rarest query term (highest idf) and the one occurring twice in the document, contributes most of the score.

## 4.2 Sparse vectors and the inverted index

Computing the cosine of the query with **every** document would be very expensive: each dot product could involve tens of thousands of dimensions. But two facts make it cheap (a complement that explains MRS's algorithm):

1. **The query vector is sparse.** Only the few query terms have nonzero weights, so the dot product $`\sum_t w_{t,q}\, w_{t,d}`$ only needs the **query terms**.
2. **A document contributes to a term's sum only if it contains the term**, so only documents in that term's **postings list** are affected.

So the score can be computed by reading only the **postings lists of the query terms**. That's exactly what the inverted index provides.

## 4.3 The CosineScore algorithm (MRS Figure 6.14)

```
CosineScore(q)
1   float Scores[N] = 0
2   initialize Length[N]
3   for each query term t
4       calculate w(t,q) and fetch the postings list for t
5       for each pair (d, tf(t,d)) in the postings list
6           Scores[d] += wf(t,d) × w(t,q)
7   read the array Length[d]
8   for each d
9       Scores[d] = Scores[d] / Length[d]
10  return the top K components of Scores[]
```

- **Scores** holds one running score per document. Its entries are called **accumulators**.
- **Length** holds each document's normalization factor (its vector length), computed once in advance.
- **Lines 3–6** add each query term's contribution to the score of every document in its postings list, **one term at a time**. This is called **term-at-a-time** scoring.
- **Lines 8–9** divide by the document lengths: this is the cosine normalization.
- **Line 10** picks the $`K`$ highest scores.

**What the postings must store.** Storing a precomputed floating-point weight in every posting would be wasteful. Instead:
- store the **term frequency** $`\text{tf}_{t,d}`$ in each posting (P03L09b, Bridge), and
- store $`N / \text{df}_t`$ (or $`\text{df}_t`$) once, at the **head of the postings list**, so the idf is computed when needed.

**Selecting the top K.** Sorting all $`N`$ scores would be wasteful when we only need $`K`$ of them. MRS uses a **priority queue implemented as a heap** (P04L13): building the heap takes at most $`2N`$ comparisons, and each of the $`K`$ top scores is then extracted in $`O(\log N)`$ comparisons. Search engines typically use $`K = 10`$.

**Two ways to traverse the postings.** The algorithm doesn't fix the order:
- **term-at-a-time**: one query term's postings list after another, as above;
- **document-at-a-time**: all the query terms' postings lists **concurrently**, finishing each document's score before moving to the next, like the merge in a postings intersection (P03L11).

MRS Chapter 7 develops faster techniques and approximations, such as stopping early when the remaining contributions are small.

## 4.4 In Python

A minimal tf-idf and cosine computation, on the MRS three-document example:

```python
import numpy as np
tf = np.array([[27, 4, 24], [3, 33, 0], [0, 33, 29], [14, 0, 17]])  # terms × docs
idf = np.array([1.65, 2.08, 1.62, 1.5])
W = tf * idf[:, None]                    # tf-idf weights, one column per document
V = W / np.linalg.norm(W, axis=0)        # length-normalize each document
q = np.array([1, 0, 1, 0]) * idf         # query "car insurance", idf-weighted
scores = V.T @ (q / np.linalg.norm(q))   # cosine of the query with each document
# array([0.64, 0.48, 0.92])
```

Compare with the overlap scores in 2.8 (Doc1 44.55, Doc2 60.06, Doc3 86.58). Doc3 is still first, but **Doc1 now beats Doc2**. Doc2 scored high on the overlap score partly because it's long, with large counts of *auto* and *insurance*; once lengths are normalized, Doc1's strong focus on *car* counts for more. **Normalization can change the ranking.**

In practice, `sklearn.feature_extraction.text.TfidfVectorizer` builds tf-idf vectors from raw text. Its default formula differs slightly from MRS: it uses natural logarithms, a smoothed idf, $`\ln\frac{1 + N}{1 + \text{df}_t} + 1`$, and normalizes each document vector to length 1.

---

# Section 5: Variants of tf-idf (MRS 6.4, supplementary)

Vector-space systems differ mainly in **how they weight** the document vector $`\vec V(d)`$ and the query vector $`\vec V(q)`$. MRS describes the choices with the **SMART notation**, named after an early retrieval system. A scheme is written **ddd.qqq**: three letters for the document weighting and three for the query weighting. In each triplet:

| Position | Component | Common options |
|---|---|---|
| 1st letter | **Term frequency** | **n** natural: $`\text{tf}_{t,d}`$ · **l** logarithm: $`1 + \log \text{tf}_{t,d}`$ · **b** boolean: 1 if $`\text{tf} > 0`$ · **a** augmented |
| 2nd letter | **Document frequency** | **n** none: 1 · **t** idf: $`\log \frac{N}{\text{df}_t}`$ · **p** probabilistic idf |
| 3rd letter | **Normalization** | **n** none · **c** cosine: $`1 / \sqrt{w_1^2 + \dots + w_M^2}`$ · **u** pivoted unique · **b** byte size |

A very standard scheme is **lnc.ltc**:
- **documents**: logarithmic tf, **no idf**, cosine normalization;
- **queries**: logarithmic tf, **idf**, cosine normalization.

Leaving idf out of the document vectors is done for both effectiveness and efficiency: the idf is applied once, on the query side.

Other variants include:
- **maximum tf normalization** (MRS 6.4.2), which divides each tf by the largest tf in the document;
- **pivoted document length normalization** (MRS 6.4.4), which corrects the tendency of cosine normalization to favor short documents too much: longer documents are sometimes more likely to be relevant, for example when they cover several topics;
- **smoothed idf** formulas in software libraries, such as $`\log \frac{N}{1 + \text{df}_t}`$, and different logarithm bases (2, $`e`$, or 10). The base, as shown in 2.5, doesn't change rankings.

**When an exam or library says "tf-idf," check which variant is meant:** raw or logarithmic tf, which idf formula, and whether vectors are normalized.

---

## Glossary

| Term | Meaning |
|---|---|
| Boolean retrieval | Queries combine terms with AND, OR, NOT; documents match or don't |
| Free text query | A query typed as plain words, without operators |
| Ranked retrieval | Every document gets a score; results returned in score order |
| Term frequency $`\text{tf}_{t,d}`$ | Number of occurrences of term $`t`$ in document $`d`$ |
| Bag-of-words model | A document described by its term counts, ignoring order |
| Collection frequency $`\text{cf}_t`$ | Total occurrences of $`t`$ in the collection |
| Document frequency $`\text{df}_t`$ | Number of documents containing $`t`$ |
| Inverse document frequency $`\text{idf}_t`$ | $`\log(N / \text{df}_t)`$: high for rare terms, 0 for terms in every document |
| tf-idf | $`\text{tf}_{t,d} \times \text{idf}_t`$, the weight of $`t`$ in $`d`$ |
| Overlap score | Score of a document as the sum of its weights for the query terms |
| Sublinear (logarithmic) tf | $`\text{wf}_{t,d} = 1 + \log \text{tf}_{t,d}`$ for $`\text{tf} > 0`$ |
| Vector-space model | Documents (and queries) as vectors with one dimension per term |
| Term-document matrix | $`M \times N`$ matrix of term weights, one column per document |
| Dot product | $`\vec x \cdot \vec y = \sum_i x_i y_i`$ |
| Euclidean length | $`\lvert\vec V\rvert = \sqrt{\sum_i V_i^2}`$ |
| Length normalization | Dividing a vector by its length to get a unit vector |
| Cosine similarity | $`\frac{\vec V(d_1) \cdot \vec V(d_2)}{\lvert\vec V(d_1)\rvert\,\lvert\vec V(d_2)\rvert}`$: the cosine of the angle between two vectors |
| Accumulator | A running score for one document during query processing |
| Term-at-a-time | Adding each query term's contributions to all documents, one term at a time |
| Document-at-a-time | Traversing all query terms' postings together, scoring one document at a time |
| Top K retrieval | Returning only the $`K`$ highest-scoring documents, typically with a heap |
| SMART notation | ddd.qqq codes describing document and query weighting schemes (e.g., lnc.ltc) |
| Pivoted length normalization | A correction to cosine normalization that accounts for document length |

---

## Key takeaways

1. **Boolean retrieval** decides match or no match; **ranked retrieval** scores and orders documents, which suits free text queries.
2. **tf** measures how much a document is about a term; the **bag-of-words** model keeps counts and drops order.
3. **df**, not cf, measures how widespread a term is: *try* and *insurance* have the same cf, but *insurance* is concentrated in far fewer documents.
4. **idf = log(N / df)** rewards rare terms and gives **0** to terms in every document, doing smoothly what a stop list does by hand. The **base** of the logarithm doesn't change rankings.
5. **tf-idf = tf × idf** is highest for terms occurring often in few documents. Summed over query terms, it gives a simple **score**.
6. In the **vector-space model**, documents and queries are vectors of term weights. **Cosine similarity** compares their **directions**, removing the effect of **length**; on unit vectors it's just a dot product.
7. Because vectors are sparse, scores are computed from the **postings lists of the query terms** only, with **accumulators** (CosineScore), and the **top K** are selected with a **heap**.
8. Many **variants** exist (logarithmic tf, SMART schemes such as lnc.ltc, smoothed idf): always check which one is meant.

---

## Self-check questions

1. Give two reasons why Boolean retrieval is insufficient for most users.
2. What information does the bag-of-words model lose? Give an example.
3. Two terms have the same collection frequency, but one appears in 10 times fewer documents. Which should get the higher weight, and why is df better than cf here?
4. Compute the idf (base 10) of a term with $`\text{df}_t = 1{,}000`$ in a collection of $`N = 1{,}000{,}000`$ documents. What is the idf of a term in every document?
5. Why is the idf of a term always finite?
6. Compare a term with idf 0 with the use of a stop list.
7. How does the base of the logarithm in idf affect the scores, and the ranking, of documents?
8. A term occurs 5 times in a document and has idf 2. What is its tf-idf weight? Can a tf-idf weight exceed 1?
9. Compute the logarithmic (sublinear) tf weight for $`\text{tf} = 100`$ (base 10). Why use it?
10. Why is Euclidean distance between raw document vectors a poor measure of similarity?
11. Normalize the vector $`(3, 4)`$ to unit length. What is the cosine similarity of $`(3, 4)`$ and $`(6, 8)`$?
12. Compute the cosine similarity of $`(1, 2, 0)`$ and $`(2, 1, 1)`$.
13. Can a document get a positive cosine score for a query when it doesn't contain all the query terms?
14. In MRS Example 6.4, why does *insurance* contribute most of the score?
15. Why does CosineScore only need the postings lists of the query terms?
16. What are accumulators, and what does "term-at-a-time" mean?
17. Why store $`\text{tf}_{t,d}`$ in the postings and $`N / \text{df}_t`$ at the head of each list, instead of precomputed weights?
18. Why use a heap to select the top K documents instead of sorting all scores?
19. What does **lnc.ltc** mean?
20. For unit vectors $`\vec u`$ and $`\vec v`$, show that $`|\vec u - \vec v|^2 = 2 - 2\,\vec u \cdot \vec v`$. What does this imply for ranking?

---

## Answers

1. It gives **no ranking** (all matches are equally good), and it tends to return **too few** (AND) or **too many** (OR) results, so writing good queries takes skill; most users type **free text** queries anyway.
2. **Word order.** *"Mary is quicker than John"* and *"John is quicker than Mary"* have the same bag of words.
3. The term in **fewer documents**: it's concentrated, so documents containing it are more likely to be about it (like *insurance* versus *try*). cf counts total occurrences and can't tell concentrated terms from spread-out ones; df can.
4. $`\log_{10}(10^6 / 10^3) = \log_{10} 10^3 =`$ **3**. A term in every document: $`\log_{10}(N/N) = \log_{10} 1 =`$ **0**.
5. Every dictionary term occurs in at least one document, so $`\text{df}_t \ge 1`$ and $`N/\text{df}_t \le N`$: the logarithm is at most $`\log N`$.
6. A term with idf 0 contributes nothing to any score, just as if it had been **stopped**, but without removing it from the index, so phrase queries and other uses still work. idf achieves smoothly, and automatically, what a stop list does by hand.
7. Changing the base multiplies every idf, and so every score, by the **same constant** ($`1/\log_b a`$). Scores change, but the **ranking doesn't**.
8. $`5 \times 2 =`$ **10**. Yes: tf-idf weights are **not bounded by 1** (raw tf can be large, and idf can exceed 1). Only after normalization are components at most 1.
9. $`1 + \log_{10} 100 = 1 + 2 =`$ **3**. Because 100 occurrences don't carry 100 times the significance of one: the logarithm gives diminishing returns.
10. Two documents with the **same proportions** of terms can be far apart just because **one is longer**: Euclidean distance mixes up content and length.
11. Length $`\sqrt{9 + 16} = 5`$, so the unit vector is $`(0.6, 0.8)`$. $`(6, 8) = 2 \times (3, 4)`$ points in the same direction, so the cosine is **1**.
12. Dot product $`1 \cdot 2 + 2 \cdot 1 + 0 \cdot 1 = 4`$; lengths $`\sqrt 5`$ and $`\sqrt 6`$; cosine $`4 / \sqrt{30} \approx`$ **0.730** (an angle of about 43°).
13. **Yes.** The score sums contributions from the query terms the document does contain. Unlike Boolean AND, missing terms just lower the score.
14. It has the **highest idf** (3.0, the rarest term, df = 1,000) and the **highest tf** in the document (2), giving the largest product: 3.0 × 0.82 = 2.46.
15. Because the query vector is **zero** for all other terms, and a document contributes to a term's part of the dot product only if it **contains** the term, which is exactly its postings list.
16. **Accumulators** are the running scores, one per document (the Scores array). **Term-at-a-time** means processing the query terms one by one, adding each term's contributions to the accumulators of all documents in its postings list.
17. A precomputed weight would be a **floating-point number** in every posting, which wastes space. tf is a small integer, and $`N/\text{df}_t`$ is the same for the whole list, so storing it **once** suffices; the weight is computed when needed.
18. Only $`K`$ (say 10) of the $`N`$ scores are needed. Building a heap takes at most $`2N`$ comparisons, and each of the top $`K`$ is extracted in $`O(\log N)`$, so the total is about $`2N + K\log N`$, versus $`\Theta(N \log N)`$ to sort everything.
19. **Documents:** **l**ogarithmic tf, **n**o idf, **c**osine normalization. **Queries:** **l**ogarithmic tf, idf (**t**), **c**osine normalization.
20. $`|\vec u - \vec v|^2 = \vec u\cdot\vec u - 2\,\vec u\cdot\vec v + \vec v\cdot\vec v = 1 - 2\,\vec u\cdot\vec v + 1 = 2 - 2\,\vec u\cdot\vec v`$. Distance decreases exactly as cosine increases, so on **normalized** vectors, ranking by Euclidean distance and by cosine similarity give the **same order**.

---

## Connections

| Topic in this lesson | Developed in |
|---|---|
| Inverted index, postings with tf, df in the dictionary | P03L09b (Bridge section) |
| Stop words versus idf | P03L09b, 2.2 |
| Intersecting postings lists; document-at-a-time traversal | P03L11 (inverted indexes for queries) |
| Cosine distance and its properties | P02L06 (distance measures) |
| Sparse vectors, bag of words | P01L02 (types of data) |
| Logarithms as information ($`\log_2 N`$ bits) | P01L03 (binary search), P03L09a (bits) |
| Heaps for top K selection | P04L13 (priority queues and heaps) |
| Document vectors for clustering | P05L15–P05L17 (clustering) |
| The term-document matrix and dimensionality reduction | P06L18–P06L20 (PCA); MRS Chapter 18 (latent semantic indexing) |
