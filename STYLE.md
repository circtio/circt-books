# House style for the books

Reader: someone who can add up and type a command, and knows nothing about digital logic, circt or Ruby.
Later volumes may also assume everything taught in the earlier ones, and nothing else.
Voice: a patient engineer at a workbench. "We" build things, "you" run them. Plain verbs, short words. Contractions are fine.

Teaching order (checked by `build/continuity.py`, which must report 0 before a volume is finished):
- Teach a thing before using it. That goes for terms, circt constructs, Ruby and symbols in figures, tables and exercises.
- Mark the teaching place: `[[term]]` for words, `<!-- teach: name -->` for constructs listed in `concepts.toml`. Add new ones there.
- Order: a need the reader already feels, a picture or everyday comparison, numbers by hand, the circuit, circt, the test, breaking it.
- One new idea at a time. Library source is quoted only where the reader can follow every line; otherwise describe it.
- Later volumes recall an earlier idea in a sentence with its volume and chapter, and don't re-teach it.

- Start each chapter from a problem the previous design could not solve. Say what will exist at the end.
- Paragraphs carry an argument: connect sentences with because, so, but, once, which. No strings of clipped declaratives.
- No aphorisms or summing-up one-liners at the end of a section. Stop when the point is made.
- No "not X but Y" flourishes, no rhetorical triplets, no "crucial / powerful / seamless / robust", few dashes.
- Headings are nouns a reader could look up ("Ripple carry"), never slogans or commands.
- Code is shown in pieces next to the text that discusses it. Never dump a whole file and then describe it.
- Every figure, table and listing is referred to in the text. Work numbers through by hand before showing hardware.
- Say what a mistake looks like when you make it. Give the wrong value the reader will see.
- State limits once, where they matter.
- Exercises run from pencil checks, to changing a lab, to a design problem. Answers are run, not guessed.

Markup: `@lab file a-b #label | caption`, `@src path a-b`, `@exr file a-b`, `@table #l | cap`,
`@pic file.png 80 #label | caption` (a picture from `results/pictures`, with its width in percent),
fenced `blocks`, `wave`, `gates` figures, `:::example #l | title … :::`, `:::note | title … :::`,
`:::exercises … :::` with `=== level` lines, `{@label}` cross references, `[[term]]` italic + index, `[[|entry]]` index only.
