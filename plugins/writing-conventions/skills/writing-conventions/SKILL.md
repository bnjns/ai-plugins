---
name: writing-conventions
description: "Writing conventions that keep prose free of AI-writing tells so it reads as if a person wrote it. Use when writing, editing, or reviewing anything another person will read: docs, READMEs, UI and product copy, PR descriptions, commit messages, code comments, emails, chat messages and texts. Not for files written for agents (AGENTS.md, CLAUDE.md, skills, rules, commands, agent definitions). Read before drafting."
license: MIT
---

# Writing conventions

Rules use **MUST** (never bypass) and **SHOULD** (deviate only with justification).

These rules apply to anything another person will read. Files written for agents are out of scope: `AGENTS.md`, `CLAUDE.md`, and the skills, rules, commands and agent definitions in `.agents/`, `.claude/`, `.cursor/` or a plugin. The rules are based on the prose signs listed in Wikipedia's [Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing) guide.

The signs are symptoms. Model-written text drifts toward generic, positive and statistically common statements, and the tells come from that drift. Swapping a flagged word for a synonym leaves the drift in place. The fix is to say something specific: what happened, what it does, what the reader should do.

Also follow the nearest `AGENTS.md` and any style guide the repo or the user already has. Leave anything a prose linter can check (e.g. Vale, markdownlint) to the repo's own config.

## How to write

1. Draft the plain version first: the facts, in the order the reader needs them.
2. Check the draft against every rule below before saving or sending it.
3. Fix each hit by rewriting the sentence around the fact it was avoiding. Do not swap in a synonym.
4. Re-read it as the recipient. If a sentence would sound odd said out loud to a colleague, rewrite it.

## Content

### MUST: No inflated significance

Do not tell the reader something matters; show what it does. Watch for: "is a testament to", "is a reminder of", "plays a crucial/pivotal/vital/significant/key role", "a pivotal/significant moment", "underscores/highlights the importance of", "reflects broader trends", "enduring/lasting legacy", "setting the stage for", "marks a shift", "a key turning point", "evolving landscape", "focal point", "indelible mark", "deeply rooted", "forms part of the wider", "the distinction matters because", "has shaped the conversation around".

```text
Bad:  The new cache layer is a testament to our commitment to performance.
Good: The new cache layer cuts p95 latency on the search endpoint from 900 ms to 120 ms.
```

### MUST: No tacked-on "-ing" analysis

Do not end a sentence with a participle clause that adds vague significance: ", highlighting ...", ", underscoring ...", ", emphasizing ...", ", ensuring ...", ", reflecting ...", ", symbolizing ...", ", contributing to ...", ", fostering ...", ", enhancing ...", ", marking the ...", ", shaping the ...". Also avoid "valuable insights" and "resonates with". If the consequence is real, state it as its own sentence with the evidence.

### MUST: No vague attribution

Do not write "experts say", "observers have noted", "industry reports suggest", "some critics argue" or "several sources" unless you name them. Do not present one source's view as widely held.

### MUST: No formulaic challenges or outlook

Do not close with "Despite these challenges, ...", a "Challenges" section that ends on a vague positive note, or a "Future outlook" paragraph. Mention a problem where it is relevant, with specifics.

### MUST: No summary that repeats the text

Do not end with "In summary", "In conclusion", "Overall," or a paragraph that restates what the reader just read.

### SHOULD: State relationships directly

Prefer the actual relationship over "associated with", "in association with", "in connection with" or "connected to". "Owned by", "replaced", "depends on" and "was written for" say more.

### SHOULD: No promotional tone

Avoid press-release and travel-guide words: "rich", "profound", "nestled", "in the heart of", "natural beauty", "groundbreaking", "renowned", "diverse array", "commitment to", "exemplifies".

### SHOULD: Don't pad with sources, coverage or presence

Describe the thing itself, not how much it has been covered, cited, listed or talked about ("featured in", "widely covered by", "a strong online presence").

## Vocabulary

### MUST: No clusters of AI vocabulary

These words are overused in model-written text. One or two can be coincidence. Three or more in the same paragraph, or in a short message, is a cluster. Literal uses don't count (an `_underscore` in code, a physical landscape).

additionally (opening a sentence), align with, bolster, crucial, cultivate, deep dive, delve, emphasize, encompassing, enduring, enhance, foster, garner, highlight (as a verb), interplay, intricate, intricacies, landscape (abstract), leverage, meticulous, meticulously, multifaceted, pivotal, robust, showcase, tapestry (abstract), testament, underscore (as a verb), valuable, vibrant.

Newer models also lean on these, which count towards a cluster too: dependable, echoed, prioritize, quietly, steady, universally.

This list counts single words. The phrases in the other rules (e.g. "plays a crucial role", ", highlighting ...") are hits on their own, whatever the count.

### SHOULD: Use "is" and "has"

Do not avoid the plain copula. Write "is" instead of "serves as", "stands as", "functions as", "operates as", "acts as", "represents" or "marks" when the verb only stands in for "is" ("each row represents a user" is fine). Write "has" instead of "boasts", "features", "offers" or "maintains" when the verb only stands in for "has" ("the team maintains the package" is fine).

### SHOULD: Use plain verbs

"Use" not "utilize", "wrote" not "authored", "moved" not "relocated", "tried" not "attempted".

## Sentence patterns

### SHOULD: No negative parallelisms

Do not frame a point as a correction of something nobody said: "It's not X, it's Y", "not just X, but Y", "not only X but also Y", "no X, no W, just Y", "Y rather than X" used for emphasis. State Y.

```text
Bad:  This isn't just a refactor, it's a new foundation for the billing service.
Good: This refactor moves invoice generation out of the request path, so the billing service can retry it.
```

### SHOULD: No reflexive rule of three

Do not group adjectives or phrases in threes to sound thorough ("fast, reliable, and scalable"). Use the number of items you actually have.

### SHOULD: "Such as" means examples

Do not write "such as" before a list that names every item. Drop it, or say "these" or "both".

### SHOULD: Call a thing by the same name

Do not rotate synonyms for the same subject ("the service", "the platform", "the solution", "the tool"). Repetition is clearer.

### SHOULD: Avoid em dashes for emphasis

In text no linter checks, and unless the document already uses them, do not use em dashes (—) for punchy asides or emphasis. Use the punctuation the sentence needs: a colon, brackets, a semicolon or a full stop. In longer text, using only commas and full stops is a tell too.

## Assistant residue

### MUST: No chatbot phrasing

Do not open with reflexive assistant replies ("Certainly!", "Of course!", "You're absolutely right") or close by offering more help nobody asked for ("I hope this helps", "Is there anything else ...", "Let me know if you'd like a more detailed breakdown"), or by telling the reader to check your work ("Be sure to verify ... before publishing").

In docs, UI copy, PRs, commits and comments, also remove conversational framing and offers such as "Here's a ...", "Feel free to ...", "Would you like me to ..." and "Let me know if you have any questions". In emails and chat these are normal when they mean something: a real question, a genuine offer ("Would you like me to send the slides?") or a pointer to an attachment is fine.

### MUST: No hedging disclaimers

Do not write "It's important to note that", "While specific details are limited", "based on available information", "in the provided/available sources", "in the search results", "not widely available/documented/disclosed", "does not by itself establish" or "should be treated as X rather than Y" as framing. If something is uncertain, check it. If it is still uncertain, say exactly what is unknown.

### MUST: No placeholders or AI self-reference

Before sending, remove template residue: `[Your Name]`, `[Company]`, `20XX-XX-XX`, `INSERT_URL_HERE`, `example.com/...` and similar, unless the placeholder is the point. Never write in the voice of an AI ("as an AI language model", "as a large language model", "as of my last knowledge update") or leave in a model's refusal ("I'm sorry, but I can't ...", "I cannot ..., but I can ..."). Attribution trailers (e.g. `Co-Authored-By`) and disclosures a project requires are fine.

## Formatting

### MUST: Format for where it will be read

Use Markdown only where it renders. Plain-text emails, texts and chat tools that don't render Markdown get plain text: no `**bold**`, `#` headings or `---` dividers.

### SHOULD: Match the medium's length and structure

Short messages are prose: no headings and no bullet lists for two or three points. Docs get structure when the reader will scan or come back to it.

### SHOULD: Sentence case headings

"Configure the cache", not "Configure The Cache". Avoid stock outline headings that pair abstract labels, such as "Awards and recognition" or "Challenges and legacy".

### SHOULD: Bold sparingly

Do not bold phrases throughout prose. Avoid lists where every item is a bold label followed by a colon unless it is reference material.

### SHOULD: No decorative emoji

Do not start headings or list items with emoji unless the medium or the user's own style already does.

### SHOULD: Straight quotes

In text no linter checks (PR descriptions, commit messages, emails, chat), use straight quotes and apostrophes (`"`, `'`) unless the publishing tool typesets them.

## Commit messages, PRs and change notes

### MUST: Describe the change, not the process

Say what changed and why. Do not report what you preserved, retained or avoided, or that you "ensured", "refined", "streamlined" or "improved clarity and flow". Saying something stays the same is fine when the reader needs it (e.g. "the old flag is kept as an alias for one release"). Do not claim compliance in general terms ("to follow best practices"). Name the specific rule if one applies.

## Don't over-correct

These are not signs on their own, and rewriting to avoid them makes copy worse:

- correct grammar and spelling;
- a formal or technical register;
- a single transition word ("however", "so", "also");
- a single word from the vocabulary list, or one used in its literal sense;
- a list or a heading where the content is a list or needs a heading.
