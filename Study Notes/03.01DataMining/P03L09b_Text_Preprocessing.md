# P03L09b · Text Preprocessing

**Part 3:** Data representation and text mining · **Lesson:** 09b of 23
**Readings:** Manning, Raghavan, Schütze, *Introduction to Information Retrieval* (MRS), Sections 2.0–2.2 · Bridge to P03L10: MRS 1.1–1.2 · Supplementary: Aggarwal 13.2
**Sections:** 1. Documents and character sequences · 2. Determining the vocabulary · Bridge: from terms to an inverted index
**Previous:** P03L09a, Data representation · **Next:** P03L10, Vector-space model and tf-idf

---

## Learning objectives

After this lesson you should be able to:

1. Describe the full path from **bytes** in a file to the **terms** of an index, and explain why errors in early steps propagate.
2. Explain how a document's **encoding**, **format**, and **language** are determined, and why the encoding should be saved.
3. Choose a **document unit**, and explain the trade-off of **indexing granularity** in terms of **precision** and **recall**.
4. Distinguish **tokens**, **types**, and **terms**, and count them in a text.
5. Explain the hard cases of **tokenization** (apostrophes, hyphens, whitespace, special tokens, other languages), and why documents and queries must be tokenized the same way.
6. Explain how **stop lists** are built, what they gain and cost, and why modern search engines avoid them.
7. Explain **token normalization** with **equivalence classes** and **expansion lists**, and the trade-offs of removing **diacritics** and **case folding**.
8. Distinguish **inflection** from **derivation**, and **stemming** from **lemmatization**; explain how the **Porter stemmer** works and what **overstemming** and **understemming** are.
9. Explain why stemming **increases recall but harms precision**, why it helps little for English but a lot for languages like Finnish and German.
10. Run a document and a query through the **whole pipeline**, choose a sensible **order of steps**, and explain the recall–precision trade-off of each step.
11. Use the vocabulary of indexing precisely: **docID, dictionary, posting, postings list, inverted index, tf, df, cf**, and build a small inverted index by hand.

---

## The big picture: from a file to terms

Retrieval and text mining work with **terms**, the units an index stores and tf-idf counts. Documents arrive as **bytes**. MRS Chapter 2 describes the path between the two as a sequence of steps, each involving decisions that affect what a search can find:

| Step | Input | Output | Section |
|---|---|---|---|
| 1. Decode | Bytes in a file or from a Web server | A linear sequence of characters | 1.1 |
| 2. Choose document units | Characters | Documents, each with a docID | 1.2 |
| 3. Tokenize | A document's characters | Tokens | 2.1 |
| 4. Remove stop words | Tokens | Fewer tokens | 2.2 |
| 5. Normalize | Tokens | Normalized tokens | 2.3 |
| 6. Stem or lemmatize | Normalized tokens | **Terms** | 2.4 |
| 7. Index | Terms with their docIDs | **Inverted index** | Bridge (P03L10) |

**An error in an early step carries through to every later one.**

---

# Section 1: Documents and character sequences (MRS 2.1)

## 1.1 From bytes to characters

Digital documents are typically **bytes** in a file or on a Web server. The first step is to convert them into a **linear sequence of characters**. For plain English text in ASCII this is trivial (one byte = one character, P03L09a 1.5). In general, three questions must be answered first.

### Question 1: Which encoding?

The same bytes mean different characters in different encodings: one-byte encodings, multibyte schemes such as UTF-8, and vendor-specific standards. Decoding with the wrong one produces garbage (**mojibake**, e.g., "cafÃ©").

**How the encoding is determined:**

| Method | Example |
|---|---|
| **Metadata** provided with the document | HTTP header `Content-Type: text/html; charset=utf-8`; an encoding declared at the top of an HTML or XML file |
| **Heuristic methods** | Guessing from the bytes, e.g., if all bytes above 127 form valid UTF-8 patterns, the file is probably UTF-8 |
| **User selection** | Asking a person |

Determining the encoding can also be viewed as a **machine-learning classification problem** (MRS Chapter 13), but in practice it's often handled with the methods above. (In Python, libraries such as `charset-normalizer` guess encodings.)

**Save the encoding once it's determined: it is evidence about the document's language.** Many encodings were designed for particular languages (e.g., for Japanese or Cyrillic text), and the language determines almost every later step: tokenization rules, the stop list, the stemmer.

### Question 2: Which format?

Characters may be stored inside a **binary format** (Microsoft Word, PDF) and/or a **compressed** file (zip). The **document format** must be determined and an appropriate **decoder** used to extract the text.

Even plain-text formats can need extra decoding. XML and HTML use **character entities**:

| In the file | Means |
|---|---|
| `&amp;` | & |
| `&lt;`, `&gt;` | <, > |
| `&eacute;`, `&#233;` | é |
| `&mdash;` | — |

Undecoded, entities would add fake terms like "amp" or "eacute" to the vocabulary.

```python
import html
html.unescape("Fish &amp; chips &mdash; caf&eacute;")   # 'Fish & chips — café'
```

Note that `&eacute;` decodes to the **single character é** (U+00E9). Whether "café" later becomes "cafe" is a separate decision, made in normalization (2.3). Decoding only recovers the characters the document actually contains.

### Question 3: Which parts are text?

The textual part must be separated from material that **won't be processed as text**:
- **markup** (HTML and XML tags such as `<p>`, `<b>`), which describes structure, not content (MRS Chapter 10 covers XML retrieval);
- **formatting** and other machine-specific information;
- parts deliberately ignored, such as scripts, style sheets, and navigation menus on Web pages.

Some parts aren't discarded but handled separately, such as the title, author, or date, which can be indexed as separate fields (**zones**, MRS 6.1).

**Example:** `<p>Fish &amp; chips &mdash; caf&eacute;</p>` → **Fish & chips — café** (markup removed, entities decoded).

### Writing systems that aren't simply linear

The pipeline assumes text is a **linear sequence of characters**. Some writing systems challenge this. In **Arabic**:
- words are written **right to left**, but certain items, such as numbers, **left to right**;
- letters **change shape** depending on their position in a word;
- vowels are often written as **diacritics** above or below letters, or omitted.

MRS's example is a sentence meaning "Algeria achieved its independence in 1962 after 132 years of French occupation": the words read right to left, the numbers left to right.

Despite this, in a file using **modern Unicode**, characters are stored in **conceptual (reading) order**, and the **display software** handles directions and letter shapes. So the stored sequence can still be processed in order. This may **not** hold for documents in older encodings, which sometimes stored characters in visual (display) order.

### Why this step matters

| Error | Consequence |
|---|---|
| Wrong encoding | Words become garbage strings ("cafÃ©"); queries don't match them |
| Undecoded entities | Fake terms ("amp", "eacute") in the vocabulary |
| Unremoved markup or scripts | Irrelevant terms ("div", "function") |
| Wrong language | Wrong tokenizer, stop list, and stemmer in later steps |

---

## 1.2 Choosing a document unit

The index records which documents contain which terms, and a search returns documents, so **the choice of unit decides what a search result is**. Treating each file as one document is often wrong.

### One file, several documents

- **Email folders**: the Unix *mbox* format stores a whole folder of emails in **one file**; each **email** should be a separate document.
- **Attachments**: the message and **each attachment** can be separate documents.
- **Archives**: a zip attachment can be decompressed, with **each file inside** a separate document.

### Several files, one document

Some Web publishing software splits one document into many files. MRS's example: *latex2html* can produce a separate HTML page for each slide or subsection. These may need to be **combined** into one document.

### Indexing granularity

For very long documents, the question is **how large each unit should be**.

**MRS's "Chinese toys" example.** Indexing whole **books** is usually a bad idea: a search for *Chinese toys* would match a book that mentions *China* in chapter 1 and *toys* in its last chapter, though it isn't about Chinese toys. Indexing each **chapter** or **paragraph** as a mini-document makes matches more likely to be relevant, and points the user to the right part.

But **sentences** are too small: the key terms of a relevant passage may be **spread over several** sentences, so no single unit contains them all. Example: "We stayed in Rome. The hotel was cheap." — a search for *cheap hotel Rome* misses it, since no single sentence contains all three terms.

### Precision and recall (MRS 1.1)

```math
\text{precision} = \frac{\text{relevant documents returned}}{\text{documents returned}}, \qquad \text{recall} = \frac{\text{relevant documents returned}}{\text{relevant documents in the collection}}
```

- **Precision**: of what was returned, how much is relevant?
- **Recall**: of what is relevant, how much was returned?

*Example:* 20 documents returned, 5 relevant, 10 relevant in the collection: precision = 5/20 = 0.25, recall = 5/10 = 0.5.

Returning more documents tends to raise recall and lower precision, and vice versa. Granularity has the same trade-off:

| Units too **large** (whole books) | Units too **small** (single sentences) |
|---|---|
| Query terms match in unrelated parts of a unit: **spurious matches**; relevant information hard to locate: **lower precision** | A relevant passage's terms spread across units, so none matches: **lower recall** |

The problems of large units can be softened by:
- **proximity search**, requiring query terms to appear **close to each other** (MRS 2.4, 7.2.2), and
- **passage and XML retrieval**, returning only the relevant part (MRS Chapter 10).

**There's no universal answer.** A system should offer choices of granularity; whoever deploys it must understand the **collection**, the **users**, their **information needs**, and their **usage patterns**.

---

# Section 2: Determining the vocabulary (MRS 2.2)

## 2.1 Tokenization

### Definition

Given a character sequence and a document unit, **tokenization** is the task of **chopping it into pieces, called tokens**, perhaps throwing away certain characters such as punctuation.

> *Friends, Romans, Countrymen, lend me your ears;* → `Friends` `Romans` `Countrymen` `lend` `me` `your` `ears`

### Tokens, types, and terms

| | Definition |
|---|---|
| **Token** | An **instance** of a sequence of characters in a particular document, grouped as a useful unit for processing |
| **Type** | The **class** of all tokens containing the same character sequence |
| **Term** | A (perhaps **normalized**) type included in the IR system's **dictionary** |

*to sleep perchance to dream*: **5 tokens** (to, sleep, perchance, to, dream), **4 types** ("to" twice), **3 terms** if "to" is a stop word.

In principle index terms could be entirely different from the tokens (e.g., identifiers from a taxonomy), but in modern IR systems they are closely tied to the tokens.

### The central rule

Splitting on whitespace and discarding punctuation is a starting point, but there are many tricky cases. Above all:

> **Documents and queries must be tokenized the same way.**

The tokenizer determines which queries match which documents. The same tokenizer guarantees that a character sequence in a document always matches the same sequence typed in a query. If the index stores *hewlett-packard* as one token but the query is split into *hewlett* and *packard*, nothing matches.

### Hard case 1: Apostrophes

*Mr. O'Neill thinks that the boys' stories about Chile's capital aren't amusing.*

| Options for *O'Neill* | Options for *aren't* |
|---|---|
| `neill` · `oneill` · `o'neill` · `o'` `neill` · `o` `neill` | `aren't` · `arent` · `are` `n't` · `aren` `t` |

Each choice changes which queries match: *neill AND capital* matches under three of the five O'Neill choices. Splitting on every non-alphanumeric character gives the reasonable `o` `neill` but also the clearly wrong `aren` `t`. No simple rule handles every case.

### Hard case 2: Hyphens

| Use of the hyphen | Example | Intuitively |
|---|---|---|
| Splitting up vowels in words | *co-education* | One token |
| Joining nouns as names | *Hewlett-Packard* | Unclear |
| Showing word grouping (copyediting) | *the hold-him-back-and-drag-him-away maneuver* | Several tokens |

Automatic handling is complex: as a **classification problem**, or with **heuristics**, e.g., allowing short hyphenated prefixes (*co-*, *pre-*) but splitting longer hyphenated forms.

### Hard case 3: Whitespace that shouldn't split

| Kind | Examples |
|---|---|
| Names | *San Francisco*, *Los Angeles* |
| Borrowed foreign phrases | *au fait* |
| Compounds written either way | *white space* / *whitespace* |
| Phone numbers, dates | *(800) 234-2333*, *Mar 11, 1983* |

Splitting these causes bad results: a search for *York University* mainly returns documents about *New York University*. Hyphens and spaces also interact: how to tokenize an air fare from *San Francisco-Los Angeles*?

**Query-time handling of hyphens.** Some commercial systems (e.g., Westlaw, Lexis-Nexis) encourage users to type hyphens, and expand any hyphenated query term to all three forms:

> *over-eager* → *over-eager* OR *"over eager"* OR *overeager*

This relies on trained users: a query typed in one of the other two forms gets no expansion.

### Hard case 4: Special tokens

| Kind | Examples |
|---|---|
| Programming languages | *C++*, *C#* |
| Product and aircraft names | *B-52* |
| Titles with symbols | *M\*A\*S\*H* |
| Email addresses | *jblack@mail.yahoo.com* |
| URLs | *http://stuff.big.com/new/specials.html* |
| IP addresses | *142.32.48.231* |
| Tracking numbers | *1Z9999W99845399981* |

One option is **not indexing** numbers, monetary amounts, and URLs, since they greatly expand the vocabulary, but at a cost: people do search for error codes, product numbers, and so on. Some items (e.g., email addresses in an author field) can be indexed separately as **metadata**.

### Hard case 5: Other languages

Tokenization is **language-specific**, so the language must be identified first. **Language identification** works very well with classifiers using short **character sequences** as features, since most languages have distinctive patterns.

| Language | Problem | Approach |
|---|---|---|
| **French** | Elision: *l'ensemble* should match *un ensemble*; hyphenated pronouns: *donne-moi* | Language-specific rules |
| **German** | Compound nouns without spaces: *Computerlinguistik* ("computational linguistics"), *Lebensversicherungsgesellschaftsangestellter* ("life insurance company employee") | **Compound splitter**: check whether a word splits into vocabulary words. MRS reports about a **15%** improvement for German retrieval |
| **Chinese, Japanese, Thai** | **No spaces between words** | **Word segmentation** (longest match against a large vocabulary plus rules for unknown words, or machine-learning sequence models), or indexing **character k-grams** |

Segmentation is imperfect and can be genuinely **ambiguous**: the same two Chinese characters can be one word ("monk") or two ("and" + "still"). **Character k-grams** sidestep this and work well for Chinese because a character is more like a syllable than a letter, usually carries meaning, and most words are short (two characters is the most common length). Japanese further mixes several writing systems.

### In Python

```python
text = "Mr. O'Neill thinks the boys' stories aren't amusing."
text.split()
# ['Mr.', "O'Neill", 'thinks', 'the', "boys'", 'stories', "aren't", 'amusing.']
import re
re.findall(r"[A-Za-z0-9]+", text)
# ['Mr', 'O', 'Neill', 'thinks', 'the', 'boys', 'stories', 'aren', 't', 'amusing']
```

Whitespace splitting leaves punctuation attached ("amusing."); non-alphanumeric splitting produces "aren" and "t". Real tokenizers (NLTK, spaCy) use many language-specific rules.

---

## 2.2 Stop words

### Definition and construction

**Stop words** are extremely common words of **little value** in selecting documents that match a user's need, excluded from the vocabulary entirely. A **stop list** is typically built by:
1. sorting terms by **collection frequency** (total occurrences in the whole collection),
2. taking the **most frequent** terms,
3. often **filtering them by hand** for meaning in the domain.

MRS's 25 semantically non-selective words common in Reuters-RCV1:

> a, an, and, are, as, at, be, by, for, from, has, he, in, is, it, its, of, on, that, the, to, was, were, will, with

Hand filtering matters because "uninformative" depends on the collection: in legal documents, *court* may be nearly uninformative; in general news, it isn't.

**Why a few words matter so much** (MRS 5.1.2): word frequencies follow **Zipf's law**: the most frequent word appears about twice as often as the second, three times as often as the third, and so on. A handful of words account for a large share of all tokens.

### Benefit

A stop list **significantly reduces the number of postings** to store (stop words occur in nearly every document, so their postings lists are the longest). Most of the time, dropping them does little harm: keyword searches with *the* or *by* aren't useful.

### Cost

**Phrase searches** suffer:
- *"President of the United States"* is more precise than *President AND "United States"*;
- *"flights to London"* loses its meaning without *to* (it would also match flights *from* London);
- Vannevar Bush's article *"As we may think"* is hard to find if its first three words are stopped out;
- **titles consisting entirely of stop words** vanish: *To be or not to be*, *Let It Be*.

### The trend: smaller stop lists, or none

IR systems have moved from **large** stop lists (200–300 terms), to **very small** ones (7–12 terms), to **none**. **Web search engines generally don't use stop lists.** Modern systems handle common words better:

| Technique | Effect | Source |
|---|---|---|
| **Index compression** | Postings of common words take little space | MRS Chapter 5 |
| **Term weighting** | Very common words get little weight, so little impact on rankings | MRS 6.2; P03L10 (idf) |
| **Impact-sorted indexes** | Scanning a postings list can stop early once weights get small | MRS 7.1.5 |

So including stop words costs little in index size or query time, and keeps phrase queries working. **Inverse document frequency** (P03L10) in effect keeps stop words in the index but makes them harmless.

### In practice

Stop lists remain common in **text mining** (clustering, topic analysis), where very common words add noise. Libraries provide lists (e.g., NLTK's English list of about 180 words). Store the stop list as a **set**, so each check is $`O(1)`$ on average (P03L09a, 3.3):

```python
STOP = {"a", "an", "and", "the", "of", "to", "is", "in"}
tokens = ["the", "price", "of", "a", "flight", "to", "london"]
[t for t in tokens if t not in STOP]   # ['price', 'flight', 'london']
```

The result has lost the difference between a flight *to* London and one *from* London.

---

## 2.3 Normalization

### Definition

**Token normalization** is the process of **canonicalizing** tokens so that matches occur despite superficial differences in the character sequences. A query for *USA* should match *U.S.A.*

### Approach 1: Equivalence classes

The most standard approach: create **equivalence classes**, groups of tokens treated as the same term, usually named after one member. *anti-discriminatory* and *antidiscriminatory* both map to **antidiscriminatory**, in documents and queries.

The classes are created **implicitly**, by **mapping rules that remove characters**:

| Rule | Example |
|---|---|
| Delete periods | *U.S.A.* → *USA* |
| Delete hyphens | *anti-discriminatory* → *antidiscriminatory* |

Tokens that become identical after the rules are equivalent; no list of classes is computed in advance. Rules that **remove** characters are easy to write; rules that **add** them (*antidiscriminatory* → *anti-discriminatory*) are much harder, since you'd need to know where the hyphen goes.

### Approach 2: Expansion lists

Keep tokens **unnormalized** and record **relations** between them, possibly extended to hand-built **synonym** lists (*car* / *automobile*, MRS Chapter 9):

| Method | How it works |
|---|---|
| **Query-time expansion** | Index the original tokens; for each query term, search a list of vocabulary entries. The query term acts as an **OR** of several postings lists. |
| **Index-time expansion** | When a document contains *automobile*, also index it under *car*, and vice versa. |

Both are **considerably less efficient** than equivalence classing (more postings to store and merge). Their advantage: they can be **asymmetric**.

| Query term | Terms searched |
|---|---|
| *Windows* | Windows |
| *windows* | Windows, windows, window |
| *window* | window, windows |

A user typing *windows* might mean the operating system, so *Windows* is included. A user typing *window* almost certainly doesn't, so *Windows* is left out, though matching *windows* is still sensible. An **equivalence class can't do this**: it would merge all three in every direction.

The right amount of classing or expansion is a balance: too little misses relevant documents (**lower recall**); too much merges unrelated words (**lower precision**).

### Accents and diacritics

In English, diacritics matter little (*cliché* / *cliche*, *naïve* / *naive*). In other languages they matter more: Spanish *peña* = "cliff," *pena* = "sorrow."

**What decides is usually not linguistic correctness but how users are likely to type queries.** Users often omit diacritics (laziness, keyboards, input tools), so it's often best to **remove diacritics** in documents and queries alike, accepting occasional merges like *peña* / *pena*.

```python
import unicodedata
def strip_accents(s):
    decomposed = unicodedata.normalize("NFD", s)          # é → e + combining accent
    return "".join(c for c in decomposed if unicodedata.category(c) != "Mn")
strip_accents("naïve café peña")   # 'naive cafe pena'
```

### Capitalization and case folding

**Case folding** reduces all letters to **lowercase**. It lets *Automobile* at the start of a sentence match *automobile*, and suits Web search, where users type in lowercase regardless of correct capitalization. (In ASCII it's cheap: cases differ by one bit, P03L09a 1.5.)

But it merges **proper nouns** with the common words they come from:

| Proper noun | Common word(s) |
|---|---|
| *General Motors* | general, motors |
| *the Associated Press* | associated, press |
| *the Fed* | fed |
| *Bush*, *Black* (surnames) | bush, black |
| *C.A.T.* (a company) | cat |

**Alternatives:**
- **A heuristic**: lowercase only words at the **beginning of a sentence**, and all words in a **title** written entirely or mostly in capitals (these are usually ordinary words that happen to be capitalized); leave capitalized words **mid-sentence** alone (usually proper nouns).
- **Truecasing**: a **machine-learning** model that decides, using more features, when to lowercase.

**MRS's practical conclusion:** getting capitalization right this way probably doesn't help if users type everything in lowercase anyway, so **lowercasing everything often remains the most practical solution**.

### Other normalization issues in English

- Archaic or contracted forms: *ne'er* / *never*
- British and American spelling: *colour* / *color*
- Dates, times, and similar items in several formats: *3/12/91* / *Mar. 12, 1991*. Recognizing them also requires knowing the convention: *3/12/91* is March 12 in the US, but 3 December in much of Europe.

### Other languages

Collections and the Web contain **many languages**, sometimes mixed within one document (a French email quoting an English contract). Each language needs its own normalization, so the language must be **identified** first. Some bring extra challenges: Japanese mixes several writing systems, and the same word can appear in different scripts, ideally normalized to one equivalence class.

---

## 2.4 Stemming and lemmatization

### The problem

Documents use **different forms of a word** for grammatical reasons (*organize*, *organizes*, *organizing*), and there are **families of related words** with similar meanings (*democracy*, *democratic*, *democratization*). It often seems useful for a search for one of these words to return documents containing the others.

| Kind of word form | What it does | Examples |
|---|---|---|
| **Inflection** | Changes a word's **grammatical form** (number, tense, person), keeping the same word and part of speech | *car* → *cars*; *organize* → *organizing*; *be* → *am, are, is* |
| **Derivation** | Forms a **new word**, often a different part of speech, by adding affixes | *democracy* → *democratic* → *democratization* |

### The goal

Both stemming and lemmatization aim to **reduce inflectional forms, and sometimes derivationally related forms, of a word to a common base form**:

> *am, are, is* → **be** · *car, cars, car's, cars'* → **car**
> *the boy's cars are different colors* → **the boy car be differ color**

### Stemming versus lemmatization

| | **Stemming** | **Lemmatization** |
|---|---|---|
| Method | A **crude heuristic** process that **chops off the ends of words**, hoping to be right most of the time | Doing things **properly**, with a **vocabulary** and **morphological analysis** |
| Removes | Often **derivational** affixes as well as inflections | Normally **inflectional endings only** |
| Output | A **stem** (not necessarily a word) | The **lemma**: the base or **dictionary form** |
| Uses context | No | Yes (e.g., part of speech) |
| Knowledge required | Language-specific rules | A complete vocabulary and morphological analysis |
| Typically merges | **Derivationally related** words | The **inflectional forms** of one lemma |

**Example: *saw*.** A stemmer might return ***s***; a lemmatizer returns ***see*** if *saw* is a **verb**, and ***saw*** if it's a **noun**.

This processing is often done by a **plug-in component** of the indexing process; many exist, commercial and open-source.

### The Porter stemmer

**Porter's algorithm** (1980) is the most common stemmer for English, and has repeatedly been shown to be **empirically very effective**.
- **5 phases** of word reductions, applied **in sequence**.
- Within each phase, conventions select the rule to apply, such as **the rule matching the longest suffix** in each rule group.

**First phase:**

| Rule | Example |
|---|---|
| SSES → SS | *caresses* → *caress* |
| IES → I | *ponies* → *poni* |
| SS → SS | *caress* → *caress* |
| S → (nothing) | *cats* → *cat* |

The longest-suffix convention matters: *caress* ends in both SS and S; the longest match, SS → SS, leaves it unchanged (otherwise S → would give *cares*).

**The measure of a word.** Many later rules apply only if the remaining stem is **long enough**, judged by its **measure**, which loosely counts syllables, to decide whether the ending is a **suffix** or part of the **stem**. The rule

> (m > 1) EMENT → (nothing)

maps ***replacement*** → ***replac***, but leaves ***cement*** alone (instead of *c*).

*How m is computed:* write the word as consonant groups (C) and vowel groups (V); every word has the form [C](VC)<sup>m</sup>[V]. *replac* = r · e · pl · a · c = C(VC)(VC), so m = 2 > 1: the rule applies. *c* = C, so m = 0: it doesn't.

**Stems needn't be words** (*poni*, *replac*, *oper*): **the exact stemmed form doesn't matter, only the equivalence classes it forms.** A stemmer is a rule-based way of building the equivalence classes of 2.3.

### Other stemmers

The older, one-pass **Lovins** stemmer (1968) and the newer **Paice/Husk** stemmer (1990). On the start of MRS's sample sentence:

| | Output |
|---|---|
| **Original** | *Such an analysis can reveal features that are not easily visible* |
| **Lovins** | such an analys can reve featur that ar not eas vis |
| **Porter** | such an analysi can reveal featur that ar not easili visibl |
| **Paice** | such an analys can rev feat that are not easy vis |

Stemmers differ in **aggressiveness**: Paice cuts most, Porter least of the three. **Particular domains may need special stemming rules.**

### Overstemming and understemming

| Error | Meaning | Porter examples | Hurts |
|---|---|---|---|
| **Overstemming** | Unrelated words get the same stem | *university*, *universal* → **univers**; *organize* → **organ** (same as the body part) | Precision |
| **Understemming** | Related words get different stems | *democracy* → **democraci** but *democratic* → **democrat**; *alumnus* → **alumnu** but *alumni* → **alumni** | Recall |

### Effect on retrieval

For **English**:
- full **lemmatization** brings **at most very modest benefits**;
- either form of normalization tends **not to improve retrieval much in aggregate**: it helps a lot for some queries and **hurts just as much** for others.

> **Stemming increases recall while harming precision.**

**Example.** Porter reduces *operate, operating, operates, operation, operative, operatives, operational* all to ***oper***. Since *operate* is a common verb, precision drops for queries such as *operational AND research*, *operating AND system*, *operative AND dentistry*.

A lemmatizer wouldn't completely fix this, because particular inflectional forms occur in particular **collocations** (fixed phrases): a sentence with *operate* and *system* isn't a good match for *operating AND system*. **Better normalization depends more on how words are actually used than on formal morphology.**

For languages with **much richer morphology**, such as **Spanish, German, and Finnish**, evaluations (the European CLEF campaigns) have repeatedly shown **quite large gains** from stemming, and from compound splitting for languages like German.

### In Python

```python
from nltk.stem.porter import PorterStemmer
ps = PorterStemmer(mode=PorterStemmer.ORIGINAL_ALGORITHM)   # Porter's original rules
[ps.stem(w) for w in ["ponies", "replacement", "cement", "operational"]]
# ['poni', 'replac', 'cement', 'oper']

from nltk.stem import WordNetLemmatizer        # needs nltk.download("wordnet")
lem = WordNetLemmatizer()
lem.lemmatize("saw", pos="v"), lem.lemmatize("saw", pos="n")   # ('see', 'saw')
```

The lemmatizer needs the **part of speech**, the context a stemmer doesn't use. (NLTK's default `PorterStemmer` mode adds some extensions; `ORIGINAL_ALGORITHM` gives Porter's version.)

---

## 2.5 The whole pipeline, from bytes to terms

### A document, step by step

Input, as UTF-8 bytes: `<h1>Caf&eacute; Owners</h1><p>The U.S.A.&#39;s caf&eacute;s are operating at a loss.</p>`

| Step | Section | Decision | Result |
|---|---|---|---|
| 1. Decode | 1.1 | UTF-8 (declared by the server) | Characters |
| 2. Extract the text | 1.1 | Remove markup; decode entities | *Café Owners The U.S.A.'s cafés are operating at a loss.* |
| 3. Choose the unit | 1.2 | One document, docID 7 (title could be a separate zone) | Document 7 |
| 4. Tokenize | 2.1 | Split on spaces and punctuation; keep *U.S.A.*; drop possessive *'s* | Café · Owners · The · U.S.A. · cafés · are · operating · at · a · loss |
| 5. Case folding | 2.3 | Lowercase | café · owners · the · u.s.a. · cafés · are · operating · at · a · loss |
| 6. Stop words | 2.2 | {the, are, at, a} | café · owners · u.s.a. · cafés · operating · loss |
| 7. Normalize | 2.3 | Delete periods; remove diacritics | cafe · owners · usa · cafes · operating · loss |
| 8. Stem | 2.4 | Porter | **cafe · owner · usa · cafe · oper · loss** |

**10 tokens → 6 term occurrences → 5 terms**: *cafe* (tf = 2), *owner*, *usa*, *oper*, *loss*. *Café* (title) and *cafés* (text) became the same term.

**Postings for document 7:** cafe → (7, tf=2) · loss → (7, 1) · oper → (7, 1) · owner → (7, 1) · usa → (7, 1).

### A query through the same pipeline

*Operations in the USA* → operations · in · the · USA → operations · in · the · usa → operations · usa (stop words *in*, *the*) → **oper · usa**.

Both terms are in document 7's postings: the document **matches**, though it never contains *operations*. It's about cafés *operating* at a loss, while the user may mean military or business operations: stemming raised **recall** at a possible cost in **precision**.

### Principles of the pipeline

**1. Documents and queries get the same processing**: tokenizer, case folding, stop list, normalization, stemmer. (The only deliberate exception: asymmetric query expansion, 2.3.)

**2. The order of steps matters:**

| Must come first | Before | Why |
|---|---|---|
| Decoding | Everything | Later steps work on characters, not bytes |
| Removing markup, decoding entities | Tokenizing | Otherwise *eacute*, *h1* become tokens |
| Case folding | Stop-word removal | Stop lists are lowercase: *The* wouldn't match *the* |
| Removing possessive *'s* and periods | Stemming | Stemmers expect plain words |
| Removing diacritics | Stemming | Rule-based stemmers like Porter's are written for plain English letters |
| Stop-word removal | Stemming (usually) | Stop lists hold unstemmed words: stemming first turns *was* into *wa* |

**3. Every step trades recall against precision:**

| Step | More aggressive choice | Effect |
|---|---|---|
| Document unit | Larger units | Higher recall, lower precision |
| Tokenization | Splitting more (e.g., hyphens) | Matches compound parts, breaks names |
| Stop words | Longer stop list | Smaller index, broken phrase queries |
| Normalization | More classes, accent removal, case folding | Higher recall; merges *Bush*/*bush*, *peña*/*pena* |
| Stemming | More aggressive stemmer | Higher recall, lower precision (*oper*) |

**4. The right choices depend on collection, language, and users.** The language must be identified early, since tokenization, stop lists, and stemming depend on it.

**5. Modern systems keep information and weight it**, instead of discarding (stop lists) or over-merging: **term weighting** (idf, P03L10) makes common terms nearly weightless without deleting them.

**6. The pipeline shapes the vocabulary.** Case folding, normalization, and stemming each merge types, giving a smaller index but fewer distinctions.

### Where this leads

The pipeline's output, **terms with docIDs and frequencies**, feeds **P03L10** (tf-idf weights, cosine ranking) and **P03L11** (intersecting postings lists for Boolean queries).

---

# Bridge: from terms to an inverted index (MRS 1.1–1.2)

*This material belongs to P03L10, but it connects the vocabulary of this lesson to indexing, so it's summarized here. How tf and df become weights and rankings (tf-idf, the vector-space model, cosine similarity) is explained in full in `P03L10_Vector_Space_Model.md`.*

## The whole chain

```
bytes ──decode──▶ characters ──split into units──▶ documents (docIDs)
      ──tokenize──▶ tokens ──stop words, normalize, stem──▶ terms
      ──pair with docIDs, sort, group──▶ postings ──▶ inverted index
```

## Worked example

| docID | Text |
|---|---|
| 1 | *Data mining finds patterns in data.* |
| 2 | *Text mining is data mining for text.* |
| 3 | *Patterns in text.* |

- **Collection (corpus):** the set of all texts to be searched. **Document:** the chosen unit. **docID:** its number.
- **Tokens** (after case folding): 6 + 7 + 3 = **16**.
- **Types:** data, mining, finds, patterns, in, text, is, for = **8**.
- **Terms** (stop list {in, is, for}): data, finds, mining, patterns, text = **5**. The set of terms is the **vocabulary**; the data structure storing it is the **dictionary** (or **lexicon**), an IR term, not an ordinary dictionary of definitions.

## The term-document incidence matrix (MRS 1.1)

One **row per term**, one **column per document**; entry 1 if the term occurs in the document:

| Term | Doc 1 | Doc 2 | Doc 3 |
|---|---|---|---|
| data | 1 | 1 | 0 |
| finds | 1 | 0 | 0 |
| mining | 1 | 1 | 0 |
| patterns | 1 | 0 | 1 |
| text | 0 | 1 | 1 |

Each row is the term's **incidence vector**. A Boolean query is an operation on rows: *data AND text* → 110 AND 011 = 010 → document 2.

**The problem is sparsity.** MRS's illustration: 1 million documents and 500,000 terms give half a trillion entries, but if each document uses about 1,000 distinct terms, at most 1 billion are 1s: **over 99.8% zeros**. The solution: **record only the 1s**.

## Postings and the inverted index

| Term | Postings list |
|---|---|
| data | → 1 → 2 |
| finds | → 1 |
| mining | → 1 → 2 |
| patterns | → 1 → 3 |
| text | → 2 → 3 |

- A **posting** records that a term occurs in a document (here, just a docID).
- A **postings list** is all the postings of one term.
- The **postings** are all postings lists together. Here: **9** postings, against 15 matrix entries; on a real collection, about a billion instead of half a trillion.
- An **inverted index** (**inverted file**) = **dictionary** + a **postings list** for each term.

**Why "inverted":** documents naturally point to their words (*document → terms*, a **forward index**); the inverted index reverses this (*term → documents*), which is what search needs. In IR, "the index" usually means the inverted index.

**Conventions:**
- **Postings lists are sorted by docID**, so two lists can be intersected in a single pass, like the merge step of mergesort: *data AND text* → walk [1, 2] and [2, 3] together → [2] (P03L11).
- **The dictionary stores term statistics**, especially the **document frequency**.

## Building the index (MRS 1.2)

The four major steps:
1. **Collect** the documents.
2. **Tokenize** the text.
3. Do **linguistic preprocessing**, producing normalized tokens: the **terms**.
4. **Index** the documents each term occurs in, by creating an inverted index of a dictionary and postings.

Step 4 by **sorting**:
- **a.** Make **(term, docID)** pairs for every term occurrence: (data, 1) (mining, 1) (finds, 1) (patterns, 1) (data, 1) (text, 2) (mining, 2) (data, 2) (mining, 2) (text, 2) (patterns, 3) (text, 3).
- **b.** **Sort** by term, then by docID: (data, 1) (data, 1) (data, 2) (finds, 1) (mining, 1) (mining, 2) (mining, 2) (patterns, 1) (patterns, 3) (text, 2) (text, 2) (text, 3).
- **c.** **Merge** multiple occurrences of a term in the same document.
- **d.** **Split** into the dictionary (with statistics) and the postings.

Sorting is the core of index construction (one reason for P04L12). For collections too large for memory, sorting is done in blocks on disk (MRS Chapter 4).

## Three frequencies

| Measure | Notation | Definition | For "mining" |
|---|---|---|---|
| **Term frequency** | $`\text{tf}_{t,d}`$ | Occurrences of $`t`$ in document $`d`$ | $`\text{tf}_{\text{mining},1} = 1`$, $`\text{tf}_{\text{mining},2} = 2`$ |
| **Document frequency** | $`\text{df}_t`$ | **Documents** containing $`t`$ = length of its postings list | 2 |
| **Collection frequency** | $`\text{cf}_t`$ | Total **occurrences** of $`t`$ in the collection | 3 |

| Term | Postings list | df | cf |
|---|---|---|---|
| data | 1, 2 | 2 | 3 |
| finds | 1 | 1 | 1 |
| mining | 1, 2 | 2 | 3 |
| patterns | 1, 3 | 2 | 2 |
| text | 2, 3 | 2 | 3 |

- **cf** is used to build **stop lists** (2.2).
- **df** is stored in the dictionary: used to order query processing (P03L11) and for **idf** weighting (P03L10).
- **tf** is stored **in each posting** for ranking: data → (1, tf=2) → (2, tf=1).

## Other things worth knowing

- **Storage:** the **dictionary** is usually kept in **memory** (often a hash table or a tree, P04L14); the **postings** are larger and usually on **disk**. Postings lists can be **linked lists** (easy insertions) or **arrays** (less space, faster scans thanks to locality, P03L09a 2.1).
- **Positional indexes:** postings that also store the **positions** of each occurrence, needed for phrase queries such as *"flights to London"* (MRS 2.4). Phrase queries only work if stop words are indexed.
- **Vocabulary growth (Heaps' law, MRS 5.1.1):** the vocabulary grows with the collection, roughly as the square root of its size. Numbers, names, and typos keep adding terms, so tokenization choices for special tokens affect index size.

---

## Glossary

| Term | Meaning |
|---|---|
| Encoding | Rule for turning characters into bytes (e.g., UTF-8); must be known to decode a document |
| Mojibake | Garbled text from decoding with the wrong encoding |
| Character entity | An escaped character in HTML/XML, e.g., `&amp;` for & |
| Markup | Tags describing a document's structure, not its content |
| Zone | A separately indexed part of a document (title, author, date) |
| Document unit | What counts as one document for indexing |
| Indexing granularity | How large each document unit is |
| Precision | Fraction of returned documents that are relevant |
| Recall | Fraction of relevant documents that are returned |
| Proximity search | Requiring query terms to appear close together |
| Tokenization | Chopping a character sequence into tokens |
| Token | An instance of a character sequence in a document |
| Type | The class of all tokens with the same character sequence |
| Term | A (normalized) type included in the index's dictionary |
| Compound splitter | Module splitting compound words into vocabulary words (e.g., German) |
| Word segmentation | Finding word boundaries in text written without spaces |
| Character k-gram | A sequence of $`k`$ consecutive characters, indexed instead of words |
| Language identification | Determining a document's language, e.g., from character sequences |
| Stop word / stop list | A very common word excluded from the index / the list of such words |
| Zipf's law | Word frequencies are inversely proportional to their frequency rank |
| Normalization | Canonicalizing tokens so superficially different ones match |
| Equivalence class | A group of tokens treated as one term, created by mapping rules |
| Query expansion | Searching a list of related terms for each query term |
| Diacritic | An accent or similar mark on a letter |
| Case folding | Reducing all letters to lowercase |
| Truecasing | Machine-learning approach to deciding when to lowercase |
| Inflection | A change of a word's grammatical form (number, tense, person) |
| Derivation | Forming a new, related word by adding affixes |
| Stemming | Heuristic chopping of word endings to reach a common stem |
| Lemmatization | Reducing a word to its dictionary form using vocabulary and morphological analysis |
| Lemma | The base or dictionary form of a word |
| Porter stemmer | The most common English stemmer: 5 phases of suffix-removal rules |
| Measure (m) | Porter's rough syllable count, deciding whether an ending is a suffix |
| Overstemming / understemming | Unrelated words merged / related words not merged |
| Collocation | A fixed combination of words, such as *operating system* |
| Collection (corpus) | The set of texts to be searched |
| docID | A number identifying a document |
| Vocabulary / dictionary (lexicon) | The set of terms / the data structure storing it |
| Term-document incidence matrix | Terms × documents, 1 if the term occurs in the document |
| Incidence vector | A term's row in the incidence matrix |
| Posting / postings list / postings | A term–document occurrence record / all of one term's postings / all postings lists |
| Inverted index (inverted file) | Dictionary + postings: a map from terms to documents |
| Forward index | A map from documents to their terms |
| tf / df / cf | Term frequency in a document / document frequency / collection frequency |
| Positional index | An inverted index whose postings also store positions |
| Heaps' law | Vocabulary size grows roughly as the square root of the collection size |

---

## Key takeaways

1. Text processing is a **pipeline** from bytes to terms. Each step makes decisions, and **early errors propagate**.
2. **Decoding** needs the right **encoding** (from metadata, heuristics, or the user), the right **format** decoder, entity decoding, and separation of text from markup. **Save the encoding**: it's evidence of the **language**.
3. The **document unit** decides what a result is. **Granularity** trades **precision** (units too large: spurious matches) against **recall** (units too small: terms split across units).
4. **Tokens** are occurrences, **types** are distinct sequences, **terms** are what gets indexed. **Tokenize documents and queries the same way.**
5. Tokenization has no universal rule: apostrophes, hyphens, multi-word names, special tokens, and **language-specific** problems (French elision, German compounds, unsegmented Chinese) all need decisions.
6. **Stop lists** shrink the index but break **phrase queries**. Modern search engines avoid them, relying on **compression**, **term weighting (idf)**, and **impact-sorted indexes**.
7. **Normalization** uses **equivalence classes** (efficient, implicit, symmetric) or **expansion lists** (flexible, asymmetric, costlier). Removing **diacritics** and **case folding** follow how users type queries; **lowercasing everything** is often the most practical choice.
8. **Stemming** chops endings heuristically (Porter: 5 phases, longest-suffix rule, measure condition); **lemmatization** returns dictionary forms using vocabulary and context. Only the **equivalence classes** matter, not the stems themselves.
9. Stemming **increases recall and harms precision** (*operate … operational* → *oper*). It helps little for English in aggregate, but a lot for richly inflected languages (Spanish, German, Finnish).
10. In the **whole pipeline**, documents and queries get **identical processing**, the **order of steps** matters, and **every step trades recall against precision**.
11. An **inverted index** maps each **term** in the **dictionary** to its **postings list** of docIDs, sorted by docID. It's the sparse representation of the incidence matrix, built by **sorting (term, docID) pairs**. Keep **tf**, **df**, and **cf** distinct.

---

## Self-check questions

1. Name the three ways MRS gives for determining a document's encoding.
2. Why should the encoding be saved once it's determined? Give an example of a problem caused later by getting the language wrong.
3. What text should come out of `<p>Fish &amp; chips &mdash; caf&eacute;</p>`?
4. In an Arabic document stored in modern Unicode, are characters in reading order or display order? What handles the difference?
5. An mbox file contains 200 emails, 50 of which each have one PDF attached. If each email and each attachment is a separate document, how many documents are indexed?
6. Explain the "Chinese toys" problem in terms of precision or recall.
7. With single-sentence units, why might *cheap hotel Rome* miss "We stayed in Rome. The hotel was cheap."? Which measure suffers?
8. A search returns 20 documents, 5 relevant; the collection has 10 relevant documents. What are precision and recall?
9. In *the cat and the hat and the bat*, how many tokens and types are there? With *the* and *and* as stop words, how many terms?
10. Why must documents and queries be tokenized the same way? Give an example.
11. One token or several, and why: *Hewlett-Packard*, *co-education*, *San Francisco*, *192.168.1.1*?
12. Why does German retrieval benefit from a compound splitter, and why do Chinese systems often index character k-grams?
13. How is a stop list typically built, according to MRS?
14. Give one advantage of a stop list, and two queries it would harm.
15. Why can Web search engines do without a stop list? Name two techniques MRS mentions.
16. Apply the stop list {the, of, and, to, in} to *the history of art and design in the city*.
17. Which mapping rules put *U.S.A.*, *USA*, and *usa* into the same equivalence class?
18. Why are rules that remove characters easier to write than rules that add them?
19. Why are expansion lists less efficient than equivalence classes, whether applied at query time or at index time?
20. Apply the heuristic case-folding rule to *Bush said the Fed would act.* Which word does it handle wrongly, and why?
21. What date might *3/12/91* represent, and why does this complicate normalization?
22. For the collection D1 *The cost of a cheap flight.*, D2 *A cheap hotel.*, D3 *The flight and the hotel.*, with case folding and the stop list {the, of, a}: how many tokens, types, and terms?
23. Build the inverted index for that collection, with each term's df.
24. Which documents answer *cheap AND flight*? Show the intersection.
25. What are $`\text{tf}_{\text{the},3}`$ and $`\text{cf}_{\text{the}}`$? Why don't they appear in the index?
26. Why are postings lists sorted by docID?
27. What's the difference between inflection and derivation? Give an example of each.
28. What would a stemmer and a lemmatizer each do with *saw*? Why can only the lemmatizer get it right?
29. Using Porter's first-phase rules and the longest-suffix convention, stem *passes*, *flies*, *glass*, and *dogs*.
30. Why does (m > 1) EMENT → turn *replacement* into *replac* but leave *cement* alone?
31. Why doesn't the exact stemmed form matter?
32. Give one example of overstemming and one of understemming by the Porter stemmer. Which measure does each hurt?
33. Explain, with the *oper* example, why stemming increases recall but harms precision. Would a lemmatizer fix it?
34. Why does stemming help much more for Finnish or German than for English?
35. Run *Running shoes aren't cheap in the U.K.* through the pipeline of 2.5 (stop list {in, the, are}). Which terms result?
36. Why must case folding come before stop-word removal, and stop-word removal usually before stemming?

---

## Answers

1. **Metadata** provided with the document, **heuristic methods**, and **user selection**. (It can also be framed as a machine-learning classification problem.)
2. Because the encoding is **evidence about the language**, which determines later steps. Example: a German document treated as English gets no compound splitting, so *Versicherung* wouldn't match *Lebensversicherung*; and an English stemmer would chop German words wrongly.
3. **Fish & chips — café**: tags removed; `&amp;` → &, `&mdash;` → —, `&eacute;` → the single character é.
4. **Reading (conceptual) order**; the **display software** handles reading direction and letter shapes.
5. 200 + 50 = **250**.
6. With whole books as documents, a book mentioning *China* in chapter 1 and *toys* in its last chapter matches, though it's irrelevant: **precision drops**.
7. "Rome" is in one sentence, "hotel" and "cheap" in the next, so **no unit contains all three terms**; the relevant review isn't returned: **recall drops**.
8. Precision = 5/20 = **0.25**; recall = 5/10 = **0.5**.
9. **8 tokens**; **5 types** (the, cat, and, hat, bat); **3 terms** (cat, hat, bat).
10. The tokenizer decides which queries match which documents; the same tokenizer guarantees that a character sequence in a document matches the same sequence in a query. Example: index stores *hewlett-packard* as one token, query split into *hewlett* and *packard*: no match.
11. *Hewlett-Packard*: a name, so arguably **one** token (or index both forms). *co-education*: **one** token (*coeducation*): the hyphen just splits vowels. *San Francisco*: ideally **one** token, since splitting on the space breaks a name. *192.168.1.1*: **one** token: splitting on periods destroys the IP address.
12. **German** writes compounds without spaces, so a query for a part (*Versicherung*) wouldn't match the compound; splitting into vocabulary words fixes this (about 15% improvement). **Chinese** has no spaces, segmentation is imperfect and ambiguous, characters usually carry meaning, and most words are short, so indexing **character k-grams** works well without segmenting.
13. Sort terms by **collection frequency**, take the **most frequent**, and often **filter by hand** for meaning in the domain.
14. **Advantage:** far fewer postings to store. **Harmed:** *To be or not to be* (only stop words), *flights to London* (meaning lost), *"President of the United States"*, *"As we may think"*.
15. Because modern techniques make common words cheap and harmless: **index compression**, **term weighting** (idf), and **impact-sorted indexes** (any two).
16. **history, art, design, city**.
17. **Delete periods** (*U.S.A.* → *USA*) and **case folding** (*USA* → *usa*).
18. Removing characters needs no knowledge of the word (delete every hyphen). Adding them requires knowing **where** they belong (*antidiscriminatory* → *anti-discriminatory*), which a simple rule can't know.
19. Each query term becomes an **OR** of several postings lists (query time), or each document is indexed under several terms (index time): either way, **more postings to store and merge**.
20. The rule lowercases sentence-initial words, so it produces *bush* — wrongly turning the surname **Bush** into the common word, since it happens to start the sentence. *Fed*, mid-sentence, is correctly kept capitalized.
21. **March 12, 1991** in the US, but **3 December 1991** in much of Europe. Normalizing dates requires recognizing the format *and* knowing which convention the document uses.
22. **Tokens:** D1: the, cost, of, a, cheap, flight (6); D2: a, cheap, hotel (3); D3: the, flight, and, the, hotel (5): **14**. **Types:** the, cost, of, a, cheap, flight, hotel, and: **8**. **Terms:** cost, cheap, flight, hotel, and: **5** (*and* isn't in this stop list).

23. | Term | df | Postings list |
    |---|---|---|
    | and | 1 | → 3 |
    | cheap | 2 | → 1 → 2 |
    | cost | 1 | → 1 |
    | flight | 2 | → 1 → 3 |
    | hotel | 2 | → 2 → 3 |

24. Intersect cheap [1, 2] with flight [1, 3]: walk both lists, keeping docIDs present in both: **document 1**.
25. $`\text{tf}_{\text{the},3} = 2`$ (*the flight and the hotel*); $`\text{cf}_{\text{the}} = 3`$ (once in D1, twice in D3). *the* is a **stop word**, removed before indexing, so it has no postings.
26. So that two postings lists can be **intersected in a single pass**, walking both together like the merge step of mergesort, in time proportional to their total length.
27. **Inflection** changes a word's grammatical form, keeping the same word: *car* → *cars*, *walk* → *walked*. **Derivation** forms a new word, often of a different part of speech: *democracy* → *democratic*.
28. A stemmer might return **s**; a lemmatizer returns **see** (verb) or **saw** (noun). Only the lemmatizer uses **context** (the part of speech) and a **vocabulary**, which is what's needed to tell the two uses apart.
29. *passes* → **pass** (SSES → SS); *flies* → **fli** (IES → I); *glass* → **glass** (SS → SS, the longest match, so S → doesn't apply); *dogs* → **dog** (S →).
30. Removing EMENT leaves *replac*, with measure m = 2 > 1, so the rule applies. For *cement* it would leave *c*, with m = 0, so the rule doesn't apply: EMENT is treated as part of the stem, not a suffix.
31. Because stemming only serves to put related words into the same **equivalence class**: what matters is that *operate* and *operating* get the same stem, not what that stem looks like.
32. **Overstemming:** *university* and *universal* → *univers* (hurts **precision**). **Understemming:** *alumnus* → *alumnu*, *alumni* → *alumni* (hurts **recall**).
33. All forms of *operate* become *oper*, so more documents match each query (**higher recall**), but *operating AND system* now also matches documents where someone *operates* something and a *system* is mentioned (**lower precision**). A lemmatizer wouldn't fully fix it, because *operating system* is a **collocation**: the specific form matters, not just the lemma.
34. They have **much richer morphology**: a word appears in many more forms (Finnish nouns have over a dozen case forms; German also builds compounds), so without stemming most query forms would miss most document forms. English has few inflected forms, so the gain is small.
35. Tokens: Running · shoes · aren't · cheap · in · the · U.K. → case folding → running · shoes · aren't · cheap · in · the · u.k. → stop words → running · shoes · aren't · cheap · u.k. → normalize (periods) → running · shoes · aren't · cheap · uk → stem → **run · shoe · aren't · cheap · uk** (the apostrophe in *aren't* would need a tokenization decision, e.g., splitting into *are* + *n't*).
36. **Case folding first**, because stop lists are lowercase: *The* at the start of a sentence wouldn't match *the*. **Stop words before stemming**, because stop lists contain unstemmed words: stemming first can turn a stop word into a form not on the list (*was* → *wa*).

---

## Connections

| Topic in this lesson | Developed in |
|---|---|
| Encodings, UTF-8, mojibake | P03L09a, 1.5 (characters) |
| Sets for stop lists; dictionaries for the vocabulary | P03L09a, 3.3 (sets and dictionaries) |
| Case folding as a one-bit change | P03L09a, 1.5 |
| Boolean retrieval, term weighting, idf, tf-idf | P03L10 (vector-space model and tf-idf) |
| Intersecting sorted postings lists | P03L11 (inverted indexes for queries) |
| Sorting (term, docID) pairs | P04L12 (sorting) |
| Hash tables for the dictionary | P04L14 (the map ADT and hashing) |
| Sparsity of the incidence matrix | P01L02 (sparsity, bag of words) |
| Cosine similarity of document vectors | P02L06 (distance measures), P03L10 |
