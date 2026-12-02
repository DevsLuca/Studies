# P01L02 · Types of Data

**Part 1:** Foundations · **Lesson:** 02 of 23 · **Date:** September 28
**Readings:** Aggarwal, *Data Mining: The Textbook*, Section 1.3
**Previous:** P01L01, Introduction to data science and data mining · **Next:** P01L03, Analysis of algorithms

---

## Learning objectives

After this lesson you should be able to:

1. Distinguish **nondependency-oriented** from **dependency-oriented** data, and explain why the second is harder to mine.
2. Define multidimensional data formally, and classify attributes as quantitative, categorical, or binary.
3. Explain how **binary data** relates to both categorical and set (transaction) data.
4. Describe the two representations of text and explain **sparsity** and the **bag-of-words** representation.
5. Separate **contextual** from **behavioral** attributes, and use the distinction to define time series, discrete sequences, and spatial data.
6. Define network data and distinguish its main variants.
7. Explain why the data type determines which algorithms and similarity measures make sense.

---

## 1. Why data types matter

Data mining uses a wide variety of data types, and the type affects every stage of the work. At a high level, an algorithm designed for one type can often be adapted to another. In practice, though, the precise type changes how an algorithm behaves, sometimes dramatically. A method that works well on numeric tables can fail on text, because text is sparse, or on time series, because consecutive values aren't independent.

Aggarwal groups all data into two broad families:

| Family | Defining property | Examples |
|---|---|---|
| **Nondependency-oriented** | Records are independent of each other; no relationships are specified between records or between attributes | Customer demographics, product catalogs, transactions, text (as vectors) |
| **Dependency-oriented** | Implicit or explicit relationships exist between data items | Time series, discrete sequences, spatial data, networks |

Dependency-oriented data is harder to mine, because the existing relationships must be built into the analysis to get meaningful results. A temperature reading means something different depending on the readings just before it.

### Terminology

The same concepts go by many names, and Aggarwal (like this course) uses them interchangeably:

- A **record** is also called a data point, instance, example, transaction, entity, tuple, object, or feature vector.
- A **field** is also called an attribute, dimension, or feature.

---

## 2. Nondependency-oriented data

### 2.1 Multidimensional data

This is the simplest and most common form of data, and relational databases were designed for it from the start.

> **Definition (multidimensional data).** A multidimensional dataset $`\mathcal{D}`$ is a set of $`n`$ records $`\overline{X_1}, \dots, \overline{X_n}`$, where each record $`\overline{X_i}`$ contains $`d`$ features $`(x_i^1, \dots, x_i^d)`$.

So the dataset is an $`n \times d`$ table, the **data matrix** from P01L01: one row per record, one column per feature.

**Example.** A small customer dataset:

| Customer | Age | Annual spend (€) | Country | Loyalty member |
|---|---|---|---|---|
| C01 | 34 | 1,250 | Italy | Yes |
| C02 | 51 | 3,400 | Spain | No |
| C03 | 27 | 780 | Italy | Yes |
| C04 | 45 | 2,100 | France | No |

Here $`n = 4`$ and $`d = 4`$. The four columns are of three different kinds, explained next.

### 2.2 Quantitative data

Attributes such as **Age** and **Annual spend** are numeric and have a **natural ordering**. They are called **quantitative**, **numeric**, or **continuous** attributes. When every attribute is quantitative, the dataset is **quantitative multidimensional data**.

This is the most common subtype in the data mining literature, and the easiest to analyze. Statistical summaries are straightforward. For example, the **mean** of a set of records is just the attribute-by-attribute average, and that operation has no direct equivalent for most other types.

For this reason, many algorithms try to **convert other data types into numeric form** before processing, and most textbook algorithms, including k-means (P05L16–P05L17) and PCA (P06L18–P06L20), assume quantitative data.

### 2.3 Categorical and mixed-attribute data

Attributes such as **Country** take values from a **discrete, unordered** set. They are called **categorical** (or unordered discrete-valued) attributes. Gender, ethnicity, and ZIP code are other examples: a ZIP code looks numeric, but averaging two ZIP codes is meaningless.

A dataset combining categorical and numeric attributes is **mixed-attribute data**. The customer table above is mixed. Most real datasets are.

> **Complement: levels of measurement.** Aggarwal's two-way split (quantitative versus categorical) can be refined. Categorical attributes can be **nominal** (no order at all: country) or **ordinal** (ordered, but without meaningful differences: "low / medium / high"). Ordinal attributes are a gray zone, because you can rank them but not average them meaningfully. This distinction isn't in Aggarwal's Chapter 1, but it helps when choosing a distance measure.

### 2.4 Binary data

**Loyalty member** is categorical, but it has only **two values**. Such attributes are called **binary**, and they are a special case of *both* other kinds:

- **Categorical with at most two values**, and
- **Quantitative**, because the two values can be coded as 0 and 1 and given an artificial order.

This double nature makes binary data a **bridge** between types. Numeric and categorical attributes can both be converted into binary form, which lets a single algorithm process mixed data. (Aggarwal Chapter 2 explains this conversion: discretization turns numbers into categories, and binarization turns categories into 0/1 columns.)

### 2.5 Set data and transaction data

Binary data can also represent **sets**. Treat each column as an element of a universe, and each row as a set: a 1 means the element is in the set.

This is how **market basket** data works, which your professor's notes call **transaction data**. Each transaction is the set of items bought together.

**Two equivalent representations of the same three baskets:**

| As sets | | As a binary matrix | Bread | Milk | Eggs | Jam |
|---|---|---|---|---|---|---|
| T1 = {Bread, Milk} | | T1 | 1 | 1 | 0 | 0 |
| T2 = {Bread, Eggs, Jam} | | T2 | 1 | 0 | 1 | 1 |
| T3 = {Milk} | | T3 | 0 | 1 | 0 | 0 |

Two features set transaction data apart from a typical numeric table:

1. **Variable size.** A basket can hold 1 item or 40. There's no fixed number of "filled" attributes per record.
2. **Sparsity.** A store may sell 50,000 products, while a basket contains a handful. Almost every entry of the binary matrix is 0, so storing transactions as **lists of item IDs** is far more efficient than storing the matrix.

Comparing transactions means comparing **which items they share**, not measuring magnitudes. That's why sets get their own similarity measures, most importantly the **Jaccard similarity** (P02L06).

### 2.6 Text data

Text can be represented in two very different ways.

**1. As a string.** In raw form, a document is a sequence of characters or words. That makes it a **dependency-oriented** type (a discrete sequence, Section 3.3), since word order carries meaning.

**2. As a vector (vector-space representation).** In practice, text is rarely mined as raw strings: using word order efficiently at scale is hard, and it often adds little for mining tasks. Instead, each document is represented by the **frequencies of its words** (also called **terms**), and the word order is discarded.

- The frequencies are usually **normalized**, for example by document length or by how common each word is across the whole collection. This leads to **tf-idf** weighting (P03L10).
- A collection of $`n`$ documents over a vocabulary of $`d`$ terms becomes an $`n \times d`$ **document-term matrix**.

In vector form, text becomes **quantitative multidimensional data**, where attributes are words and values are frequencies. But it's a very special kind.

#### Sparsity

A document uses only a tiny fraction of a vocabulary that can exceed 100,000 words, so almost every entry of the document-term matrix is 0. This is called **data sparsity**, and it has two consequences.

**It changes the storage.** Storing every zero is wasteful, so each document is stored as a **bag of words**: only the words it contains, with their counts.

> **Worked example (complement).** One million documents over a 100,000-word vocabulary give a dense matrix of $`10^6 \times 10^5 = 10^{11}`$ entries. If an average document has about 200 distinct words, the bag-of-words representation stores about $`10^6 \times 200 = 2 \times 10^8`$ entries, about **500 times fewer**. This kind of reasoning about size is exactly what P01L03 (analysis of algorithms) formalizes.

**It changes the algorithms.** Quantitative algorithms used directly on sparse data often behave poorly. For example, two documents can look "similar" under Euclidean distance just because both are short (mostly zeros). Text therefore needs specialized methods, starting with **cosine similarity**, and text mining is usually treated as a separate subfield (P03L09–P03L11).

**A tiny document-term matrix** (raw counts):

| | data | mining | algorithm | cat |
|---|---|---|---|---|
| D1: "data mining data" | 2 | 1 | 0 | 0 |
| D2: "mining algorithm" | 0 | 1 | 1 | 0 |
| D3: "cat" | 0 | 0 | 0 | 1 |

Even here, half the entries are 0. With a real vocabulary, the fraction of zeros is well above 99%.

---

## 3. Dependency-oriented data

### 3.1 Implicit and explicit dependencies

In the types above, records can be treated **independently**. In many real datasets, values are related to each other in **time**, in **space**, or through **explicit links**. Since data mining is about finding relationships, existing dependencies change what we should expect, and therefore what counts as **interesting**.

| Kind | Meaning | Example |
|---|---|---|
| **Implicit** | Not stated in the data, but known to typically hold in the domain | Consecutive temperature readings from a sensor are usually very close. A sudden jump is therefore unusual and worth investigating. |
| **Explicit** | Stated directly, typically as edges | A social network lists who is friends with whom. |

Graphs, the main explicit-dependency type, are also a very general tool. They are often used as an **intermediate representation** to solve problems on other data types (Section 3.5).

### 3.2 Contextual and behavioral attributes

To handle implicit dependencies, Aggarwal splits attributes into two roles. **This distinction is the key to the whole section.**

- **Contextual attributes** define the **context** in which dependencies occur: *where* or *when* a value was measured. Examples are a time stamp, a position index, or spatial coordinates.
- **Behavioral attributes** are the **values measured** in that context: *what* was measured. Examples are temperature, pressure, or a symbol in a sequence.

Dependencies typically hold between behavioral values that are **close in context**: nearby times, nearby positions, nearby locations. The specific dependency-oriented types differ mainly in **what kind of context** they have and **what kind of values** they measure:

| Type | Contextual attribute(s) | Behavioral attribute(s) |
|---|---|---|
| Time series | Time (one attribute) | Numeric |
| Discrete sequence | Time or position (one attribute) | Categorical |
| Spatial | Location (usually two attributes) | Numeric or categorical |
| Spatiotemporal | Location and time, or time only | Numeric (or locations, for trajectories) |

### 3.3 Time-series data

Time series are produced by **continuous measurement over time**: an environmental sensor recording temperature, an ECG recording heart activity, a stock price.

> **Definition (multivariate time series).** A time series of length $`n`$ and dimensionality $`d`$ contains $`d`$ numeric features at each of $`n`$ time stamps $`t_1, \dots, t_n`$. The values at time $`t_i`$ form $`\overline{Y_i} = (y_i^1, \dots, y_i^d)`$, and $`y_i^j`$ is the value of the $`j`$-th series at time $`t_i`$.

**Example.** Two sensors record temperature and pressure every second for one minute. That's a series with $`d = 2`$ (two behavioral attributes) and $`n = 60`$ (sixty time stamps). When time stamps are equally spaced, they're often replaced by **indices** $`1, \dots, n`$.

**Key properties:**
- **Value continuity.** Adjacent values usually change smoothly, and mining methods must use this. A deviation is judged against the neighboring values, not against the whole dataset.
- **Varied temporal dependencies.** Some series show **periodic patterns**, such as daily temperature cycles. Extracting such dependencies is a central task in time-series mining.

Time series are common in sensor applications, forecasting, and financial analysis (Aggarwal Chapter 14).

### 3.4 Discrete sequences and strings

Discrete sequences are the **categorical counterpart** of time series. The context is again a time stamp or position, but the behavioral values are **categorical**.

> **Definition (multivariate discrete sequence).** A discrete sequence of length $`n`$ and dimensionality $`d`$ contains $`d`$ discrete (categorical) values at each of $`n`$ time stamps $`t_1, \dots, t_n`$. Each component $`\overline{Y_i} = (y_i^1, \dots, y_i^d)`$ holds the $`d`$ behavioral attributes collected at time $`t_i`$.

**Example.** A log records, for each of 100 Web requests, the page address and the requesting IP address. That's a sequence with $`n = 100`$ and $`d = 2`$.

The most common case is **univariate** ($`d = 1`$). Univariate sequences are called **strings**. Strings are the data type that **edit distance** (P02L07–P02L08) measures.

**Variations:**
- **Sequences of sets.** Each element can be a *set* of categorical values instead of a single value. For example, a customer's successive shopping baskets form a sequence of transactions. Such sequences are univariate, because each element is one set.
- **Position instead of time.** In **biological sequences** (DNA, amino acids), the context is the physical position in the molecule, indexed from 1 at the left.

**Typical sources:**
- **Event logs.** Systems and Web applications log user actions. A sequence such as "login, password, login, password, login, password…" can indicate an attempted break-in, which matters for anomaly detection.
- **Biological data.** The order of nucleotides or amino acids determines biological function, so patterns in the sequence reveal biological properties.

Discrete sequences are harder to mine than time series, because they lack **value continuity**. There's no notion of "close" between two categorical symbols the way 21.3°C is close to 21.4°C (Aggarwal Chapter 15).

### 3.5 Spatial data

In spatial data, **nonspatial attributes** are measured **at spatial locations**: sea-surface temperatures collected to forecast hurricanes, or pixel intensities in an image. The location is contextual, and the measurements are behavioral. Usually there are **two** spatial attributes (such as latitude and longitude), and there can be several behavioral ones (such as temperature and pressure).

> **Definition (spatial data).** A $`d`$-dimensional spatial record contains $`d`$ behavioral attributes and one or more contextual attributes giving its location. A $`d`$-dimensional spatial dataset is a set of $`n`$ such records $`\overline{X_1}, \dots, \overline{X_n}`$ together with locations $`L_1, \dots, L_n`$, where record $`\overline{X_i}`$ is associated with location $`L_i`$.

The definition is flexible:
- Behavioral attributes can be **numeric, categorical, or mixed**.
- Locations can be **exact coordinates** or **logical places**, such as a city or region.

Spatial data resembles time series: **values tend to be continuous across neighboring locations**, just as they are across neighboring time stamps.

#### Spatiotemporal data

Data with both spatial and temporal attributes comes in two main forms, depending on which attributes are contextual:

1. **Space and time are both contextual.** A behavioral value is tracked over both space and time, for example sea-surface temperature measured at many locations over many days. This generalizes both spatial data and time series.
2. **Time is contextual, and the spatial coordinates are behavioral.** The measured values *are* positions, recorded over time. This describes **moving objects**, and the data is called a **trajectory** (GPS tracks of vehicles, animal migrations). Strictly speaking it's a time series, but treating it spatially gives better interpretation.

A useful consequence: **any 2- or 3-dimensional time series can be mapped to a trajectory**. Plot one series against the other at each time stamp, and the resulting curve is a path. Aggarwal illustrates this with temperature and voltage sensors, whose joint readings trace a "temperature–voltage trajectory." Trajectory mining methods can then be applied to ordinary multivariate time series (Aggarwal Chapter 16).

### 3.6 Network and graph data

In network data, **data items are nodes**, and **relationships between them are edges**. Attributes can be attached to nodes and, less commonly, to edges.

> **Definition (network data).** A network $`G = (N, A)`$ consists of a set of nodes $`N`$ and a set of edges $`A`$, where edges represent relationships between nodes. Optionally, an attribute set $`\overline{X_i}`$ is associated with node $`i`$, and an attribute set $`\overline{Y_{ij}}`$ with edge $`(i, j)`$.

**Directed or undirected.** Edge $`(i, j)`$ can be **directed**, like a hyperlink from page $`i`$ to page $`j`$, or **undirected**, like a mutual friendship.

**Two classes of graph mining problems**, with very different challenges:
1. **One large network**, such as the Web graph or a social network.
2. **A database of many small graphs**, such as a collection of chemical compounds.

**Examples:**

| Network | Nodes | Edges | Attributes |
|---|---|---|---|
| Web graph | Web pages | Hyperlinks (directed) | Page text on nodes |
| Social network | People | Friendships (undirected) | Profile content on nodes; messages on edges in email or chat networks |
| Chemical compounds | Atoms (elements) | Chemical bonds | Element type; used to predict reactivity and pharmacological properties |

#### Graphs as a general-purpose representation

Network data is very general. Any multidimensional dataset can be converted into a graph: create **one node per record** and connect records by edges weighted by their **similarity**. Graph algorithms, such as community detection, can then find clusters, which are mapped back to the original records. **Spectral clustering** works this way.

The price of this generality is difficulty: mining algorithms for network data are usually harder to design (Aggarwal Chapters 17–19).

> **Course link.** Your DP notebook's Bellman–Ford and Floyd–Warshall sections compute shortest-path distances in graphs. Those are one way to define similarity between nodes in network data.

---

## 4. All data types at a glance

| Type | Family | Context | Values | Example | Typical similarity measure |
|---|---|---|---|---|---|
| Quantitative | Nondependency | — | Numeric | Customer age, income | Euclidean / $`L_p`$ distance (P02L06) |
| Categorical | Nondependency | — | Unordered discrete | Country, product category | Matching-based similarity |
| Mixed | Nondependency | — | Numeric and categorical | Most real tables | Combination of the above |
| Binary / set (transactions) | Nondependency | — | 0/1, or sets | Shopping baskets | **Jaccard** (P02L06), Hamming |
| Text (vector space) | Nondependency | — | Sparse term frequencies | Document-term matrix | **Cosine** (P02L06, 10) |
| Time series | Dependency (implicit) | Time | Numeric | Sensor readings, ECG | Euclidean on aligned series; dynamic time warping |
| Discrete sequence / string | Dependency (implicit) | Time or position | Categorical | Event logs, DNA, words | **Edit distance**, LCS (P02L07–P02L08) |
| Spatial / spatiotemporal | Dependency (implicit) | Location (and time) | Numeric or categorical | Sea temperatures, trajectories | Distances over locations or trajectories |
| Network / graph | Dependency (explicit) | Edges | Node and edge attributes | Web, social networks, molecules | Shortest-path or structural similarity |

The last column is the practical reason to know the data types well: **choosing a similarity measure starts with identifying the data type**. Most of P02L06–P03L11 build on this table.

---

## Glossary

| Term | Meaning |
|---|---|
| Nondependency-oriented data | Records are independent; no relationships specified between items or attributes |
| Dependency-oriented data | Implicit or explicit relationships exist between data items |
| Multidimensional data | $`n`$ records, each with $`d`$ features: an $`n \times d`$ data matrix |
| Quantitative (numeric, continuous) attribute | Numeric values with a natural ordering |
| Categorical attribute | Discrete values with no natural ordering |
| Mixed-attribute data | Data with both categorical and numeric attributes |
| Binary attribute | Two possible values; a special case of both categorical and quantitative |
| Set / transaction data | Each record is a set of items; representable as a sparse binary matrix |
| Vector-space representation | Text represented by (normalized) term frequencies, ignoring word order |
| Document-term matrix | The $`n \times d`$ matrix of $`n`$ documents over $`d`$ terms |
| Sparsity | Most entries of the data matrix are 0 |
| Bag of words | Storing each document as only the words it contains, with counts |
| Implicit / explicit dependency | Relationship known from the domain / stated directly (e.g., as edges) |
| Contextual attribute | Defines where or when a value was measured (time, position, location) |
| Behavioral attribute | The value measured in that context |
| Time series | Numeric behavioral values over time |
| Discrete sequence | Categorical behavioral values over time or position |
| String | A univariate discrete sequence |
| Spatial data | Behavioral values measured at locations |
| Trajectory | Positions of a moving object over time |
| Network $`G = (N, A)`$ | Nodes and the edges connecting them, possibly with attributes |

---

## Key takeaways

1. **Two families:** nondependency-oriented data treats records independently; dependency-oriented data has relationships that the analysis must respect.
2. **Quantitative data is the easiest to analyze**, so many methods convert other types into numeric form first.
3. **Binary data is a bridge:** it's both categorical and numeric, and it can represent **sets**, the structure of transaction data.
4. **Text is usually mined as sparse vectors**, not strings. Sparsity changes both storage (bag of words) and algorithms (cosine similarity instead of Euclidean distance).
5. **Contextual versus behavioral attributes** organize all implicit-dependency types: time series, sequences, and spatial data differ in their context and in their values.
6. **Graphs are the most general type**, able to represent the others through similarity graphs, but they're the hardest to mine.
7. **The data type determines the similarity measure**, and through it, most of the algorithms in the rest of the course.

---

## Self-check questions

1. What separates nondependency-oriented from dependency-oriented data, and why is the second harder to mine?
2. ZIP codes are written as numbers. Are they quantitative or categorical? Why?
3. Explain why binary data is a special case of both categorical and quantitative data.
4. Give two ways your professor's "transaction data" differs from a typical customer table.
5. Why is text usually represented as vectors instead of strings? What is lost?
6. A document-term matrix has 50,000 documents and a 200,000-word vocabulary, and documents average 300 distinct words. Roughly what fraction of entries are nonzero?
7. In a dataset of hourly air-quality readings from 20 city locations, what are the contextual and behavioral attributes? What data type is it?
8. What's the difference between the two kinds of spatiotemporal data? Which one describes GPS tracks of taxis?
9. How can a multidimensional dataset be converted into network data, and why would you do it?
10. For each data type, name the similarity measure you'd reach for first: customer ages and incomes; shopping baskets; news articles; DNA strings.

---

## Answers

1. In nondependency-oriented data, records are independent of each other. In dependency-oriented data, items are related, implicitly (in time or space) or explicitly (through edges). It's harder because those relationships must be built into the analysis: whether a value is unusual depends on its context.
2. **Categorical.** ZIP codes have no meaningful numeric order or arithmetic: averaging or subtracting them makes no sense. Writing a category with digits doesn't make it quantitative.
3. **Categorical:** it's a discrete attribute with at most two values. **Quantitative:** the two values can be coded as 0 and 1 with an (artificial) order, so numeric methods apply.
4. Transactions have **variable size** (baskets contain different numbers of items), and they're **sparse** (each basket contains a tiny fraction of all products). Comparing them means comparing shared items rather than magnitudes.
5. Using word order efficiently at large scale is hard, and for most mining tasks it adds little. Representing documents by term frequencies makes them quantitative vectors that standard methods can handle. What's lost is **word order**, so "dog bites man" and "man bites dog" get the same vector.
6. Each row has about 300 nonzeros out of 200,000 entries, so about $`300 / 200{,}000 = 0.15\%`$ of entries are nonzero, and over 99.8% are zeros.
7. **Contextual:** time (the hour) and location (the 20 sites). **Behavioral:** the air-quality measurements. It's **spatiotemporal data** of the first kind, where space and time are both contextual.
8. In the first kind, space and time are both **contextual**, and a separate value is measured at each place and time. In the second kind, time is contextual and the **positions themselves are behavioral**. Taxi GPS tracks are the second kind: **trajectories**.
9. Create one node per record and connect pairs of records with edges weighted by their similarity. Graph algorithms, such as community detection or spectral clustering, can then find structure, like clusters, that is mapped back to the original records.
10. Ages and incomes: **Euclidean distance** (after scaling). Shopping baskets: **Jaccard similarity**. News articles: **cosine similarity** on tf-idf vectors. DNA strings: **edit distance**.

---

## Connections to later lessons

| Topic in this lesson | Developed in |
|---|---|
| Sizes of representations (dense versus sparse) | P01L03 (analysis of algorithms) |
| Euclidean, Jaccard, Hamming, cosine distances | P02L06 (distance measures) |
| Strings and edit distance | P02L07–P02L08 (edit distance, dynamic programming) |
| How data is stored in memory | P03L09a (data representation) |
| Text as sparse vectors, tf-idf, cosine | P03L10–P03L11 (text mining) |
| Clustering quantitative data | P05L15–P05L17 (clustering, k-means) |
| Quantitative data and high dimensionality | P06L18–P06L20 (PCA) |
| Network and graph data | P07L21–P07L24 (graph algorithms, graphs in data mining) |
