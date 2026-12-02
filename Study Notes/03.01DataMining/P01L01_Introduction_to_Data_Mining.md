# P01L01 · Introduction to Data Science and Data Mining

**Part 1:** Foundations · **Lesson:** 01 of 23 · **Date:** September 24
**Readings:** Slides (Introduction to Sapienza's Data Science; Introduction to data mining) · Aggarwal, *Data Mining: The Textbook*, Ch. 1 (Sections 1.1, 1.2, 1.4–1.7)
**Sections:** 1. What data mining is · 2. The data mining process · 3. The four building blocks · 4. Scalability and data streams · 5. Application scenarios
**Next:** P01L02, Types of data (Aggarwal 1.3)

---

## Learning objectives

After this lesson you should be able to:

1. Define data mining and place it within data science.
2. Describe the stages of the data mining pipeline and explain why preprocessing dominates real projects.
3. Name the four fundamental data mining problems and explain them in terms of the data matrix.
4. Distinguish supervised from unsupervised problems.
5. Explain why scalability, and in particular data streams, makes algorithm design central to data mining.
6. Map a real application onto one or more of the four building blocks.

---

## 1. What data mining is

**Data science** is the broad field concerned with extracting knowledge from data. It covers collecting and storing data, cleaning it, analyzing it, and communicating the results.

**Data mining**, in Aggarwal's broad definition, is the study of collecting, cleaning, processing, analyzing, and gaining useful insights from data. Because problems, applications, and data formats vary so widely, the term works as an umbrella for many kinds of data processing.

This course studies the **algorithmic** side of data mining. Two questions run through it:

- **Correctness:** does the method find what we're looking for?
- **Efficiency:** can it run on data of realistic size?

### Why data mining matters now

Nearly every automated system now produces data, often at the scale of petabytes. Aggarwal's main sources are:

| Source | Examples of data | Example of what can be mined |
|---|---|---|
| The Web | Documents, hyperlink structure (the Web graph), server access logs | Associations between topics; unusual access patterns |
| Financial transactions | Card and ATM usage | Fraud |
| User interactions | Phone call records | Capacity planning, pricing, customer targeting |
| Sensors and the Internet of Things | Readings from wearables, smartphones, smart devices | Event detection, monitoring |

### Where the name comes from

Raw data is messy, comes from many sources, and is rarely ready for a program to use. Analysts therefore build a pipeline that collects the data, cleans it, converts it into a standard format, and finally analyzes it. The process resembles refining a raw ore into a finished product, which is where the word "mining" comes from.

---

## 2. The data mining process

A typical project moves through three phases. The process can also include a **feedback loop**, where analysis results send the analyst back to earlier steps.

### Phase 1: Data collection

Data is gathered with specialized hardware (such as sensor networks), manual work (such as surveys), or software (such as Web crawlers). This phase depends heavily on the application and is often outside the analyst's control, but choices made here affect everything that follows. The collected data is typically stored in a database or a **data warehouse**.

### Phase 2: Data preprocessing

This is the phase Aggarwal calls the most crucial and the most underappreciated. It has three steps:

1. **Feature extraction.** Turning raw documents, logs, or transactions into meaningful **features** (also called attributes or dimensions). Choosing the right features requires understanding the application domain. In credit card fraud detection, for instance, the charge amount, how often charges repeat, and the location are strong indicators, while many other properties carry little signal.
2. **Data cleaning.** Handling erroneous or missing entries: dropping records, estimating missing values, and removing inconsistencies. This often relies on statistical methods. When data comes from several sources, it must also be **integrated** into one unified format.
3. **Feature selection and transformation.** Many algorithms perform poorly on high-dimensional data, and many features are noise. The analyst either removes irrelevant features or transforms the data into a better representation. Transformations can also change attribute types, for example turning age into age ranges.

> **Subtle point.** Strictly speaking, feature selection depends on the specific analysis and can even be built into the algorithm itself (wrapper or embedded models), so it is not purely preprocessing. In practice, though, it is usually done before the main algorithm runs.

The result of this phase is a well-structured dataset, most often in **multidimensional format**: one row per object, one column per feature.

### Phase 3: Analytical processing

Analytical methods are designed and applied to the prepared data. A standard problem rarely solves a real application directly, but most applications can be **broken into parts** that each use one of the four building blocks (Section 3). Designing this decomposition depends on the analyst's skill and experience.

### Worked example: product recommendations from Web logs

A retailer has **Web server logs** (which product pages each customer visited) and a separate **database of customer demographics**. It wants to recommend products to each customer.

| Stage | What happens |
|---|---|
| Collection | Two sources in very different formats: raw log lines and database records. |
| Cleaning | Log lines contain IP addresses, timestamps, and browser strings. Linking them to customers (via logins, cookies, or IPs) is noisy, so unreliable entries are filtered out. |
| Feature extraction | One record per customer, with one feature per product counting how many times the customer viewed it. The raw log entries are aggregated into these counts. |
| Integration | The demographic attributes are joined onto each customer's record, and missing demographic values are estimated. |
| Analysis | **Clustering** groups similar customers. Each customer is then recommended the items most viewed within their group. |

The lesson: the whole pipeline, not just the final algorithm, determines the quality of the result. Designing it is a skill learned through practice across many applications.

---

## 3. The four building blocks

Despite their variety, most data mining applications rely on four fundamental "superproblems":

1. **Association pattern mining**
2. **Clustering**
3. **Outlier detection**
4. **Classification**

### Why these four? The data matrix view

Represent a multidimensional dataset as an **n × d data matrix D**, with one row per record and one column per attribute. Data mining looks for relationships in this matrix that are **unusually frequent or unusually rare**. Those relationships come in two kinds:

| | Unusually frequent | Unusually rare | With a target column |
|---|---|---|---|
| **Between columns** | Association pattern mining | Negative association mining | **Classification**: predict a special column from the others |
| **Between rows** | **Clustering**: groups of similar rows | **Outlier detection**: rows unlike all others | — |

Together, these four problems cover the main kinds of positive, negative, supervised, and unsupervised relationships in the matrix. They are also related to each other. For example, an association pattern implicitly defines an (overlapping) cluster of the records that contain it, and outliers are the points that don't belong to any cluster.

### Supervised versus unsupervised

- A problem is **supervised** when one attribute is treated as special, a **class label**, and the goal is to predict it. The labeled data "teaches" the model, the way a teacher supervises a student. Classification is supervised.
- A problem is **unsupervised** when no such label exists and the structure must be discovered from the data alone. Clustering, association mining, and (by default) outlier detection are unsupervised.

### 3.1 Association pattern mining

**Setting.** A **sparse binary matrix**: rows are transactions, columns are items, and entry (i, j) = 1 if transaction i contains item j. Most customer transaction databases look like this.

**Frequent pattern mining.** Find all sets of columns (itemsets) that are all 1 together in at least a fraction **s** of the rows.

- The fraction of rows containing an itemset is its **support**.
- The threshold **s** is the **minimum support**.
- Itemsets meeting it are **frequent itemsets**.

**Association rules.** For itemsets A and B, the rule A ⇒ B has a **confidence**: the fraction of transactions containing A that also contain B, which equals support(A ∪ B) / support(A). A rule is valid if it meets both a minimum support and a minimum confidence.

**Example.** If Bread, Butter, and Milk often appear together in baskets, that informs shelf placement and promotions.

Support-based patterns are the most widely used definition because efficient algorithms for them are easier to design, though other statistical measures (such as χ²) exist. Association mining also serves as a subroutine for classification, clustering, and outlier analysis.

> **Course note:** association pattern mining is not part of our syllabus. Know what it is and how it relates to the other three problems.

### 3.2 Clustering

**Informal definition.** Partition the rows of the data matrix into groups C₁, …, Cₖ so that the rows within each group are **similar** to one another.

The definition is deliberately informal, because "similar" can be defined in many ways. Clustering is often posed as an **optimization problem**: the variables are the cluster memberships, and the objective measures within-group similarity. This is exactly how k-means is defined (P05L16–P05L17).

The central design choice is the **similarity (or distance) function**, which depends strongly on the data type (P02L06).

**Applications:**
- **Customer segmentation**, for targeted promotions.
- **Data summarization**, since each cluster can be represented by a summary of its members.
- **A building block** for other problems: clustering is the unsupervised counterpart of classification, and it is a common first step in outlier detection.

### 3.3 Outlier detection

**Definition (following Hawkins).** An outlier is an observation that differs so much from the others that it was likely produced by a **different mechanism**. Outliers are also called anomalies, abnormalities, discordants, or deviants.

**In terms of the data matrix:** find the rows that are very different from the remaining rows.

**Relation to clustering.** The two problems are **complementary**: clusters are the main groups in the data, and outliers are the points that don't fit any of them. A simple outlier detection method is to cluster first and flag the points far from every cluster.

**Why outliers matter.** When the process generating the data behaves unusually, it produces outliers, so outliers often reveal something important about the underlying system.

**Applications:**
- Intrusion detection in computer systems and networks
- Credit card fraud, such as a buying spree in unusual locations
- Interesting events in sensor data
- Medical diagnosis from MRI, PET, or ECG data
- Law enforcement, such as fraud in trading or insurance claims
- Earth science, such as anomalies in weather or land-cover data

### 3.4 Classification

**Setting.** One feature is the **class label**. The labeled examples used to learn the relationship between the other features and the label form the **training data**. The learned **model** then predicts labels for new records, called **test records**.

**Formal definition.** Given an n × d training data matrix where each row has a class label in {1, …, k}, build a model that predicts the label of a new d-dimensional record not in the training data.

**Example: target marketing.** Each customer record has demographic features and a label indicating past interest in a product. The model learns to predict whether a new customer, with unknown buying behavior, will be interested.

**Relations to the other problems:**
- **Clustering versus classification.** Both assign records to one of k groups. Clustering does it by similarity; classification learns the grouping from labeled examples. That's why clustering is called **unsupervised learning** and classification **supervised learning**.
- **Association mining.** Treat the label as an extra column. Frequent patterns that include the label reveal how other features correlate with it. Rule-based classifiers work this way.
- **Outlier detection.** If examples of outliers are available, outlier detection becomes binary classification between a rare class and a normal class, with heavily **imbalanced** labels.

Classification is the most **self-contained** of the four problems. It is often used directly as a standalone tool, while the other three usually serve as intermediate steps in larger applications.

### 3.5 Complex data types change the problems

With **dependency-oriented data** (time series, sequences, spatial data, graphs; see P01L02), the dependencies affect both how problems are defined and how they are solved, and they make new kinds of problems possible:

| Problem | Time series | Spatial | Sequences | Networks |
|---|---|---|---|---|
| Patterns | Motifs, periodic patterns | Colocation patterns | Sequential patterns | Frequent subgraphs |
| Clustering | Shape clusters | Spatial and trajectory clusters | Sequence clusters | Community detection |
| Outliers | Position and shape outliers | Position, shape, trajectory outliers | Position and combination outliers | Node, linkage, community outliers |
| Classification | Position and shape classification | Position, shape, trajectory classification | Position and sequence classification | Collective and graph classification |

Two consequences matter for this course:
- **The similarity function changes.** Euclidean distance doesn't work well for time series, sequences, or graphs, so other measures are needed, such as **edit distance** (P02L07–P02L08).
- **Outliers can be defined by prediction.** Dependencies let us predict what a value *should* be, and large deviations from the prediction are outliers. A sudden jump in a time series is a **position outlier**.

---

## 4. Scalability and data streams

Data sizes create two kinds of scalability challenges:

1. **The data is stored but too large to process efficiently.** Algorithms are easiest to design when all the data fits in main memory. When it lives on disk, algorithms should minimize random disk access. For very large data, distributed frameworks such as **MapReduce** are needed.
2. **The data arrives continuously and can't be stored.** This is the **data stream** setting, where data must be processed online, as it arrives.

Streams bring two specific challenges:

- **One-pass constraint.** Each item is processed once, summarized, and discarded. Available memory limits how much can be kept.
- **Concept drift.** The data distribution changes over time (sales patterns differ by hour of the day, for example), so the mining results must adapt.

**Why this matters for the course:** whether an algorithm runs in linear, quadratic, or exponential time decides whether it can be used at all on data of this size. That's why Part 1 continues with the analysis of algorithms (P01L03–P01L04).

---

## 5. Application scenarios

Aggarwal's four case studies show how real problems map onto the building blocks, and they make three general points.

| Application | Building block(s) | Lesson |
|---|---|---|
| **Store product placement:** place items often bought together on adjacent shelves | Frequent pattern mining, as a subroutine inside a placement heuristic | Building blocks rarely solve the whole problem; they are subroutines in an application-specific design |
| **Product recommendations:** recommend items from a sparse customer × item matrix (collaborative filtering) | Three alternatives: association rules; finding the most similar customers; clustering customers, then mining associations within each cluster | One problem can be solved along several analytical paths |
| **Medical ECG diagnosis:** find abnormal ECG series | Outlier detection if no labeled examples exist; classification (with imbalanced classes) if they do | The availability of labels decides which building block applies |
| **Web log anomalies:** find suspicious sequences in server logs | Heavy cleaning into symbol sequences, then sequence clustering or Markov models; rare-class detection if labeled anomalies exist | Again, labels decide between unsupervised and supervised formulations |

---

## Glossary

| Term | Meaning |
|---|---|
| Data mining | Collecting, cleaning, processing, and analyzing data to gain useful insights |
| Data warehouse | Storage system for collected data prepared for analysis |
| Feature (attribute, dimension) | A measured property of each record; a column of the data matrix |
| Record (data point, instance, object) | One object in the dataset; a row of the data matrix |
| Data matrix | The n × d table of n records and d features |
| Feature extraction | Deriving meaningful features from raw data |
| Data cleaning | Fixing or removing erroneous, missing, or inconsistent entries |
| Data integration | Combining data from several sources into one format |
| Support | Fraction of transactions containing an itemset |
| Confidence | For A ⇒ B: support(A ∪ B) / support(A) |
| Class label | The special attribute predicted in classification |
| Training data / test record | Labeled data used to learn a model / a new record whose label is predicted |
| Supervised / unsupervised | With / without a class label guiding the analysis |
| Outlier | A point so different from the rest that it likely came from a different mechanism |
| Data stream | Data arriving continuously, processed in one pass |
| Concept drift | Change in the data distribution over time |

---

## Key takeaways

1. **Data mining is a pipeline**: collection → preprocessing → analysis. Preprocessing takes most of the effort in real projects.
2. **Four building blocks** (association mining, clustering, outlier detection, classification) underlie most applications.
3. **The data matrix view organizes the field**: column relationships give association mining and classification; row relationships give clustering and outlier detection.
4. **Supervised versus unsupervised** depends on whether a class label is available. Clustering, our main mining topic, is unsupervised.
5. **The data type shapes the problem**, especially the choice of similarity function.
6. **Scale makes efficiency essential**, which is why the course spends Part 1 on algorithm analysis.
7. **Real applications combine building blocks**, and the same problem can often be solved in several ways.

---

## Self-check questions

1. List the three phases of the data mining process and the three steps of preprocessing.
2. Why does Aggarwal say feature selection isn't strictly part of preprocessing?
3. Using the data matrix view, explain which two problems study relationships between rows, and how they differ.
4. A bank has years of card transactions, some labeled as confirmed fraud. Which building block applies, and what is special about its labels?
5. The same bank has no fraud labels at all. Which building block applies now?
6. How are clustering and classification similar, and what is the essential difference?
7. Give the two main challenges of data streams.
8. In the store product placement example, why isn't frequent pattern mining enough on its own?

---

## Answers

1. **Phases:** data collection, data preprocessing, analytical processing. **Preprocessing steps:** feature extraction, data cleaning (including integration), feature selection and transformation.
2. Feature selection often depends on the specific analytical problem and can be built into the algorithm (wrapper or embedded models). It is usually performed before the algorithm runs, but it is tied to the analysis.
3. **Clustering** finds groups of similar rows; **outlier detection** finds rows unlike the others. They are complementary: outliers are the points that don't fit any cluster.
4. **Classification** (supervised outlier detection). The labels are heavily **imbalanced**: fraud is a rare class compared with normal transactions.
5. **Outlier detection** (unsupervised).
6. Both assign records to one of k groups. Clustering groups records by similarity with no labels (unsupervised); classification learns the grouping from labeled training data and predicts labels for new records (supervised).
7. The **one-pass constraint** (each item is seen once and discarded) and **concept drift** (the data distribution changes over time).
8. Frequent patterns reveal which items are bought together, but they don't specify a shelf arrangement. They have to be used inside a placement procedure, for example to score and incrementally improve a layout. Building blocks are usually subroutines, not complete solutions.

---

## Connections to later lessons

| Topic in this lesson | Developed in |
|---|---|
| Data types and sparsity | P01L02 |
| Data too large for memory; the cost of disk access | P03L09a, Section 2 (memory hierarchy) |
| Why efficiency matters | P01L03–P01L04 (analysis of algorithms, complexity) |
| Similarity functions | P02L06 (distance measures), P02L07–P02L08 (edit distance, DP) |
| Text as vectors | P03L09b–P03L11 (text mining) |
| Clustering as optimization | P05L15–P05L17 (hierarchical clustering, k-means, k-means++) |
| Feature transformation, high dimensionality | P06L18–P06L20 (PCA) |
| The Web graph and network data | P07L21–P07L24 (graph algorithms, graphs in data mining) |

