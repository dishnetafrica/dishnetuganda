# F-109-S1 build (root docs/83)

The fix for the per-client services path (F-109-S1), built in the order of root `docs/83` §6.6, on a local build
branch made from the installed release `3dceff8`. Each step is kept here as a patch (`git am` on `3dceff8`).

| Step | Patch | What | Checked |
|---|---|---|---|
| 1 | `step1.mbox` | `lib/UcrmClientServices.php`, its case file and its weakened copies | 111 cases pass; 27 of 27 copies caught (31 Dec) |

Known, expected: 5.18.109's boundary (`tests/quote_followup` section ZB) reads the new files as undeclared until this
release declares its own layer (§6.5). Nothing is deployed. The release's number is given at its cut.
