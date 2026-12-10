# billing-edc

Tests the Billing-DEMO desktop app (EDC, process `Oone`) one scenario at a time. You type what to test, Claude plans the steps, you approve once, Claude drives the app and writes a report.

```
/billing-test Run Bill Sequence A101
/billing-test Create customer and run Instant Bill 2 times
```

## Needs

- **The Claude desktop app, Code tab, local session.** Not Chat or Cowork: those only see the organization's plugin list, so `/billing-test` shows "isn't installed". Not the VS Code extension either: there, it stops with a message.
- **Computer use on** in the Code tab (Windows; Team/Enterprise: an Owner turns it on in Organization settings → Capabilities; desktop app v18.33141.0 or later).
- The Billing app open and signed in on the **Demo** server. Data-changing steps stop if the server isn't Demo.
- Keep the screen awake: the 7-minute screensaver stops a run.

## Install (team)

In Claude Code:
```
/plugin marketplace add <git URL of this repo>
/plugin install billing-edc@billing-edc-tools
```
Get updates with `/plugin marketplace update billing-edc-tools`. A private repo needs your own git access (sign in to git on your PC first).

For a one-off session from a local copy: `claude --plugin-dir "<repo>\billing-edc"`.

Screenshots copy the screen area of the Billing window, so Billing must be in front when one is taken. The skill does this, but it hasn't been tested yet with Billing behind another window.

## What a run makes

`D:\Testing\UAT BILLING\runs\<date>_<time>_<scenario>\` if that folder exists on your PC, otherwise `runs\` in the folder you started Claude in:
- `report.md`: each step, expected vs observed, Pass/Fail/Blocked, screenshots, test data created
- `errors.md`: only when something failed, in the DEF format, marked "DEF-xx reproduced" if it's a known defect
- `evidence\step-NN-*.png`

## Rules

- One approval per run. ✎ marks steps that change data, 💰 steps you do yourself (payments).
- Test data is named `UAT-*`. Demo is restored nightly.
- Customer and invoice numbers are masked in report text, not in screenshots.

## Updating

Teach it new screens and terms in `skills/billing-test/app-knowledge.md`. **Instant Bill:** when it exists, add where it is to the Terms table. Until then, those steps are reported Blocked.

## First-run checklist (in the desktop app)

1. `/billing-test Open Sequence A101 and check its details`: view only, no ✎ steps. Check that the report folder and screenshots appear.
2. `/billing-test test billing`: it should ask what to check, not guess.
3. Then a ✎ scenario on test data.
