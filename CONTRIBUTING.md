# Contributing to Layoutora

Thanks for considering a contribution. Layoutora is a small project
maintained by Sam, and its whole value is quality: a design skill whose
own examples look average would prove nothing. Contributions are
welcome, and the quality gate below is what keeps the bar where it is.

## The quality gate

Any contribution that adds or changes an example screen or a recipe
must pass all of the following before it can be merged:

1. **Static analysis clean.** In `examples/`, `flutter analyze` reports
   no errors or warnings introduced by your change.
2. **Tests pass.** `flutter test` passes, including golden (screenshot)
   tests.
3. **Golden screenshots at two sizes.** The screen is captured as
   golden images at **390x844** and **360x740**, each also checked at
   **1.3x text scaling**. Nothing may overflow, clip, or become
   unreadable at the smaller size or the larger text setting. If your
   change alters an existing screen, update its goldens and explain the
   visual difference in the pull request.
4. **Repository check passes.** `python3 scripts/check_skill.py`
   finishes with `RESULT: PASS`.
5. **Original work only.** Recipes, screens, and images must be your
   own original work, or material you have the right to contribute
   under the MIT licence. **Do not copy commercial UI kits, paid
   templates, or another designer's work** — not the code, not the
   layout pixel-for-pixel, not the assets. Being inspired by good
   design is fine; reproducing it is not. If you are unsure whether
   something is too close to its source, say so in the pull request and
   ask before polishing it further.
6. **No placeholder content presented as finished.** Realistic sample
   content is good; lorem ipsum, broken image links, and dead buttons
   with no behaviour or explanation are not.

Documentation-only changes do not need goldens, but they do need the
repository check to pass.

## Proposing a new recipe

A recipe is a section in `skill/layout-recipes.md` teaching an agent
(and a human reader) how to design one family of screens. To propose one:

1. **Open a "screen request" issue first** describing the screen family,
   who needs it, and an example of the basic version people usually end
   up with. This avoids duplicated effort and lets the shape be agreed
   before you write.
2. Once there is agreement, write the recipe following the structure of
   the existing ones: design intent, layout structure, type and colour
   guidance, spacing, components, states (empty/loading/error), common
   mistakes, and a QA checklist.
3. Add a matching example screen in `examples/lib/` that proves the
   recipe, with golden screenshots per the quality gate above. A recipe
   without a proven example will not be merged.
4. Link the new recipe from `SKILL.md` so the check script can verify
   the reference, and mention it in the changelog under "Unreleased".

## Issue-first for big changes

Small fixes — typos, broken links, a clearer sentence, a minor bug —
can go straight to a pull request. Anything big needs an issue first
and a maintainer response before you invest serious work:

- new recipes or screen families,
- restructuring `SKILL.md` or the skill workflow,
- changing the examples app architecture,
- adding dependencies, tooling, or generated assets,
- anything touching licensing, naming, or project direction.

This protects your time as much as the project's: a short issue thread
is cheaper than a large pull request that cannot be merged.

## Pull request checklist

- [ ] `python3 scripts/check_skill.py` passes.
- [ ] `flutter analyze` and `flutter test` pass in `examples/` (if code
      changed).
- [ ] Golden screenshots included/updated at 390x844 and 360x740,
      checked at 1.3x text scaling (if screens changed).
- [ ] Work is original; no copied kits, templates, or assets.
- [ ] No claims of external-agent testing without a linked test report.
- [ ] Changelog updated under "Unreleased" for user-visible changes.

## Reporting problems instead

Not every contribution is code. Test reports (especially "I tried agent
X and here is what happened"), design feedback with screenshots, and
install blockers are all valuable — use the issue templates in
`.github/ISSUE_TEMPLATE/`. Please follow the
[Code of Conduct](CODE_OF_CONDUCT.md) in all project spaces.
