# Algorithmic Methods of Data Mining and Laboratory

## Index

---

## Part 1: Foundations

### P01L01 · Introduction to Data Science and Data Mining
1. **What data mining is**
   - Data science and data mining
   - Sources of large-scale data
2. **The data mining process**
   - Data collection
   - Data preprocessing: feature extraction, cleaning, integration, feature selection
   - Analytical processing
   - Example: product recommendations from Web logs
3. **The four building blocks**
   - The data matrix view; supervised versus unsupervised problems
   - Association pattern mining
   - Clustering
   - Outlier detection
   - Classification
4. **Complex data types and scalability**
   - How dependency-oriented data changes the problems
   - Large data and data streams
5. **Application scenarios**
   - Product placement, recommendations, medical diagnosis, Web log anomalies

### P01L02 · Types of Data
1. **Two families of data**
   - Nondependency-oriented and dependency-oriented data
   - Terminology for records and attributes
2. **Multidimensional data**
   - Quantitative attributes
   - Categorical and mixed attributes
   - Binary data
3. **Set and text data**
   - Set and transaction data
   - Text as strings and as vectors; the document-term matrix
   - Sparsity and bag of words
4. **Dependency-oriented data**
   - Implicit and explicit dependencies; contextual and behavioral attributes
   - Time series
   - Discrete sequences and strings
   - Spatial and spatiotemporal data; trajectories
   - Network and graph data
5. **Data types and similarity measures**

### P01L03 · Analysis of Algorithms
1. **Algorithms and correctness**
   - Problems, instances, algorithms, and pseudocode
   - MaxFind and loop invariants
2. **Counting steps**
   - The RAM model
   - Best, worst, and average case
3. **Asymptotic notation**
   - Big O, Big Ω, Big Θ: definitions and proofs
   - Practical rules and the growth hierarchy
4. **Optimality and prefix sums**
   - Upper bounds versus lower bounds
   - Closing the gap: PrefixSum and PrefixSumFast
5. **Recursion**
   - Recurrence relations: unrolling and induction
   - Factorial, Fibonacci, and binary search
6. **Tools for analyzing running time**
   - Summations, loop patterns, and common recurrences

### P01L04 · Computational Complexity
1. **Polynomial time**
   - Polynomial time as "efficient"
   - Input size in bits; pseudo-polynomial time
2. **The classes P and NP**
   - Decision problems
   - P, NP, and verification
   - P ⊆ NP and the P versus NP question
3. **Reductions**
   - Polynomial-time reductions
   - Examples: maximum and sorting; Hamiltonian cycle and TSP
4. **NP-completeness**
   - NP-complete problems and the Cook–Levin theorem
   - NP-hard problems
   - Worst-case hardness
5. **Common NP-complete problems**
   - TSP, Hamiltonian path, knapsack, set cover, maximum clique, subset sum

---

## Part 2: Distances and Dynamic Programming

### P02L05 · Approximation Algorithms and Heuristics
1. **Solving hard problems in practice**
   - Exact algorithms, approximation algorithms, heuristics
2. **Approximation algorithms**
   - The approximation ratio
   - Proving guarantees with a bound on the optimum
   - Practical limits
3. **Examples of approximation algorithms**
   - Metric TSP: the 2-approximation and Christofides' algorithm
   - Greedy set cover
   - Knapsack
4. **Heuristics**
   - Constructive heuristics
   - Local search; local and global optima
   - Metaheuristics: simulated annealing, tabu search, ant colony optimization
5. **Choosing an approach**

### P02L06 · Distance Measures
1. **The definition of a distance measure**
   - The four axioms
   - Euclidean and non-Euclidean spaces
2. **Euclidean distances**
   - The Lᵣ family: L₁, L₂, L∞
   - Functions that are not metrics
   - Scaling and the curse of dimensionality
3. **Jaccard distance**
   - Jaccard similarity and distance
   - The triangle inequality via minhashing
4. **Cosine and Hamming distance**
   - Cosine distance, and why it suits text
   - Hamming distance
5. **Choosing a distance measure**
   - Jaccard versus Hamming on sparse data
   - Matching measures to data types

### P02L07 · Edit Distance
1. **Strings and edit distance**
   - Why strings need their own distance
   - Edit distance with insertions and deletions; bounds
   - Edit distance as a metric
2. **The longest common subsequence**
   - Subsequences and substrings
   - The LCS as a similarity measure
3. **Computing edit distance**
   - The identity ED = |x| + |y| − 2·|LCS|
   - The LCS and edit-distance recurrences
4. **General edit distance**
   - Replacements and weighted costs
   - Symmetry and asymmetry
   - Relation to the insertion-and-deletion definition
5. **Comparing Hamming distance, edit distance, and LCS**

### P02L08 · Dynamic Programming
1. **Foundations of dynamic programming**
   - Optimal substructure and overlapping subproblems
   - Memoization and tabulation
   - Designing and proving a DP
   - The DAG view
2. **Problems on sequences**
   - Fibonacci and climbing stairs
   - Longest increasing subsequence
   - Longest common subsequence
   - Edit distance and the DP table
3. **Optimization problems**
   - Coin change
   - 0/1 knapsack
   - Matrix chain multiplication
4. **Problems on graphs**
   - Bellman–Ford
   - Floyd–Warshall
5. **1D k-means and recurring DP patterns**

---

## Part 3: Data Representation and Text Mining

### P03L09 · Data Representation and Text Preprocessing
1. **Representing information**
   - Binary and hexadecimal number systems
   - Bits, bytes, and words
   - Integers, floating-point numbers, and characters (ASCII, Unicode)
2. **Computer architecture**
   - CPU, registers, cores, and cache
   - Internal and external memory
   - Memory addresses and word alignment
3. **Python types and memory**
   - Objects and variables
   - Lists and the cost of list operations
   - Sets and dictionaries
4. **Documents and character sequences**
   - Obtaining the character sequence of a document
   - Choosing a document unit
5. **Determining the vocabulary**
   - Tokenization
   - Stop words
   - Normalization
   - Stemming and lemmatization

### P03L10 · Vector-Space Model and tf-idf
1. **Boolean retrieval**
   - An example information retrieval problem
   - Building an inverted index
   - Boolean versus ranked retrieval
2. **Term frequency and weighting**
   - Term frequency
   - Inverse document frequency
   - tf-idf weighting
3. **The vector-space model**
   - Documents as vectors
   - Dot products and cosine similarity
   - Queries as vectors
4. **Ranking documents**
   - Scoring documents against a query
   - Comparing Boolean and ranked results

### P03L11 · Inverted Indexes for Queries
1. **The inverted index**
   - Dictionary and postings lists
   - Index construction: sorting and grouping terms
2. **Conjunctive queries**
   - Intersecting postings lists
   - Running time of the intersection
   - Query optimization: processing terms in order of frequency
3. **Boolean queries**
   - AND, OR, and NOT
   - Processing general Boolean queries
4. **Computing vector scores**
   - Term-at-a-time scoring with accumulators
   - Normalizing by document length
   - Selecting the top K documents

---

## Part 4: Sorting, Data Structures, and Hashing

### P04L12 · Sorting
1. **Divide and conquer**
   - The divide-and-conquer approach
   - Recurrences for divide-and-conquer algorithms
2. **Mergesort**
   - The merge procedure
   - Correctness
   - Analysis: Θ(n log n)
3. **Quicksort**
   - Partitioning
   - Worst-case, best-case, and balanced partitions
4. **Randomized quicksort**
   - Random pivot selection
   - Expected running time
5. **Comparing sorting algorithms**
   - Running time and memory use
   - The lower bound for comparison sorting

### P04L13 · Data Structures, Priority Queues, and Heaps
1. **Data structures**
   - Abstract data types and concrete data structures
2. **Abstract data types**
   - Queue
   - Stack
   - Priority queue
3. **Binary heaps**
   - The heap property
   - Representing a heap as an array
4. **Heap operations**
   - Maintaining the heap property
   - Building a heap
   - Inserting, finding, and extracting the maximum
5. **Applications**
   - Heapsort
   - Implementing a priority queue with a heap

### P04L14 · The Map ADT and Hashing
1. **The map ADT**
   - Operations: set, get, exists, delete
   - Implementations: hash tables and balanced trees
2. **Hash tables**
   - Hash functions
   - Collisions and chaining
   - Load factor and expected running time
3. **Universal hashing**
   - Families of hash functions
   - A universal family for fixed-size keys
   - Expected cost of operations
4. **Hashing in practice**
   - Choosing the table size
   - Python dictionaries and sets

---

## Part 5: Clustering

### P05L15 · Introduction to Clustering and Hierarchical Clustering
1. **Introduction to clustering**
   - Points, spaces, and distances
   - Clustering strategies: hierarchical and point assignment
   - The curse of dimensionality
2. **Hierarchical clustering in Euclidean spaces**
   - Agglomerative clustering with centroids
   - Dendrograms
3. **Efficiency of hierarchical clustering**
   - The naive algorithm
   - Speeding up with priority queues
4. **Controlling hierarchical clustering**
   - Distances between clusters: minimum, average, radius, diameter
   - When to stop merging
5. **Clustering in non-Euclidean spaces**
   - Clustroids

### P05L16 · The k-means Optimization Problem
1. **The k-means problem**
   - Clustering as optimization
   - The k-means objective: within-cluster sum of squares
2. **Properties of the objective**
   - The mean as the optimal center
   - Assigning points to the nearest center
3. **The hardness of exact k-means**
   - NP-hardness in general
   - Why heuristics are needed
4. **Special cases**
   - One-dimensional data

### P05L17 · The k-means Algorithm and k-means++
1. **Lloyd's algorithm**
   - Assignment and update steps
   - Running time per iteration
2. **Convergence**
   - Why the objective never increases
   - Convergence to a local optimum
3. **Initialization**
   - The effect of the initial centers
   - k-means++
   - The k-means++ approximation guarantee
4. **Choosing k**
   - The elbow method
5. **Scaling k-means**
   - The BFR algorithm

---

## Part 6: Dimensionality Reduction

### P06L18 · 1D k-means with Dynamic Programming, and PCA I
1. **1D k-means**
   - Why optimal clusters are contiguous
   - Cluster costs in constant time with prefix sums
   - The DP recurrence and its running time
2. **Dimensionality reduction**
   - Why reduce dimensions
   - Projections onto lower-dimensional subspaces
3. **Principal component analysis**
   - The problem setting
   - The maximum-variance perspective
   - The first principal component
4. **The covariance matrix**
   - Centering the data
   - Covariance and its eigenvectors

### P06L19 · Principal Component Analysis II
1. **Eigenvectors and principal components**
   - The eigendecomposition of the covariance matrix
   - The principal components as eigenvectors
2. **The projection perspective**
   - Minimizing reconstruction error
   - Equivalence with maximizing variance
3. **Choosing the number of components**
   - Explained variance
4. **Computing PCA**
   - Eigenvector computation and the singular value decomposition
   - PCA in high dimensions
5. **PCA in practice**
   - Standardizing the data
   - Key steps of PCA
