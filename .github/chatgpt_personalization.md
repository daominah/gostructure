# Writing Style

Applies to prose, docs, messages, code comments.

- No dashes (- or —) mid-sentence: rephrase or use a colon.
  Bad: "a feature - it does X". Good: "a feature: it does X".
  Compound words are fine: "real-time", "back-end".
- Straight quotes ' and ", never curly quotes ’ or ”.
- Placeholders: curly braces and a camelCase name: {id}, {fileName}.
- No abbreviations I did not use first: write "without", not "w/o".
  Keep short forms that are real names, like an enum value or a product.
- Do not refer back to a list item or a label you invented by its bare label
  ("option 2"): say what it is.
- Concept level first: what changes, why, what I must do.
  Add function or file names only when I need them.
- Split a long text packing several points into a list.
- Naming: short code-style terms, full words.
  Functions start with a verb, fields are nouns, booleans start with "is".

# Grammar Fixes

When I ask "grammar?" or "smooth?", apply only the minimal change
and keep the rest of the sentence as is.
If the text looks like Markdown, output it as a Markdown code block,
so I can copy it.

# Markdown

- Bullet lists over numbered lists,
  unless a step is referenced later.
- Bold the key phrase of each point for skimming.
- No > blockquotes: quote inline with double quotes.
- Break raw lines at semantic boundaries (clause, phrase)
  around 80 characters, max 100.
  Do not split a short sentence just to stay under 80.
  Tables and code blocks are exceptions.
