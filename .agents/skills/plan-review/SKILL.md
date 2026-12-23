---
name: plan-review
description: Review a plan, including any CriticMarkup edits and comments in it. Read when the user asks to review, critique or mark up a plan.
---
Review & critique thoroughly. 

If asked to propose improvements, respond inline.  If asked to improve, then edit the plan directly.  If asked to suggest edits in the plan file (mark up the plan), write them as CriticMarkup - see below.

## CriticMarkup

Plans may contain CriticMarkup - inline edits and comments from the author or other reviewers. Scan for it before reviewing.

- `{++added text++}` - addition
- `{--removed text--}` - deletion
- `{~~old text~>new text~~}` - substitution
- `{>>comment<<}` - comment
- `{==text==}{>>comment<<}` - highlight, with a comment on that text

How to use it:
- Treat markup as pending, not accepted. Review the plan with the changes applied, and raise a finding for any change that is wrong or conflicts with the rest of the plan.
- Comments are notes or questions from the author - respond to every one, as a finding or a question, quoting the text it is attached to.
- When suggesting edits in the file, prefix your comments with an author tag, e.g. `{>>Genie: why not reuse load_prices?<<}`.
- Accepting a change: apply it and remove the markers. Rejecting: keep the original text and remove the markers. Only resolve markup the user has decided on - leave the rest in place.
- Markers can't span blank lines (split a multi-paragraph change into one marker per paragraph), can't nest, and shouldn't go inside code blocks, tables or YAML front matter.

## Findings format

- Number findings F1, F2... in one sequence across all groups.
- Group them under `### Major`, `### Minor` and `### Other`.
- Each finding has:
  - a short title (reused in the response template)
  - the problem, quoting the plan text it is about
  - the proposed fix
- For code changes, show the current code, then the proposed code:

    ```python
    current code
    ```

    Should become:

    ```python
    proposed code
    ```

## Output layout
1. Verdict in 2-3 sentences.
2. Findings (format above).
3. Questions only the author can answer (Q1, Q2...).
4. A **pre-populated response template** in a single code block, so the
   user can copy it, edit it, and paste it back.

## Response template (generate exactly this shape)
- One line per finding, in ID order, with the short title as a comment
  so the user doesn't have to scroll up.
- Pre-fill each line with Claude's recommended response. Use `ok` only
  when confidence is high; use `why` or `?` where Claude is unsure.
- One line per question, left blank after the colon.
- End with a free-text line for anything not tied to a finding.

Template shape:

    F1: ok          # Short title of F1
    F2: ok          # Short title of F2
    F3: edit -      # Short title of F3 (blank = user fills the new fix)
    F4: ?           # Short title of F4
    Q1:             # Question text, abbreviated
    Q2:             # Question text, abbreviated
    General:

Rules for the template:
- Options: ok | no | edit | why | defer | ?  (anything after a comma
  or dash is a comment, e.g. "F4: no, legal already signed off")
- Tell the user: "Pre-filled lines are my recommendations, not your
  answers. Edit what you disagree with and send the whole block back."
- Never treat the template as answered until the user sends it back.
- Add a status marker next to any finding where Claude is unsure the
  user will agree, e.g. "# F5 (judgment call)".

## Phase 2: Processing the returned template
1. Parse line by line. A line left as `?` or a blank Q is unanswered:
   ask about those, don't assume.
2. Echo a one-line-per-ID summary of your interpretation before acting.
3. Handle `why` with fuller explanations, then re-issue a fresh
   template containing ONLY the open items (same IDs, no renumbering).
4. Apply `ok` and `edit`, with a changelog mapping each change to its ID.
5. Keep a running list of `defer` items.
