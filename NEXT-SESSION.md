# Next Session

## Completed last session

- [x] ~~Removed hardcoded `~/.config/logos/mandarine-logo-small.pdf` path; shipped brand-neutral layered config (`CLI -l` > `PDFLOGO_LOGO` > nearest `.pdflogo.pdf`/`.pdflogo` > XDG default) and `pdflogo --init` (`v1.2.0`)~~
- [x] ~~Synced fixed `lib/pdftools-globs.sh` and added `pdflogo` default-logo readiness check in `pdftools doctor`~~
- [x] ~~Pinned `pdflogo v1.2.0` in `pdftools` `VERSIONS` and verified on macOS (`pdftools doctor` green with `~/.config/pdflogo/default.pdf`)~~

## Immediate

- Nothing blocking.

## Follow-ups

- Add a short GitHub repository description and topics for `marekkowalczyk/pdflogo`.
- Decide whether to make `marekkowalczyk/pdflogo` public (now brand-neutral as of `v1.2.0`).

## Current state

- Release: `v1.2.0` (pinned in `pdftools v1.1.3`).
- `bats tests/pdflogo.bats`: 11/11 tests pass; `make lint`: 0 shellcheck warnings.
- Default stamp max size `140 40` pt; override via `-s` / `PDFLOGO_SIZE` or XDG/local `.pdflogo` config.

## Process notes

- Install/update via `pdftools install` / `pdftools update` — do not `make install` into `/usr/local/bin` (writes a stale copy that shadows the live repo symlink).
- Never hardcode personal or brand-specific file paths in suite tools; use XDG config + `--init` + `pdftools doctor` check.
- When showing a PDF fix, open the stamped file first; don't lead with clone/test recipes.
