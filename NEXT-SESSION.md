# Next Session

## Completed last session
- ~~Scale oversized logo before stamp (clip / DRAFT overlap).~~ Merged as #2 → `1.1.0`.
- ~~Wire pdflogo into the pdftools suite install (live symlink via installer).~~
- ~~Confirm GitHub remote exists and matches origin.~~

## Immediate
- Nothing blocking. Optional: confirm `~/.config/logos/mandarine-logo-small.pdf` is the
  intended asset (still unverified — see AAR 2026-07-29). Oversized assets are now scaled
  down automatically, so a wrong-but-wide file no longer wrecks the page.

## Follow-ups opened by this session
- (none)

## Carried over
- Logo asset isn't tracked in this repo or in dotfiles. Document its canonical source
  (README note, or add the file to dotfiles) so a fresh machine doesn't require a disk hunt.

## Current state
- `/usr/local/bin/pdflogo` should be a symlink into this repo; `pdflogo --version` → `1.1.0`
  after the host picks up the merge (re-run suite installer if the symlink target is stale).
- Default stamp max size `140 40` pt; override with `-s` / `PDFLOGO_SIZE`.
- `make test` runs `tests/test-stamp-placement.sh` (needs `cpdf`, `gs`, `pdftoppm`, PIL).

## Process notes
- Install/update on this Mac with `sudo bash ~/repos/pdftools/install.sh`, then
  `readlink /usr/local/bin/pdflogo` — do not `make install` into `/usr/local/bin` (writes a
  stale copy that shadows the live repo).
- When showing a PDF fix, open the stamped file first; don't lead with clone/test recipes.
