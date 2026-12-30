# House style for the books

Voice: a working engineer explaining a design to a colleague who is one step behind.
"We" build things, "you" run them. Plain verbs. Contractions are fine.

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
fenced `blocks`, `wave`, `gates` figures, `:::example #l | title … :::`, `:::note | title … :::`,
`:::exercises … :::` with `=== level` lines, `{@label}` cross references, `[[term]]` italic + index, `[[|entry]]` index only.
