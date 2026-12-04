# Algorithmic Methods of Data Mining and Laboratory

## Index

### Reference key

| Abbreviation | Source |
|---|---|
| **Notes** | A. Anagnostopoulos, *Some Basic Computer-Science Concepts for Data Scientists* (course notes) |
| **PCA** | A. Anagnostopoulos, C. Schwiegelshohn, *Principal Component Analysis and Application to k-Means* (course notes) |
| **Graphs** | A. Anagnostopoulos, *Introduction to Graph Concepts for Data Science* (course notes) |
| **R** | T. Roughgarden, *Algorithms Illuminated, Part 2: Graph Algorithms and Data Structures* |
| **R3** | T. Roughgarden, *Algorithms Illuminated, Part 3: Greedy Algorithms and Dynamic Programming* |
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
> **Syllabus:** Notes 8.1 · **Supplementary:** CLRS 15, 24.1, 25.2; A 3.4.2; LRU 3.5.5

1. **Foundations of dynamic programming** · Notes 8.1; CLRS 15.3
   - Optimal substructure and overlapping subproblems
   - Memoization and tabulation
   - Designing and proving a DP
   - The DAG view
2. **Problems on sequences** · Notes 5.5, 8.1; CLRS 15.4
   - Fibonacci and climbing stairs
   - Longest increasing subsequence
   - Longest common subsequence
   - Edit distance: the DP table; the insertion-and-deletion and general versions
3. **Optimization problems** · CLRS 15.2
   - Coin change
   - 0/1 knapsack
   - Matrix chain multiplication
4. **Problems on graphs** · CLRS 24.1, 25.2
   - Bellman–Ford
   - Floyd–Warshall
5. **1D k-means and recurring DP patterns** · Whiteboard and code (Nov 10)
   - 1D k-means: contiguous clusters, prefix sums, the O(kn²) recurrence
   - Prefix, two-sequence, interval, partition, and graph DPs

---

## Part 3: Data Representation and Text Mining

### P03L09a · Data Representation
> **Syllabus:** Notes 1–4

1. **Representing information** · Notes 1–2
   - Binary and hexadecimal number systems
   - Bits, bytes, and words; estimating memory
   - Integers: unsigned, signed, two's complement; overflow
   - Floating-point numbers: single and double precision, rounding, comparing floats
   - Characters: ASCII, Unicode code points, encodings (UTF-8), mojibake
2. **Computer architecture** · Notes 3
   - CPU, registers, clock frequency, cores, and cache (locality)
   - Internal and external memory; the memory hierarchy
   - Memory addresses, word alignment, and the address formula
3. **Python types and memory** · Notes 4
   - Objects and variables; namespaces; immutability
   - Lists: references, amortized appends, the cost of list operations, aliasing
   - Sets and dictionaries: hash tables and O(1) average lookups

### P03L09b · Text Preprocessing
> **Syllabus:** MRS 2.0–2.2 · **Supplementary:** MRS 1.1–1.2; A 13.2

1. **Documents and character sequences** · MRS 2.1
   - Obtaining the character sequence: encodings, formats, character entities, markup
   - Writing systems that aren't simply linear
   - Choosing a document unit: granularity, precision, and recall
2. **Determining the vocabulary** · MRS 2.2; A 13.2
   - Tokenization: tokens, types, terms; hard cases across languages
   - Stop words: stop lists and why modern systems avoid them
   - Normalization: equivalence classes, expansion lists, diacritics, case folding
   - Stemming and lemmatization: the Porter stemmer; effects on retrieval
   - The whole pipeline, from bytes to terms
3. **Bridge: from terms to an inverted index** · MRS 1.1–1.2
   - The term-document incidence matrix and its sparsity
   - Postings, postings lists, and the inverted index
   - Building the index by sorting (term, docID) pairs
   - Term frequency, document frequency, and collection frequency

### P03L10 · Vector-Space Model and tf-idf
> **Syllabus:** MRS 1.0–1.4, 6.2–6.3 · **Supplementary:** MRS 6.4, 7.1; A 13.2.1

1. **From Boolean to ranked retrieval** · MRS 1.1, 1.4
   - Information retrieval and the ad hoc task: information needs, queries, relevance
   - The Boolean retrieval model
   - Extended Boolean models and ranked retrieval
2. **Term frequency and weighting** · MRS 6.2, 6.4.1
   - Term frequency and the bag-of-words model
   - Document frequency versus collection frequency
   - Inverse document frequency
   - tf-idf weighting and scoring
   - Sublinear (logarithmic) term frequency
3. **The vector-space model** · MRS 6.3.1–6.3.2
   - Documents as vectors
   - Cosine similarity and length normalization
   - Queries as vectors
4. **Computing scores** · MRS 6.3.3; MRS 7.1
   - Query and document weights
   - The CosineScore algorithm: accumulators, term-at-a-time scoring
   - Selecting the top K documents with a heap
5. **Variants of tf-idf** · MRS 6.4
   - SMART notation (e.g., lnc.ltc)
   - Maximum tf normalization and pivoted length normalization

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
> **Syllabus:** Notes 7.1.4; DPV 1.5 · **Supplementary:** Notes 7.1.3; CLRS 11

1. **The map ADT** · Notes 7.1.3
   - Operations: set, get, exists, delete
   - Implementations: hash tables and balanced trees
2. **The problem hashing solves** · DPV 1.5
   - Example: about 250 active IP addresses out of 2³² possible
   - Array indexed by key (fast, but huge) versus linked list (small, but slow)
3. **Hash tables** · DPV 1.5.1; CLRS 11.2
   - A hash function gives each key a short "nickname": a position in the table
   - Buckets: each position holds a linked list of the keys mapped to it (chaining)
   - Space proportional to the number of items; fast lookups if buckets stay small
4. **Why one fixed hash function isn't enough** · DPV 1.5.2
   - Bad choices: the last or the first segment of an IP address
   - No single hash function works well for every set of data: many keys must share each position
   - The solution: choose the hash function at random from a family
5. **Universal hashing** · DPV 1.5.2; CLRS 11.3.3
   - The family h_a(x₁, …, x₄) = Σ aᵢxᵢ mod n, with n prime
   - Collision probability 1/n, and its proof using inverses modulo a prime
   - Expected bucket size below 2, by linearity of expectation
   - Universal families in general; choosing a prime table size about twice the number of items
6. **Hashing in practice** · Notes 4; CLRS 11.4
   - Python dictionaries and sets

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
> **Syllabus:** Whiteboard and code on 1D k-means; PCA 1–2 · **Supplementary:** MML 2.6, 3.8, 10.1; LRU 11.1

1. **1D k-means** · Whiteboard and code (Nov 10); DP notebook §11
   - Why optimal clusters are contiguous
   - Cluster costs in constant time with prefix sums
   - The DP recurrence and its running time
2. **Data as a matrix** · PCA 1
   - Points as rows of an n × d matrix
3. **Linear-algebra background** · PCA 2.1–2.2; MML 2.6
   - Orthogonal and orthonormal vectors; semi-orthogonal matrices
   - Matrix multiplication as a sum of rank-1 matrices
4. **Projections** · PCA 2.3–2.4; MML 3.8
   - Projecting a vector onto a unit vector: vvᵀx
   - Projecting onto a subspace: VₖVₖᵀx, and onto its orthogonal complement
   - Projecting a whole dataset: AVₖVₖᵀ; independence from the choice of basis

### P06L19 · Principal Component Analysis II
> **Syllabus:** PCA 3–4 · **Supplementary:** MML 4.2, 4.5, 10.2; LRU 11.1–11.3; A 2.4.3.1–2.4.3.2

1. **Variance** · PCA 3.1–3.2; MML 10.2
   - Mean, second moment, and variance in one dimension; centering
   - The centroid and directional variance Var_v[A] = ‖Av‖²/n
   - Total variance, its independence from the basis, and the Frobenius norm
2. **Eigenvectors and singular vectors** · PCA 3 (box); MML 4.2; LRU 11.1
   - Eigenvalues and eigenvectors
   - Singular values and singular vectors; their link to the eigenvectors of AᵀA
3. **The singular value decomposition** · PCA 3 (box); MML 4.5; LRU 11.3
   - A as a sum of rank-1 matrices σᵢuᵢvᵢᵀ
   - Reduced and full SVD: A = UΣVᵀ
4. **The direction of maximum variance** · PCA 4; LRU 11.1.3
   - The spectral norm and the first right singular vector
   - Computing it in practice: the power method
5. **Best-fit subspaces** · PCA 4.1; MML 10.3
   - The second and k-th best directions
   - Projected variance and the Pythagorean theorem
   - The best-fit k-dimensional subspace is spanned by v₁, …, vₖ

### P06L20 · Principal Component Analysis III
> **Syllabus:** PCA 5 · **Supplementary:** MML 10.4–10.6; LRU 11.3–11.4; A 2.4.3.4

1. **Principal components** · PCA 5; MML 10.4
   - The SVD as a sum of principal components
   - The rank-k approximation Aₖ and its properties (best rank-k approximation, maximum variance, minimum squared distances)
2. **Using PCA** · PCA 5
   - Visualization
   - Removing noise
   - Choosing the number of components: explained variance, drops in singular values
3. **Preprocessing** · PCA 5; MML 10.6
   - Centering the data
   - Normalizing the features, and why units matter
4. **Dimensionality reduction** · PCA 5.1; MML 10.5
   - New coordinates AVₖ in the basis v₁, …, vₖ
   - The curse of dimensionality
5. **PCA and k-means** · PCA 5.1; A 2.4.3.4
   - Running k-means on the projected data
   - Choosing the number of clusters relative to k

---

## Part 7: Graph Algorithms

### P07L21 · Queues, Stacks, Graphs, and Graph Representation
> **Syllabus:** Graphs 1–2; Notes 7.1.1–7.1.2 · **Supplementary:** R 7; CLRS 10.1, 22.1, Appendix B.4

1. **Queues and stacks** · Notes 7.1.1–7.1.2; CLRS 10.1
   - The queue ADT: first in, first out
   - The stack ADT: last in, first out
   - Array and linked-list implementations; O(1) operations
2. **Basic definitions** · Graphs 2
   - Nodes and edges, and their synonyms; directed and undirected graphs
   - Adjacent and incident; loops, multiple edges, simple graphs
   - Paths, simple paths, cycles; subgraphs
   - Degree, indegree, outdegree; triangles
3. **Connectivity and trees** · Graphs 2
   - Connected nodes, connected graphs, connected components
   - Forests and trees: any two of "n − 1 edges," "no cycles," "connected" imply the third
4. **Distances in graphs** · Graphs 2
   - Shortest paths and distance d(u, v)
   - Diameter, average diameter, effective diameter
5. **Graph representation** · R 7; CLRS 22.1
   - Adjacency lists and adjacency matrices
   - Space Θ(n + m) versus Θ(n²); the cost of common operations
   - Sparse and dense graphs; representations in Python

### P07L22 · Breadth-First Search, Depth-First Search, and Dijkstra's Algorithm
> **Syllabus:** R 8.1.2–8.4, 9.1–9.2; Graphs 3 · **Supplementary:** R 8.5–8.7; CLRS 22.2–22.5; DPV 3–4

1. **Generic graph search** · R 8.1.2–8.1.5
   - Linear-time "for-free" graph primitives: O(m + n)
   - The generic search algorithm, and its correctness
   - BFS and DFS as two ways of choosing the next vertex
2. **Breadth-first search and shortest paths** · R 8.2; CLRS 22.2
   - Exploring in layers with a queue
   - Pseudocode, an example, correctness, and running time
   - Shortest paths in unweighted graphs
3. **Connected components** · R 8.3
   - Computing all components in linear time
4. **Depth-first search** · R 8.4; CLRS 22.3
   - Exploring with a stack or recursion
   - Pseudocode, an example, correctness, and running time
5. **Applications of distances: centrality** · Graphs 3
   - Degree centrality
   - Closeness centrality, computed with BFS
   - Betweenness centrality, and Brandes' O(nm) algorithm
6. **The single-source shortest-path problem** · R 9.1–9.2; CLRS 24.3
   - Problem definition and assumptions (non-negative edge lengths)
   - Why breadth-first search isn't enough
   - Dijkstra's algorithm: pseudocode and an example
7. **Extensions (optional)** · R 8.5–8.7; CLRS 22.4–22.5
   - Topological sort of a directed acyclic graph
   - Strongly connected components
   - The structure of the Web graph

### P07L23 · Dijkstra's Algorithm and Minimum Spanning Trees
> **Syllabus:** R 9.3–9.4, 10.4 · **Supplementary:** R 10.5; R3 15; CLRS 23, 24.3; DPV 4.4–4.5, 5.1

1. **Correctness of Dijkstra's algorithm** · R 9.3
   - A bogus reduction: why negative edge lengths break it
   - The proof of correctness: why the greedy choice works
2. **Implementation and running time** · R 9.4
   - The straightforward O(mn) implementation
3. **Speeding up Dijkstra's algorithm with a heap** · R 10.4; P04L13
   - Why heaps, and the plan
   - Maintaining the invariant
   - Running time O((m + n) log n)
4. **Shortest paths with negative edge lengths** · DP notebook §9–10; CLRS 24.1, 25.2
   - Bellman–Ford and Floyd–Warshall, compared with Dijkstra
5. **Minimum spanning trees** · R3 15; CLRS 23.1; DPV 5.1
   - The problem
   - The cut property
6. **Prim's algorithm** · R3 15; CLRS 23.2
   - Growing a tree with a priority queue (a heap, as in Dijkstra)
7. **Kruskal's algorithm** · R3 15; CLRS 23.2
   - Adding edges in sorted order, with union-find
   - The link to single-link hierarchical clustering (P05L15)
   - The link to the TSP 2-approximation (P02L05)

### P07L24 · Graphs in Data Mining *(optional extension)*
> **Supplementary:** LRU 5, 10; A 18.4, 19

1. **Link analysis** · LRU 5.1–5.2; A 18.4.1
   - PageRank as a random walk on the Web graph
   - Computing PageRank by power iteration (compare with the power method in P06L19)
2. **Hubs and authorities** · LRU 5.5; A 18.4.2
   - The HITS algorithm
3. **Community detection** · LRU 10.2; A 19.3.2
   - Edge betweenness and the Girvan–Newman algorithm
4. **Spectral partitioning** · LRU 10.4; A 19.3.4
   - The Laplacian matrix and its eigenvectors (compare with PCA)
5. **Counting triangles** · LRU 10.7
   - Why triangles matter in social networks, and an efficient algorithm
