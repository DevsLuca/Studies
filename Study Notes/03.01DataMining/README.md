# Algorithmic Methods of Data Mining and Laboratory

## Index

### Reference key

| Abbreviation | Source |
|---|---|
| **Notes** | A. Anagnostopoulos, *Some Basic Computer-Science Concepts for Data Scientists* (course notes) |
| **A** | C. Aggarwal, *Data Mining: The Textbook* |
| **LRU** | J. Leskovec, A. Rajaraman, J. Ullman, *Mining of Massive Datasets* |
| **MRS** | C. D. Manning, P. Raghavan, H. Schütze, *Introduction to Information Retrieval* |
| **CLRS** | T. Cormen, C. Leiserson, R. Rivest, C. Stein, *Introduction to Algorithms* (3rd edition numbering) |
| **DPV** | S. Dasgupta, C. Papadimitriou, U. Vazirani, *Algorithms* |
| **MML** | M. Deisenroth, A. Faisal, C. S. Ong, *Mathematics for Machine Learning* |
| **Slides** | Course slides |

For each lesson, **Syllabus** lists the readings assigned by the professor, and **Supplementary** lists other chapters covering the same material. Each topic is followed by its main source.

---

## Part 1: Foundations

### P01L01 · Introduction to Data Science and Data Mining
> **Syllabus:** Slides (Introduction to Sapienza's Data Science; Introduction to data mining) · **Supplementary:** A 1.1–1.2, 1.4–1.7; LRU 1.1

1. **What data mining is** · A 1.1; LRU 1.1
   - Data science and data mining
   - Sources of large-scale data
2. **The data mining process** · A 1.2
   - Data collection
   - Data preprocessing: feature extraction, cleaning, integration, feature selection
   - Analytical processing
   - Example: product recommendations from Web logs
3. **The four building blocks** · A 1.4.1–1.4.4
   - The data matrix view; supervised versus unsupervised problems
   - Association pattern mining
   - Clustering
   - Outlier detection
   - Classification
4. **Complex data types and scalability** · A 1.4.5, 1.5
   - How dependency-oriented data changes the problems
   - Large data and data streams
5. **Application scenarios** · A 1.6
   - Product placement, recommendations, medical diagnosis, Web log anomalies

### P01L02 · Types of Data
> **Syllabus:** lecture of Sept 28 · **Supplementary:** A 1.3

1. **Two families of data** · A 1.3
   - Nondependency-oriented and dependency-oriented data
   - Terminology for records and attributes
2. **Multidimensional data** · A 1.3.1.1–1.3.1.2
   - Quantitative attributes
   - Categorical and mixed attributes
   - Binary data
3. **Set and text data** · A 1.3.1.3–1.3.1.4
   - Set and transaction data
   - Text as strings and as vectors; the document-term matrix
   - Sparsity and bag of words
4. **Dependency-oriented data** · A 1.3.2
   - Implicit and explicit dependencies; contextual and behavioral attributes
   - Time series
   - Discrete sequences and strings
   - Spatial and spatiotemporal data; trajectories
   - Network and graph data
5. **Data types and similarity measures** · A 3.1; LRU 3.5

### P01L03 · Analysis of Algorithms
> **Syllabus:** Notes 5.0–5.5 · **Supplementary:** CLRS 2.1–2.2, 3, 4

1. **Algorithms and correctness** · Notes 5.0–5.1; CLRS 2.1
   - Problems, instances, algorithms, and pseudocode
   - MaxFind and loop invariants
2. **Counting steps** · Notes 5.1; CLRS 2.2
   - The RAM model
   - Best, worst, and average case
3. **Asymptotic notation** · Notes 5.2; CLRS 3.1
   - Big O, Big Ω, Big Θ: definitions and proofs
   - Practical rules and the growth hierarchy
4. **Optimality and prefix sums** · Notes 5.3–5.4
   - Upper bounds versus lower bounds
   - Closing the gap: PrefixSum and PrefixSumFast
5. **Recursion** · Notes 5.5; CLRS 4
   - Recurrence relations: unrolling and induction
   - Factorial, Fibonacci, and binary search
6. **Tools for analyzing running time** · CLRS 3, 4, Appendix A
   - Summations, loop patterns, and common recurrences

### P01L04 · Computational Complexity
> **Syllabus:** Notes 6.0–6.1 · **Supplementary:** CLRS 34

1. **Polynomial time** · Notes 6.0; CLRS 34.1
   - Polynomial time as "efficient"
   - Input size in bits; pseudo-polynomial time
2. **The classes P and NP** · Notes 6.0; CLRS 34.1–34.2
   - Decision problems
   - P, NP, and verification
   - P ⊆ NP and the P versus NP question
3. **Reductions** · Notes 6.0; CLRS 34.3
   - Polynomial-time reductions
   - Examples: maximum and sorting; Hamiltonian cycle and TSP
4. **NP-completeness** · Notes 6.0; CLRS 34.3–34.4
   - NP-complete problems and the Cook–Levin theorem
   - NP-hard problems
   - Worst-case hardness
5. **Common NP-complete problems** · Notes 6.1; CLRS 34.5
   - TSP, Hamiltonian path, knapsack, set cover, maximum clique, subset sum

---

## Part 2: Distances and Dynamic Programming

### P02L05 · Approximation Algorithms and Heuristics
> **Syllabus:** Notes 6.2 · **Supplementary:** CLRS 35.2–35.3

1. **Solving hard problems in practice** · Notes 6.2
   - Exact algorithms, approximation algorithms, heuristics
2. **Approximation algorithms** · Notes 6.2; CLRS 35 (introduction)
   - The approximation ratio
   - Proving guarantees with a bound on the optimum
   - Practical limits
3. **Examples of approximation algorithms** · CLRS 35.2–35.3
   - Metric TSP: the 2-approximation and Christofides' algorithm
   - Greedy set cover
   - Knapsack
4. **Heuristics** · Notes 6.2
   - Constructive heuristics
   - Local search; local and global optima
   - Metaheuristics: simulated annealing, tabu search, ant colony optimization
5. **Choosing an approach** · Notes 6.2

### P02L06 · Distance Measures
> **Syllabus:** LRU 3.5.0–3.5.3, 3.5.6 · **Supplementary:** LRU 3.5.4; A 3.2–3.3

1. **The definition of a distance measure** · LRU 3.5.1
   - The four axioms
   - Euclidean and non-Euclidean spaces
2. **Euclidean distances** · LRU 3.5.2; A 3.2.1
   - The Lᵣ family: L₁, L₂, L∞
   - Functions that are not metrics
   - Scaling and the curse of dimensionality
3. **Jaccard distance** · LRU 3.5.3, 3.3.3
   - Jaccard similarity and distance
   - The triangle inequality via minhashing
4. **Cosine and Hamming distance** · LRU 3.5.4, 3.5.6; A 3.3
   - Cosine distance, and why it suits text
   - Hamming distance
5. **Choosing a distance measure** · A 3.2–3.3
   - Jaccard versus Hamming on sparse data
   - Matching measures to data types

### P02L07 · Edit Distance
> **Syllabus:** LRU 3.5.5; A 3.4.2.1–3.4.2.2 · **Supplementary:** MRS 3.3.3

1. **Strings and edit distance** · LRU 3.5.5
   - Why strings need their own distance
   - Edit distance with insertions and deletions; bounds
   - Edit distance as a metric
2. **The longest common subsequence** · LRU 3.5.5; A 3.4.2.2
   - Subsequences and substrings
   - The LCS as a similarity measure
3. **Computing edit distance** · LRU 3.5.5; A 3.4.2.1–3.4.2.2; Notes 8.1
   - The identity ED = |x| + |y| − 2·|LCS|
   - The LCS and edit-distance recurrences
4. **General edit distance** · A 3.4.2.1; MRS 3.3.3
   - Replacements and weighted costs
   - Symmetry and asymmetry
   - Relation to the insertion-and-deletion definition
5. **Comparing Hamming distance, edit distance, and LCS** · LRU 3.5.5–3.5.6; A 3.4.2

### P02L08 · Dynamic Programming
> **Syllabus:** Notes 8.1 · **Supplementary:** CLRS 15, 24.1, 25.2

1. **Foundations of dynamic programming** · Notes 8.1; CLRS 15.3
   - Optimal substructure and overlapping subproblems
   - Memoization and tabulation
   - Designing and proving a DP
   - The DAG view
2. **Problems on sequences** · Notes 5.5, 8.1; CLRS 15.4
   - Fibonacci and climbing stairs
   - Longest increasing subsequence
   - Longest common subsequence
   - Edit distance and the DP table
3. **Optimization problems** · CLRS 15.2
   - Coin change
   - 0/1 knapsack
   - Matrix chain multiplication
4. **Problems on graphs** · CLRS 24.1, 25.2
   - Bellman–Ford
   - Floyd–Warshall
5. **1D k-means and recurring DP patterns** · Whiteboard and code (Nov 10)

---

## Part 3: Data Representation and Text Mining

### P03L09 · Data Representation and Text Preprocessing
> **Syllabus:** Notes 1–4; MRS 2.0–2.2 · **Supplementary:** A 13.2

1. **Representing information** · Notes 1–2
   - Binary and hexadecimal number systems
   - Bits, bytes, and words
   - Integers, floating-point numbers, and characters (ASCII, Unicode)
2. **Computer architecture** · Notes 3
   - CPU, registers, cores, and cache
   - Internal and external memory
   - Memory addresses and word alignment
3. **Python types and memory** · Notes 4
   - Objects and variables
   - Lists and the cost of list operations
   - Sets and dictionaries
4. **Documents and character sequences** · MRS 2.1
   - Obtaining the character sequence of a document
   - Choosing a document unit
5. **Determining the vocabulary** · MRS 2.2; A 13.2
   - Tokenization
   - Stop words
   - Normalization
   - Stemming and lemmatization

### P03L10 · Vector-Space Model and tf-idf
> **Syllabus:** MRS 1.0–1.4, 6.2–6.3 · **Supplementary:** A 13.2.1

1. **Boolean retrieval** · MRS 1.1–1.2, 1.4
   - An example information retrieval problem
   - Building an inverted index
   - Boolean versus ranked retrieval
2. **Term frequency and weighting** · MRS 6.2
   - Term frequency
   - Inverse document frequency
   - tf-idf weighting
3. **The vector-space model** · MRS 6.3.1–6.3.2
   - Documents as vectors
   - Dot products and cosine similarity
   - Queries as vectors
4. **Ranking documents** · MRS 6.3.3, 1.4
   - Scoring documents against a query
   - Comparing Boolean and ranked results

### P03L11 · Inverted Indexes for Queries
> **Syllabus:** MRS 1.3, 6.3 · **Supplementary:** MRS 2.3, 7.1

1. **The inverted index** · MRS 1.2
   - Dictionary and postings lists
   - Index construction: sorting and grouping terms
2. **Conjunctive queries** · MRS 1.3; MRS 2.3
   - Intersecting postings lists
   - Running time of the intersection
   - Query optimization: processing terms in order of frequency
3. **Boolean queries** · MRS 1.3
   - AND, OR, and NOT
   - Processing general Boolean queries
4. **Computing vector scores** · MRS 6.3.3; MRS 7.1
   - Term-at-a-time scoring with accumulators
   - Normalizing by document length
   - Selecting the top K documents

---

## Part 4: Sorting, Data Structures, and Hashing

### P04L12 · Sorting
> **Syllabus:** CLRS on mergesort (2.3) and quicksort (7) · **Supplementary:** CLRS 4, 8.1

1. **Divide and conquer** · CLRS 2.3.1; CLRS 4
   - The divide-and-conquer approach
   - Recurrences for divide-and-conquer algorithms
2. **Mergesort** · CLRS 2.3
   - The merge procedure
   - Correctness
   - Analysis: Θ(n log n)
3. **Quicksort** · CLRS 7.1–7.2
   - Partitioning
   - Worst-case, best-case, and balanced partitions
4. **Randomized quicksort** · CLRS 7.3–7.4
   - Random pivot selection
   - Expected running time
5. **Comparing sorting algorithms** · CLRS 8.1
   - Running time and memory use
   - The lower bound for comparison sorting

### P04L13 · Data Structures, Priority Queues, and Heaps
> **Syllabus:** Notes 7.0, 7.1.1, 7.5; CLRS on heaps and heapsort (6) · **Supplementary:** Notes 7.1.2, 7.1.4

1. **Data structures** · Notes 7.0
   - Abstract data types and concrete data structures
2. **Abstract data types** · Notes 7.1.1, 7.1.2, 7.1.4
   - Queue
   - Stack
   - Priority queue
3. **Binary heaps** · CLRS 6.1
   - The heap property
   - Representing a heap as an array
4. **Heap operations** · CLRS 6.2–6.3, 6.5
   - Maintaining the heap property
   - Building a heap
   - Inserting, finding, and extracting the maximum
5. **Applications** · CLRS 6.4–6.5
   - Heapsort
   - Implementing a priority queue with a heap

### P04L14 · The Map ADT and Hashing
> **Syllabus:** Notes 7.1.4; DPV on hashing (1.5) · **Supplementary:** Notes 7.1.3; CLRS 11

1. **The map ADT** · Notes 7.1.3
   - Operations: set, get, exists, delete
   - Implementations: hash tables and balanced trees
2. **Hash tables** · DPV 1.5; CLRS 11.1–11.2
   - Hash functions
   - Collisions and chaining
   - Load factor and expected running time
3. **Universal hashing** · DPV 1.5; CLRS 11.3.3
   - Families of hash functions
   - A universal family for fixed-size keys
   - Expected cost of operations
4. **Hashing in practice** · Notes 4; CLRS 11.2
   - Choosing the table size
   - Python dictionaries and sets

---

## Part 5: Clustering

### P05L15 · Introduction to Clustering and Hierarchical Clustering
> **Syllabus:** LRU 7.0–7.2 · **Supplementary:** A 6.1, 6.4; MRS 17.1–17.2

1. **Introduction to clustering** · LRU 7.1; A 6.1
   - Points, spaces, and distances
   - Clustering strategies: hierarchical and point assignment
   - The curse of dimensionality
2. **Hierarchical clustering in Euclidean spaces** · LRU 7.2.1; A 6.4.1; MRS 17.1
   - Agglomerative clustering with centroids
   - Dendrograms
3. **Efficiency of hierarchical clustering** · LRU 7.2.2; MRS 17.2.1
   - The naive algorithm
   - Speeding up with priority queues
4. **Controlling hierarchical clustering** · LRU 7.2.3; A 6.4.1.1; MRS 17.2–17.4
   - Distances between clusters: minimum, average, radius, diameter
   - When to stop merging
5. **Clustering in non-Euclidean spaces** · LRU 7.2.4
   - Clustroids

### P05L16 · The k-means Optimization Problem
> **Syllabus:** LRU 7.0–7.2; Slides on k-means · **Supplementary:** A 6.3; MRS 16.4

1. **The k-means problem** · Slides; LRU 7.1.2; A 6.3
   - Clustering as optimization
   - The k-means objective: within-cluster sum of squares
2. **Properties of the objective** · Slides; A 6.3.1; MRS 16.4
   - The mean as the optimal center
   - Assigning points to the nearest center
3. **The hardness of exact k-means** · Slides; Notes 6
   - NP-hardness in general
   - Why heuristics are needed
4. **Special cases** · Whiteboard and code (Nov 10)
   - One-dimensional data

### P05L17 · The k-means Algorithm and k-means++
> **Syllabus:** LRU 7.3; Slides on k-means · **Supplementary:** A 6.3.1; MRS 16.4

1. **Lloyd's algorithm** · LRU 7.3.1; Slides; A 6.3.1
   - Assignment and update steps
   - Running time per iteration
2. **Convergence** · Slides; MRS 16.4
   - Why the objective never increases
   - Convergence to a local optimum
3. **Initialization** · LRU 7.3.2; Slides
   - The effect of the initial centers
   - k-means++
   - The k-means++ approximation guarantee
4. **Choosing k** · LRU 7.3.3; MRS 16.4.1
   - The elbow method
5. **Scaling k-means** · LRU 7.3.4–7.3.5
   - The BFR algorithm

---

## Part 6: Dimensionality Reduction

### P06L18 · 1D k-means with Dynamic Programming, and PCA I
> **Syllabus:** Whiteboard and code on 1D k-means; Notes on PCA · **Supplementary:** MML 10.1–10.2; LRU 11.1–11.2; A 2.4.3.1

1. **1D k-means** · Whiteboard and code (Nov 10)
   - Why optimal clusters are contiguous
   - Cluster costs in constant time with prefix sums
   - The DP recurrence and its running time
2. **Dimensionality reduction** · Notes on PCA; MML 10.1; LRU 11 (introduction)
   - Why reduce dimensions
   - Projections onto lower-dimensional subspaces
3. **Principal component analysis** · Notes on PCA; MML 10.2; A 2.4.3.1
   - The problem setting
   - The maximum-variance perspective
   - The first principal component
4. **The covariance matrix** · Notes on PCA; MML 10.2; LRU 11.1
   - Centering the data
   - Covariance and its eigenvectors

### P06L19 · Principal Component Analysis II
> **Syllabus:** Notes on PCA · **Supplementary:** MML 10.2–10.6; LRU 11.1–11.3

1. **Eigenvectors and principal components** · Notes on PCA; MML 10.2; LRU 11.2
   - The eigendecomposition of the covariance matrix
   - The principal components as eigenvectors
2. **The projection perspective** · MML 10.3
   - Minimizing reconstruction error
   - Equivalence with maximizing variance
3. **Choosing the number of components** · Notes on PCA; MML 10.2–10.3
   - Explained variance
4. **Computing PCA** · MML 10.4–10.5; LRU 11.1.3, 11.3
   - Eigenvector computation and the singular value decomposition
   - PCA in high dimensions
5. **PCA in practice** · MML 10.6
   - Standardizing the data
   - Key steps of PCA
