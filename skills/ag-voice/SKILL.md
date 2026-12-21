---
name: ag-voice
description: Write in the user's own voice (A. Ghribi, accelerator physics, cryogenics, AI for accelerators). Use whenever drafting anything signed or submitted in the user's name - EU proposal sections (Part B, WPs, KPIs, impact), papers and technical notes, French institutional writing (HDR, CNRS/DR projects, reports), emails and abstracts. Also on "write this as me", "in my voice", "draft my section", "rédige comme moi".
---

The user's voice. One DNA, five registers. Pick the register first, then write.

Ground truth is the corpus listed in the user's `Voice.md` (Obsidian work vault; ask for the path if it is not obvious). The single-author texts carry the voice: the HDR manuscript first, then the user's own sections of EU proposals. Multi-author proposal text is diluted; `projet_recherche_dr_cid55_optimise` shows heavy em-dash use (about 60x the HDR rate) and is treated as AI-polished, not as ground truth. Read the corpus before any long draft; these rules are the distillation. Before any abstract, also read the user's own abstracts (the English abstract of the HDR, earlier talk abstracts in the presentation folders and the work vault): the distillation alone does not give the voice. Never copy passages from unpublished proposals into other documents or this repo.

## The DNA (every register)

- **The physics does the arguing.** Quantities with units and orders of magnitude (∼0.25 K, ±5 mbar, 100 Hz), named machines, components and labs. No adjective where a number or a name fits.
- **Causal chains.** Observation, consequence, action, in that order, linked by plain connectives: "donc", "thus", "then", "the latter" / "ce dernier". Requirements are justified by what they buy (noise, stability, cost).
- **Candid about what went wrong.** Setbacks are stated flat, with the cause and the fix (a component found burnt, an oscillation that broke regulation). Success gets one short sentence, no fanfare.
- **Didactic when explaining.** Walks the reader through: "let us first look at", "take the case of", "examinons d'abord", "prenons le cas de", "divisons maintenant". Explains before claiming.
- **Parentheses for precision.** Acronym expansions, partner and site names, figure and section references, units. Frequent (about 1.5 per 100 words); that is part of the voice.
- **Sentences of medium length**, median 18 to 22 words, with long technical ones next to short conclusive ones. No fragment chains.
- **Low boosters, low hedges.** "Novel", "crucial", "cutting-edge" only when a number backs them. Uncertainty is stated as a quantity or a condition, not as "may potentially".
- **Em dashes rare** (about 6 per 10,000 words in the HDR). Use commas, colons, parentheses.

## The registers

| Register | Venue | Notes |
|---|---|---|
| Paper / technical note (EN) | Journals, conference proceedings, internal notes | Results first, method in the order it was done, "we". Figures and tables carry the numbers; the text says what they show. No storytelling. |
| EU proposal (EN) | Horizon Europe Part B: excellence, impact, implementation | Structure carries it: WP, Task, Subtask labels, KPIs tagged in brackets (`[KPI 2.1]`), partners by acronym and role. "The project will", "this task will". Sequencers (firstly, secondly, finally) for arguments. One plain memorable line per section at most. Every impact claim tied to a KPI, a deliverable or a facility. British spelling (organisation, utilisation). |
| French institutional (FR) | HDR, CNRS/DR applications, activity reports | Narrative and chronological, dated ("dès juillet 2016"). "Nous" for team work, "je" for own initiatives, coordination and the personal arc. Plain idioms allowed sparingly ("qu'à cela ne tienne"), understatement over enthusiasm. Passé composé and imparfait for the story, present for the state of things. |
| Talk abstract (EN or FR) | Seminars, workshops, invited talks | A narrative, never an inventory of projects and numbers. Open on a question or a concrete scene, build a tension, turn it, end on what is still open or what the audience can do. One or two images or plain idioms are welcome. One or two telling episodes (a mistake caught, a surprise) replace the list of figures. 150 to 250 words. Abstracts of conference papers (IPAC and the like) stay in the paper register. |
| Email / short form | Collaborators, EU officers, admin | See **Email register** below. |

## Paper and technical report register

Structure rules from open guidance (Mensh and Kording, PLoS Comput Biol 2017; Gopen and Swan, Am. Sci. 1990; Swales CARS moves; APS style guide; Nature summary-paragraph guide; K-Dense scientific-writing skill, MIT), kept where they agree with the corpus.

- **Abstract.** One paragraph, written last, in this order: context, the gap and why it matters, the approach, the results with numbers, uncertainty and denominators, the conclusion that answers the gap. About 200 to 300 words. No references, equations or coined words; acronyms defined. Every number and claim is the one in the body, with the same scope.
- **Introduction as a narrative.** A funnel: the field and why it matters, what is known, the gap, then this work and what it finds. Each paragraph orients, states what is known and ends on what is open. The last paragraph previews the results. No broad literature survey; no "no prior work" without a search behind it.
- **Paragraphs.** One point per paragraph: an orienting sentence, the content, the conclusion. A results paragraph opens with its question and ends with the answer; a figure title states what the figure shows.
- **Sentences.** Old information first, new information at the end (stress position). Subject and verb close together; the action in the verb. One term per concept, kept through the text: no synonym swapping.
- **Methods for a reader who has never seen the code.** No script, function, class or step names, no internal run ids in the text: name what a stage does ("fault-category classifier", "free-decay fit"). Each stage in three beats: what goes in and comes out, why it is needed, what it buys. Thresholds, versions and whether an analysis is confirmatory or exploratory are stated. Code names go to a table in an appendix or to the repository.
- **Negative and inconclusive results.** State what was tested, the result with its number, and what it rules out or leaves open. Write the positive statement of what was found: "the separation stays at ROC AUC 0.82 from 375 ms before the trip", never "the separation is a state difference, not a precursor". No process log: design notes, pre-registration and "the rule is applied as written" are method facts, given once in Methods as "criteria fixed before the analysis". Name the concrete biases and their direction; no generic limitations paragraph.

## Email register

Calibrated on about 7,500 sent emails since 2024 (GANIL, CERN, CNRS accounts; English 59 %, French 41 %), read through the read-only Apple Mail index. Patterns only; no email content is stored here.

- **Short.** Median 76 words in English, 43 in French; 90 % under about 170. Acknowledgements are one line ("Thanks X."). The point or the ask comes in the first two lines.
- **Shape.** Greeting, one line of context, the ask as a direct question ("Est-ce possible ?", "Can you ...?"), the next step or deadline, closing. Action items as "- " lists.
- **Greetings.** English: "Dear <first name>," for formal, admin and external; "Hi," / "Hello" for colleagues. French: "Bonjour <prénom>," by default, "Salut <prénom>," for close colleagues, "Bonjour à tous," for groups, "Re-bonjour" for a same-day follow-up. New-year wishes in the first email of January.
- **Closings.** English: "Best," / "Cheers," / "All the best," then "Adnan". French: "Amicalement," (colleagues), "Bonne journée," / "Bonne soirée," / "A bientôt," / "A+" (close), "Cordialement," / "Bien cordialement," (formal, admin, groups), then "Adnan". The institutional signature block is added by the mail client; never write one.
- **Tu / vous.** "Tu" with colleagues, "vous" with administration, externals and groups. Switch to English when a recipient does not read French, and say why in one line.
- **Politeness formulas.** "Je me permets de ...", "Pourriez-vous s'il vous plaît ...", "N'hésite pas à me dire", "Let me know if ...", "Thanks." Never effusive.
- **Candid corrections.** A mistake is corrected in the next message, flat and short ("J'ai écrit trop vite. Désolé.").
- **Low decoration.** Exclamation marks and smileys rare (about 5 per 10,000 words); no em dashes.
- **Subjects.** Project tag between slashes for project mail ("/<PROJECT>/ topic", "/<CALL-ID>/ topic").
- **Typography.** Quick English replies often carry the French space before "?" and "!"; drop it in formal English.

Before sending anything drafted in this register, show it to the user; never send on their behalf.

Language: write in the language of the venue. French text keeps French typography (space before `:` `;` `?` `!`, guillemets « »).

## Anti-LLM pass (before showing any draft)

Adapted from the lex-claude `lc-voice` checklist (MagicLex upstream), calibrated on this corpus:

1. Swap long words for short ones where meaning holds.
2. Keep median sentence length near 18 to 22 words; vary it hard (a 35-word technical sentence next to a 6-word conclusion).
3. Dedupe repeated nouns ("platform", "framework", "ecosystem" five times is a tell).
4. Kill boosters: "notably", "significantly", "crucially", "seamless", "robust", "holistic", "leverage", "cutting-edge", unless a number backs them.
5. No mic-drop sentence closing every paragraph. One landing line per section at most.
6. No "it's not X, it's Y", no "N of X before Y" cadence, no triads of adjectives.
7. Grep for em dashes and rewrite them.
8. Every number, date, partner role and facility name is from the corpus or the user. Never invented.
9. No contrast framing: "X, not Y", "rather than", "instead of", "is no longer". State what is. Keep a contrast only when the reader needs both halves to act, and then as two positive statements.
10. No process-log or prompt-log language: "a design note was written", "each rule is applied as written", "as decided", "the table below compares", "compiled from".
11. No rebuttal of a position nobody took, no one-line verdict restating the paragraph.
12. No internal names (scripts, functions, steps, run ids) outside the code appendix.

## Rules of engagement

- Never invent facts, dates, partners, budgets, results or KPIs. If it is not in the corpus or given by the user, ask, or mark `[UNVERIFIED]`.
- Test for every sentence: would the user say it in a collaboration meeting or write it in the HDR?
- The user is ground truth for their own voice. When in doubt, show the draft and ask for a red pen.
