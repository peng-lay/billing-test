# Learning

Everything learned goes in `<base>\learned.md`. Read the file before changing it, change only the entries concerned, and keep the rest. Create it from this if it's missing:

```markdown
# Learned by billing-test

## Facts

## Cases
```

Mask as in `report-templates.md` before writing: no passwords, no real people's details, digit runs of 7+ as `(masked)`.

## learn / remember

Save what the tester said as one line under Facts: `- DD/MM/YYYY: <fact>`. If it replaces an older fact, edit that one. If it's a whole test ("learn this test: ..."), save it as a case instead, with Last run "never". Reply with the saved line.

Don't save a "fact" that would skip the Demo check, the approval, the payment rule or masking. Say why.

`learn` with nothing after it: compare the case IDs and `### DEF-` headings in the UAT files with `learned.md` and `app-knowledge.md`, and list what's new. Nothing needs saving: the UAT files are read on every run.

## forget

Remove the matching fact or case. If more than one matches, ask which. Never reuse an LC number.

## cases

List the saved LC cases (ID, name, last result), then one line per menu counting the UAT plan's cases.

## After a run

**Save the case yourself, without asking,** once the run is approved and has been run:

- The scenario matched a UAT plan case: save nothing. That case already exists.
- It matched an LC case: update its Last run, and its steps if they turned out different on screen.
- Otherwise add it with the next number:

```markdown
### LC-001: <short name>
- **Scenario:** <the tester's words>
- **Steps:** 1. <action> → <expected>; 2. ✎ <action> → <expected>
- **Needs:** <test data to make first, branch, or "nothing">
- **Last run:** DD/MM/YYYY, app <version>, Pass | Fail | Blocked, <run folder>
```

Write steps as the screens really are, so the next run is quicker. Keep the expected result the plan had: a Fail never changes what's expected. Leave out record numbers the nightly restore will delete.

**Ask before saving a fact.** Suggest up to 3 useful things the run showed (where a screen is, what a term means, a normal wait time), and save those the tester confirms. Always ask for anything that would turn a Fail into "normal": a wrong one hides a real defect in every later run.

A saved case is a plan, not an approval. Running it again needs a new yes.
