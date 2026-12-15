---
tags:
  - meta/how-to
created: 2026-12-10
---

# How to make notes

How the AI writes my course notes, what I give it, and how I review them so I still remember after 1–2 months. The reasons and sources are in [[#Why it is built this way]].

## Quick start (for me)

1. Open Claude Code in this vault and send:

   ```text
   Make the note for:
   Course: <e.g. IBM - Introduction to Software Engineering (Coursera)>
   Module <n>
   Follow "How to make notes.md".
   ```

   The AI gets the module and video titles itself from the course's public Coursera page.

2. Read the finished note once in Obsidian's reading view.
3. Once a week, for 1 hour: [[#Weekly review (me, 1 hour)]].

> [!danger] Never in the public repo
> Coursera transcripts, slide text or screenshots, quiz or exam questions and answers, lab solutions. Keep transcripts in `_private/`, which git ignores.
> Coursera's terms forbid reproducing their content, and forbid "text or data mining" of it without their consent. Whether giving a transcript to an AI counts as text mining is not defined, so the safe input is the video titles plus my own rough understanding.

---

## Why it is built this way

| Choice | Why | Evidence |
|---|---|---|
| The AI writes the note, with exact standard definitions | I understand things but lack the standard words; the note gives them to me | My own stated need |
| Every note ends with recall cards | Rereading is rated low utility; practice testing and spaced practice are the only two techniques rated high | Dunlosky et al. 2013 |
| I say the answer before I reveal it | Recalling beat restudying at 2 days and 1 week, even though restudying felt more confident | Roediger & Karpicke 2006 |
| Review once a week | For a 1–2 month target the best gap works out to roughly 3–12 days (my interpolation of the paper's numbers) | Cepeda et al. 2008 |
| The optional "My understanding" input | Producing an answer beats reading it, by about 0.4 SD (mostly word-level studies) | Bertsch et al. 2007 |
| The AI never answers cards for me | Students who used GPT-4 for answers scored 17% lower once it was taken away | Bastani et al. 2025 |
| A diagram in every note | Concept maps help retention. Building one (0.82) beats studying one (0.37); in US and Canadian studies the gap is smaller (0.47 vs 0.37) | Nesbit & Adesope 2006 |
| Each colour has one fixed meaning; "Did you know?" stays on topic | Cues that point at the key information are said to help, and interesting but off-topic details to hurt | Schneider et al. 2018; Sundararajan & Adesope 2020. **Not verified:** I could not open either abstract |

What this costs: reading the AI's note instead of writing it loses part of the "produce it yourself" benefit. The weekly cards are the part that makes the standard wording stick. Without them, these notes are just rereading.

---

## Rules for the AI

1. **Standard definitions are quoted, never invented.** Open the source in this session, copy the definition word for word, and link it. Use the first source that fits:

   | Topic | Source |
   |---|---|
   | Web: HTML, CSS, JavaScript, HTTP, browser APIs | MDN Web Docs (developer.mozilla.org) |
   | Cybersecurity | NIST CSRC Glossary (csrc.nist.gov/glossary) |
   | Software engineering | ISO/IEC/IEEE 24765 vocabulary (SEVOCAB), else SWEBOK |
   | Networking and protocols | The RFC (rfc-editor.org) |
   | A specific tool, library or framework | Its official documentation |
   | Anything else | A recognised standard or textbook. Wikipedia only as a last resort, marked "(Wikipedia)" |

   If no source has a definition, write the AI's own wording and mark it `(no standard source found; AI wording)`. Never format AI wording as a quote.
2. **Match the course without copying it.** Get the module title and its video titles from the course's public page (`https://www.coursera.org/learn/<course-slug>`; `agent-browser read <url>` works without a login), then work from those titles. Read a file in `_private/` only when I point to it, use it only to see which topics the module covers and what the course calls them, and never copy its sentences.
3. **No invented facts, numbers, dates or "real" examples.** If something is uncertain, put it in a `> [!question] Unverified` callout.
4. **Keep my conventions:** the front matter fields (`tags`, `aliases`, `source`, `module`, `created`), `# Title`, a one-line summary, **Next:** links, and `[[wikilinks]]` between notes. Copy them from the other notes in the same course folder.
5. **Never delete `<!--SR:...-->` comments** in `Recall cards.md`. They hold the review schedule.
6. **Don't commit or push** unless I ask. When I do, stage only the note, the cards file and any new images, never `git add -A`.

## Where files go

| What | Path |
|---|---|
| Note (one per Coursera module, named after the module, always `.md`) | `<Certificate>/<Course>/<Module title>.md` |
| Recall cards (one file per course) | `<Certificate>/<Course>/Recall cards.md` |
| Images | `attachments/` |
| Transcripts and other private material | `_private/` (git-ignored) |

## Note structure

Use this skeleton. Repeat the concept block for each concept in the module. Leave out any callout that adds nothing; see [[#Colour legend]].

````markdown
---
tags:
  - <topic>
  - course/<course-tag>
aliases:
  - <other name for the module>
source: "<Provider> - <Course> (Coursera), Module <n>"
module: <n>
created: <YYYY-MM-DD>
---

# <Module title>

<One line: what this module covers.>

**Next:** [[<next module>]]

> [!abstract] At a glance
> - <3–5 bullets: the whole module in one look>

```mermaid
flowchart LR
  %% overview: how this module's concepts connect
```

## <Concept>

> [!note] Standard definition
> "<exact quote>" ([<Source name>](<url>))

> [!success] In simple words
> <one or two plain sentences>

<diagram, if the concept has a flow, sequence, structure or life cycle>

> [!example] Example
> <a concrete case or a short code sample>

> [!question] Did you know?
> <one interesting point about this concept>

> [!warning] Common mistake
> <what people confuse, and the fix>

## Compare
<only if the module contrasts things: a table of X vs Y>

## My words → standard words
| What I said | Standard way to say it | What changed |
|---|---|---|

## Sources
- <every link used in this note>
````

## Colour legend

Each callout type always does the same job, so the colour tells me what I'm reading before I read it.

| Callout | Colour (Obsidian default theme) | Use for | How often |
|---|---|---|---|
| `[!abstract]` | cyan | At a glance | Once, at the top |
| `[!note]` | blue | Standard definition (exact quote + source) | Every concept |
| `[!success]` | green | In simple words | Only when the standard definition uses words a beginner wouldn't know |
| `[!example]` | purple | Example: code or a real case | When there is a concrete case |
| `[!question]` | yellow | Did you know? It must be about this concept, not trivia | At most one per concept |
| `[!warning]` | orange | Common mistake or confusion | When there is a known trap |
| `[!danger]` | red | Security risk or "never do this" | Only when true |
| `[!quote]-` (folded) | grey | **⏭ Outdated, skip:** what the course material says that is no longer true or no longer used, with the date and source of the change | Only when verified against an official source |
| `[!tip]` | cyan | **✅ Use today instead:** the current replacement or a better alternative | Right after each Outdated box, or alone for a "better alternative" |

**Outdated content.** Course material can be years old. Mark a claim, tool or code as outdated only after checking an official source (release notes, docs, a company announcement), and put that link and the date in the box. Fold the box (`[!quote]-`) so it stays out of the way, then follow it with the `[!tip]` replacement. Inside tables, mark an outdated row as `~~old item~~ ⏭ outdated → <replacement>`.

> [!warning] Two limits
> - The colours are Obsidian's defaults as far as I know; its callout docs page didn't load when I checked. Verify them in the vault.
> - GitHub colours only `NOTE`, `TIP`, `IMPORTANT`, `WARNING` and `CAUTION`. The other types show as plain quotes on GitHub, which is fine because I read the notes in Obsidian.

## Diagrams

- **At least one per note:** an overview of how the module's concepts connect. Add one per concept that has a flow, sequence, structure or life cycle.
- **Mermaid only:** it renders in Obsidian and on GitHub. Pick the type by job:

  | Job | Mermaid type |
  |---|---|
  | A process, or how things relate | `flowchart LR` |
  | Who talks to whom, in order (browser ↔ server) | `sequenceDiagram` |
  | States and life cycles | `stateDiagram-v2` |
  | Structure or data | `classDiagram`, `erDiagram` |
  | History | `timeline` (check it renders in Obsidian preview) |
  | A module overview | `mindmap` (check it renders in Obsidian preview) |

- **Readable:** at most about 12 nodes, labels of 5 words or fewer.
- **Coloured with the legend's meanings:**

  ```text
  classDef key  fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok   fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef warn fill:#ffedd5,stroke:#ea580c,color:#7c2d12
  classDef risk fill:#fee2e2,stroke:#dc2626,color:#7f1d1d
  ```

  Attach a class to a node with `A[Label]:::key`.
- **Validated before finishing.** Run:

  ```bash
  PUPPETEER_EXECUTABLE_PATH=/usr/bin/brave mmdc -i "<path to note>.md" -o "$(mktemp -d)/check.md"
  ```

  It exits with an error on any broken diagram. `mmdc` is installed globally; it draws with the system's Brave browser because puppeteer's own Chrome download is blocked.
- **Real images**, only when a picture shows what a diagram can't (a UI screenshot, a real device). Use my own screenshots, or Wikimedia Commons with the licence and author written under the image. Save them in `attachments/` and embed with `![[name.png]]`. Never use Coursera slides or video frames.

## Writing style

- Standard definition first, then the simple version below it.
- Short sentences, one idea per bullet, **bold** for a key term the first time it appears.
- Spell out every acronym the first time: "DNS (Domain Name System)".
- Use tables for anything compared side by side.
- No filler, and no trivia that isn't about the concept.

## My words → standard words

If I gave "My understanding", fill this table with my own phrases and the standard way to say each one. If something I understood is wrong, say so plainly in a `[!warning]` callout under the concept. If I gave nothing, leave the section out.

## Recall cards

These go in `<Course>/Recall cards.md`. Create the file the first time with:

````markdown
---
tags:
  - meta/cards
---

# Recall cards: <Course>

#flashcards/<course-tag>
````

For each new note, append a heading `## [[<Module title>]]` followed by 5–15 cards, one per line:

| Card | Format |
|---|---|
| Definition (one for every standard definition) | `Define <term>::<exact standard definition>` |
| Concept | `Why does <X> <do Y>?::<1–2 sentence answer taken from the note>` |
| Difference | `<X> vs <Y>?::<one line>` |

- Take every answer from the note. Never use Coursera quiz questions.
- Keep each answer to 2 sentences or fewer; split a long definition into two cards.
- Don't use `::` or `==` anywhere else in the cards file. The review plugin reads them as card markers.

## Finish checklist (AI)

- [ ] Every standard definition is an exact quote with a link opened this session, or marked as AI wording
- [ ] No transcript, slide or quiz text anywhere in the note
- [ ] Every Mermaid diagram passes `mmdc`
- [ ] 5–15 cards appended to `Recall cards.md`
- [ ] Front matter and **Next:** links match the other notes in the course
- [ ] Told me which files changed and what is marked unverified

## Weekly review (me, 1 hour)

1. **One-time setup:** Settings → Community plugins → turn them on → Browse → "Spaced Repetition" by Stephen Mwangi → Install → Enable. Keep the default scheduler. FSRS is newer, but it is off by default and its developer warns it may still have bugs.
2. **Each week:** press Ctrl+P, search "Review flashcards", and run it.
3. **For each card, say the full standard definition out loud before revealing the answer.** Then rate it:
   - **Hard:** I had the idea but not the standard words.
   - **Good:** I said it in the standard words.
   - **Easy:** instant.
4. **Missed one?** Open its note, read the definition and the simple version, then say it once more.
5. **Last 10–15 minutes:** open a note from 3–6 weeks ago, read only the headings, explain each one out loud, then check.
6. **Over 1 hour two weeks running?** Stop adding new cards until the review fits again. The Anki manual gives the same advice for a backlog.

## Example (format only)

> [!note] Standard definition
> "HTML (HyperText Markup Language) is a descriptive language that specifies webpage structure." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/HTML))

> [!success] In simple words
> HTML is the text that tells the browser what is on a page: headings, paragraphs, links and images.

```mermaid
flowchart LR
  H[HTML: structure]:::key --> P((Web page))
  C[CSS: style] --> P
  J[JavaScript: behaviour] --> P
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
```

Its card in `Recall cards.md`:

```text
Define HTML::HTML (HyperText Markup Language) is a descriptive language that specifies webpage structure.
```

## Sources

- Dunlosky et al. (2013), *Improving Students' Learning With Effective Learning Techniques*: [PubMed 26173288](https://pubmed.ncbi.nlm.nih.gov/26173288/)
- Roediger & Karpicke (2006), *Test-enhanced learning*: [PubMed 16507066](https://pubmed.ncbi.nlm.nih.gov/16507066/)
- Cepeda et al. (2008), *Spacing effects in learning*: [PubMed 19076480](https://pubmed.ncbi.nlm.nih.gov/19076480/)
- Bertsch et al. (2007), *The generation effect: a meta-analytic review*: [PubMed 17645161](https://pubmed.ncbi.nlm.nih.gov/17645161/)
- Karpicke & Blunt (2011), *Retrieval practice produces more learning than elaborative studying with concept mapping*: [PubMed 21252317](https://pubmed.ncbi.nlm.nih.gov/21252317/)
- Nesbit & Adesope (2006), *Learning with concept and knowledge maps: a meta-analysis*: [PDF](https://www.sfu.ca/~jcnesbit/articles/NesbitAdesope2006.pdf)
- Bastani et al. (2025), *Generative AI without guardrails can harm learning*: [PNAS](https://doi.org/10.1073/pnas.2422633122)
- Schneider et al. (2018), signaling meta-analysis: [DOI](https://doi.org/10.1016/j.edurev.2017.11.001) (abstract not verified)
- Sundararajan & Adesope (2020), seductive details meta-analysis: [DOI](https://doi.org/10.1007/s10648-020-09522-4) (abstract not verified)
- Coursera [Honor Code](https://www.coursera.support/s/article/209818863-Coursera-Honor-Code) and [Terms of Use](https://www.coursera.org/about/terms)
- GitHub: [creating diagrams](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams) and [alerts](https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax)
- [Obsidian Spaced Repetition plugin](https://github.com/st3v3nmw/obsidian-spaced-repetition) and the [Anki manual on deck options](https://docs.ankiweb.net/deck-options.html)
