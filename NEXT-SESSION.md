# Next Session

## Completed last session

- [x] ~~Phase 3A: `--dry-run` / `-n`, `--all` / `-a` / `.`, `chmod` and `xattr` on in-place swap, `cpdf` in `-V`, leading-`-` filenames, temp-file traps, `hooks/pre-commit`, expanded bats~~
- [x] ~~Released `v1.2.1` and pinned it in `pdftools` `v1.1.6`~~

## Immediate

- Phase 3A is implemented on `cursor/phase-3a-conventions-ab05` and not released. After merge: patch-bump, tag, and pin in the next suite BOM. Do not start Phase 3B until that pin lands.

## Follow-ups

- Add a short GitHub repository description and topics for `marekkowalczyk/pdflogo`.
- Decide whether to make `marekkowalczyk/pdflogo` public (now brand-neutral as of `v1.2.0`).
- Phase 3B: `--pages`, `--opacity`, `--list`.
- Issue #1 (logo overlapping body text) is still open and was out of scope for Phase 3A.

## Current state

- GitHub Release is `v1.2.1`, pinned in `pdftools` `v1.1.6`.
- Working tree for Phase 3A is unreleased; `VERSION` stays `1.2.1` until the patch bump.
- Default stamp max size `140 40` pt; override via `-s` / `PDFLOGO_SIZE` or XDG/local `.pdflogo` config.

## Process notes

- Install/update via `pdftools install` / `pdftools update` — do not `make install` into `/usr/local/bin` (writes a stale copy that shadows the live repo symlink).
- Never hardcode personal or brand-specific file paths in suite tools; use XDG config + `--init` + `pdftools doctor` check.
- When showing a PDF fix, open the stamped file first; don't lead with clone/test recipes.
- Visual `make test` needs Homebrew `python3` with Pillow. `bash -lc` resolves Apple `/usr/bin/python3`, which has no PIL.
