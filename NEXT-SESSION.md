# Next Session

## Completed last session

- [x] ~~Merged Phase 2: skip `cpdf "$src" -o "$dest"` when the logo already fits; one awk pass for MediaBox/scale; sync `lib/pdftools-globs.sh`~~
- [x] ~~Released `v1.2.1` and pinned it in `pdftools` `v1.1.5`; suite pin is now `v1.1.6`~~
- [x] ~~Verified: bats 11/11 plus visual placement~~

## Immediate

- Suite Phase 3A: add `--dry-run` / `-n` and `--all` / `-a` / `.` batch mode; preserve `chmod` and `xattr`; include `cpdf` in `-V`; normalize leading-`-` filenames; add `hooks/pre-commit` and expand bats.

## Follow-ups

- Add a short GitHub repository description and topics for `marekkowalczyk/pdflogo`.
- Decide whether to make `marekkowalczyk/pdflogo` public (now brand-neutral as of `v1.2.0`).
- Phase 3B: `--pages`, `--opacity`, `--list`.

## Current state

- GitHub Release is `v1.2.1`, pinned in `pdftools` `v1.1.6`.
- `bats tests/pdflogo.bats`: 11/11 tests pass.
- Default stamp max size `140 40` pt; override via `-s` / `PDFLOGO_SIZE` or XDG/local `.pdflogo` config.

## Process notes

- Install/update via `pdftools install` / `pdftools update` — do not `make install` into `/usr/local/bin` (writes a stale copy that shadows the live repo symlink).
- Never hardcode personal or brand-specific file paths in suite tools; use XDG config + `--init` + `pdftools doctor` check.
- When showing a PDF fix, open the stamped file first; don't lead with clone/test recipes.
- Visual `make test` needs Homebrew `python3` with Pillow. `bash -lc` resolves Apple `/usr/bin/python3`, which has no PIL.
