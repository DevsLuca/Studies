# AMDM study sessions · Handoff to a new chat

**Course:** Algorithmic Methods of Data Mining and Laboratory (Sapienza, 10628014, 9 CFU) · **Exam:** January 12
**Role:** Claude teaches as the course professor, following the course index.

---

## Where we are

- **Summaries finished:** P01L01–P02L07, P02L08 (the DP notebook), P03L09a, P03L09b.
- **Notes drafted ahead of teaching:** P03L10 (`P03L10_Vector_Space_Model.md`). Its Sections 2–5 were checked line by line against MRS 6.2–6.4. Section 1 still needs the updates listed below.
- **Teaching now:** **P03L10, Section 1.1** (Information retrieval and the ad hoc task). The theory of 1.1 has been taught; its exercise is still open.
- **Next:** finish L10 step by step, then P03L11, then Parts 4–7.

---

## How we work (every lesson)

1. Show the **lesson index** with readings, and mark the current position at every step.
2. Teach **one subsection at a time**, in full, from the professor's notes and the assigned chapters, **checked against the uploaded PDFs**.
3. Give a **short exercise** after each part, check the reasoning, and move on once it's solid. (If the student asks to continue, move on; skipped exercises go into the summary's self-check.)
4. At the end of each lesson, write the **`P0xLyy` summary file**: header, learning objectives, theory, glossary, key takeaways, self-check questions with a separate answers section, and connections.
5. While teaching, **check whether the existing notes need corrections or additions**, and apply them.

### Conventions

- **File names:** `P0xLyy_Title.md` (part, lesson). Lesson 9 is split into 9a and 9b.
- **Errors in the professor's notes** are corrected **directly in the text**, with **no "correction" callouts** and no lists of errata.
- Summaries say clearly what comes from the readings and what is a **complement**.
- Worked examples and numbers are **verified** (by computation where possible) before they go into a file.
- Code longer than ~10 lines goes in a file, not in the chat.
- **Math must render on GitHub**: write inline math as `` $`...`$ `` and display math as a ` ```math ` fenced block. GitHub leaves their content untouched, so standard LaTeX (`\|`, `\{`, `\,`, `\`) works inside. No spaces right inside the delimiters. Notebooks (`.ipynb`) keep standard `$...$` math. Before delivering a file, check it for stray `$` signs.

---

## Sources

| Abbreviation | Source | Where |
|---|---|---|
| Notes | Anagnostopoulos, *Some Basic Computer-Science Concepts for Data Scientists* | Project files |
| A | Aggarwal, *Data Mining: The Textbook* | Project files |
| LRU | Leskovec, Rajaraman, Ullman, *Mining of Massive Datasets* | Project files |
| MRS | Manning, Raghavan, Schütze, *Introduction to Information Retrieval* | Project files |
| PCA | Anagnostopoulos, Schwiegelshohn, *Principal Component Analysis and Application to k-Means* | Add to Project (`notes-pca.pdf`, the complete 18-page version) |
| DPV | Dasgupta, Papadimitriou, Vazirani, *Algorithms*, Section 1.5 (universal hashing) | Add to Project (`DPV-universal-hashing.pdf`) |
| Graphs | Anagnostopoulos, *Introduction to Graph Concepts for Data Science* | Add to Project (`notes-graphs.pdf`) |
| R | Roughgarden, *Algorithms Illuminated, Part 2*: Ch. 8.1.2–8.4 (graph search), Ch. 9 and 10.4 (Dijkstra) | Add to Project (`R-bfs_dfs.pdf`, `R-dijkstra.pdf`) |
| R3, CLRS, MML | Roughgarden Part 3; Cormen et al.; Deisenroth et al. | Not uploaded (supplementary only) |

The full lesson-by-lesson index with references is in `README.md`; the checklist version with progress is in `AMDM_Course_Index.md`.

---

## Open work on P03L10, Section 1

MRS Chapter 1 was read and compared with Section 1 of the L10 notes. The notes are correct but **thinner than MRS**. When Section 1 is finished, update the notes with:

1. **The definition of IR**; structured versus unstructured versus semistructured data; IR also covers clustering and classification; the three scales (Web, enterprise and domain-specific, personal).
2. **The ad hoc retrieval task**: information need versus query versus relevance (MRS's *pipeline leaks* / *pipeline rupture* example); effectiveness via precision and recall.
3. **Grepping and why we index**: MRS's three reasons (speed on large collections, flexible matching such as NEAR, ranked retrieval); the complexity argument (grep reads the whole collection per query, the index reads only postings).
4. **The scale example**: N = 1,000,000 documents × 1,000 words × 6 bytes ≈ 6 GB, M = 500,000 terms.
5. **The Shakespeare example** with incidence vectors: Brutus AND Caesar AND NOT Calpurnia = 110100 AND 110111 AND 101111 = 100100 (*Antony and Cleopatra*, *Hamlet*); the Boolean model views a document as a set of words.
6. **MRS 1.4 in detail**: Boolean systems were the main option for about three decades, until the early 1990s; extended Boolean models with **proximity operators**; **Westlaw** (started 1975; Boolean "Terms and Connectors" still the default in 2005; ranked "Natural Language" added 1992; operators /s, /p, /k, !, quotes; queries average about ten words); professionals value **control and transparency**; Turtle (1994) found free text queries beat librarians' Boolean queries; **AND gives high precision and low recall, OR the reverse**, with no satisfactory middle ground; MRS's four needs beyond Boolean (tolerant dictionary, phrases and proximity, term frequency, ranking).
7. **Remove** the claim that Boolean retrieval is used in "library catalogs": it isn't in MRS.

---

## Other open items

- Lab 3 topic (not listed in the syllabus)
- "Notes 7.5" reference for Lesson 13 (doesn't exist in the current notes)
- Reading for minimum spanning trees (Lesson 23): none assigned yet
- README and course index don't yet show that the P03L10 notes exist (update when L10 is finished)

---

## The open exercise (P03L10, 1.1)

1. What's the difference between **structured** and **unstructured** data? Give an example of each.
2. Explain the difference between an **information need**, a **query**, and **relevance**, using your own example.
3. Why might a system that only matches words miss relevant documents?
4. Give MRS's three reasons for indexing a collection instead of grepping it.
5. Why does an inverted index make each query cheaper than grepping? Answer in terms of what each query has to read.
