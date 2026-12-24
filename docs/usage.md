# Using Layoutora

Layoutora teaches a coding agent to design premium Flutter screens:
considered layout, type, colour, spacing, and states — not just code
that compiles. This page gives you starter prompts, explains what you
should get back, and shows how to ask for fixes. New here? Start with
[install.md](install.md). It works with Claude Code, Codex, Cursor,
Gemini CLI, and any agent that supports the Agent Skills standard.

## Starter prompts

Copy one, adjust the details to your app, and paste it into a fresh
agent session in your project (agents discover skills at session
start). The skill's installed name is `premium-flutter-design`, so the
prompts name it that way; you can also invoke it directly —
`/premium-flutter-design` in Claude Code and Cursor,
`$premium-flutter-design` in Codex.

### Wellness home screen

> Use the premium-flutter-design skill (Layoutora) to design a premium wellness home screen in
> Flutter. It should greet the user, show today's focus, a breathing
> exercise card, sleep and steps summaries, and a calm bottom
> navigation. Light theme, lots of breathing room, one accent colour.
> Include the design brief first, then the code, then a QA report.

### Finance dashboard

> Use the premium-flutter-design skill (Layoutora) to design a premium finance dashboard in
> Flutter: total balance, a spending chart for this month, recent
> transactions, and a savings goal with progress. Numbers must be easy
> to scan and align neatly. Dark or light theme — your choice, but
> justify it in the design brief. Then give me the code and a QA report.

### Food detail screen

> Use the premium-flutter-design skill (Layoutora) to design a premium food detail screen in
> Flutter for a single dish: a large appetising header image area,
> name, rating, time and calories, ingredients, quantity selector, and
> a clear add-to-cart action. Make it feel like a high-end restaurant
> app, not a form. Design brief first, then code, then QA report.

### Travel booking screen

> Use the premium-flutter-design skill (Layoutora) to design a premium travel booking screen
> in Flutter: destination hero area, date and guest selectors, room or
> experience options with prices, and a booking summary with a clear
> primary action. It should feel calm and trustworthy. Design brief
> first, then code, then QA report.

### Redesign an existing basic screen

> Here is my current Flutter screen: [paste code or attach the file].
> Use the premium-flutter-design skill (Layoutora) to redesign it to a premium standard. Keep
> the same content and behaviour — do not remove features or invent new
> ones. Explain in the design brief what was weak and what you changed,
> then give me the new code and a QA report.

### Add empty, loading, and error states

> Use the premium-flutter-design skill (Layoutora) to add empty, loading, and error states to
> this Flutter screen: [paste code or attach the file]. Each state
> should match the screen's design, explain what happened in plain
> language, and offer a sensible next action (such as retry). Show me
> how to preview each state, then give me the code and a QA report.

## What to expect back

A good Layoutora run returns three things, in this order:

1. **Design brief** — a short explanation before any code: the screen's
   goal, layout structure, type and colour choices, spacing rhythm, and
   how states (empty/loading/error) are handled. If the agent jumps
   straight to code, ask it for the brief first; it is where bad
   decisions are cheapest to catch.
2. **The screen** — Flutter code for the screen, ideally self-contained
   enough to drop into a project and run. Check that it uses your app's
   existing theme and widgets where you asked it to, rather than
   inventing a parallel design system.
3. **QA report** — the agent's own check of its work: layout at small
   and large sizes, larger text settings, tap targets, contrast, and
   anything it could not verify. An honest "not verified" is better
   than a confident guess.

If any of the three is missing, ask for it by name: "Now give me the QA
report for that screen."

## Asking for fixes

Be specific about what is wrong and what must stay the same. Vague
feedback ("make it nicer") produces random changes; pointed feedback
produces fixes.

- **Layout:** "The header takes half the screen. Shrink it so the main
  content starts above the fold. Keep the colours and type as they are."
- **Density:** "This feels cramped. Increase spacing between sections
  and reduce the number of cards shown at once."
- **Type:** "The numbers are hard to scan. Make the balance the largest
  element and align all amounts to the same decimal position."
- **States:** "The empty state is just grey text. Give it an icon, a
  one-line explanation, and a button that starts the main action."
- **Compile errors:** paste the exact `flutter analyze` output and say:
  "Fix these errors without changing the design."
- **Small screens / big text:** "Show me how this looks at 360x740 with
  1.3x text scaling, and fix anything that overflows."

One fix at a time works better than a long list. After each fix, ask
the agent to update the QA report so you can see what was re-checked.

## Copy-paste recipes without an agent

No agent, no problem. The skill is plain Markdown:

1. Open `SKILL.md` for the overall design principles and workflow.
2. Open `skill/layout-recipes.md` and find the recipe that matches your
   screen type (dashboard, detail + sticky action, booking, and more);
   `skill/tokens.md` has the exact values and Dart theme code.
3. Copy the patterns — layout structure, spacing scale, type hierarchy,
   component shapes — into your own code, adapting colours and content
   to your app.
4. Compare against the matching screen in the `examples/` app, which is
   a runnable reference implementation you can copy from under the MIT
   licence.

Working this way is slower than using an agent, but it is also a good
way to learn why the screens look the way they do.

## Tips for better results

- Give real content. "A finance dashboard" produces generic filler;
  your actual account names, amounts, and transaction types produce a
  screen you can judge.
- State constraints up front: brand colours, dark or light theme,
  existing widgets to reuse, anything that must not change.
- Ask for one screen at a time. Whole-app requests dilute the design
  attention each screen gets.
- Judge the screenshot, not the description. Run the code, look at it
  at phone size, and only then decide.
