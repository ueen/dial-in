# 16. Grind confidence and stray settings

Date: 2026-12-13 · Status: accepted

## Context
Owner round: the grind guess should count a Taste & Fix sweet spot; Finish probably means a good cup, but
not certainly. Records will be patchy: people forget to log, skip Taste & Fix, or save a setting by
accident. One wild setting should not stretch the range arc or move the guess.

## Decision
- **Three levels of trust.** A try (Fix taste) never counts. **Finish** marks a grind good. A **sweet spot**
  in Taste & Fix marks it good *and confirmed* (`grind_settings.confirmed`, schema 13; earlier sweet spots
  are backfilled from `taste_notes`, also when restoring an older backup).
- **A grind fix takes back an unconfirmed Finish.** Fixing a finished brew's taste with a new grind means
  that grind was not it: its good mark goes (`doubt`). A confirmed grind stays. Yield, dose and channeling
  fixes leave the grind's mark alone, since the grind was not the problem.
- **Confirmed counts twice** in the other-beans median. This bean's suggestion stays the newest good or
  planned setting: recency beats certainty while dialing in one bag.
- **Strays fade.** From 5 good grinds per grinder × method, each grind is moved to a medium roast
  (`roastOffset`, so a light and a dark bean are not strays for their roast), and a grind more than
  3 × 1.4826 × MAD from the median, and at least one number (two clicks or more) away, is a stray
  (`grindOutliers`). Its dot is drawn pale and the range arc skips it. The median and MAD are robust to a
  skewed mix of roasts; no normal distribution is assumed. The median suggestion needs no outlier rule.

## Consequences
- Taste & Fix gains weight without becoming mandatory; Finish-only users still get suggestions and arcs.
- Strays stay in the history and on the dial, just quieter, so nothing a user saved disappears.
