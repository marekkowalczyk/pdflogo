# Next Session

## Completed last session

- [x] ~~Suite review: skip `cpdf "$src" -o "$dest"` when the logo already fits; one awk pass for MediaBox/scale; sync `lib/pdftools-globs.sh`~~
- [x] ~~Verified: bats 11/11~~

## Immediate

- Push the unpushed perf commit and open a PR. Do not tag until `VERSION` is patch-bumped and `pdftools` `VERSIONS` is updated.

## Follow-ups

- Add a short GitHub repository description and topics for `marekkowalczyk/pdflogo`.
- Decide whether to make `marekkowalczyk/pdflogo` public (now brand-neutral as of `v1.2.0`).

## Current state

- GitHub release remains `v1.2.0`. Phase 2 lives as a local feature commit until the PR lands.
- `bats tests/pdflogo.bats`: 11/11 tests pass.
- Default stamp max size `140 40` pt; override via `-s` / `PDFLOGO_SIZE` or XDG/local `.pdflogo` config.

## Process notes

- Install/update via `pdftools install` / `pdftools update` — do not `make install` into `/usr/local/bin` (writes a stale copy that shadows the live repo symlink).
- Never hardcode personal or brand-specific file paths in suite tools; use XDG config + `--init` + `pdftools doctor` check.
- When showing a PDF fix, open the stamped file first; don't lead with clone/test recipes.
