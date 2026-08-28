# Next Session

## Completed last session
- ~~Wire pdflogo into the pdftools suite install (live symlink via installer).~~
- ~~Confirm GitHub remote exists and matches origin.~~

## Immediate
- Nothing blocking. Verify `~/.config/logos/mandarine-logo-small.pdf` is actually the
  intended logo — still unconfirmed by the user (see AAR 2026-07-29).

## Follow-ups opened by this session
- (none)

## Carried over
- Logo asset isn't tracked in this repo or in dotfiles. Document its canonical source
  (README note, or add the file to dotfiles) so a fresh machine doesn't require a disk hunt.

## Current state
- `/usr/local/bin/pdflogo` is a symlink into this repo; `pdflogo --version` → `1.0.0`.
- Listed in `~/repos/pdftools` installer and README with the rest of the suite.
- Logo file present at `~/.config/logos/mandarine-logo-small.pdf` (unverified origin).

## Process notes
- Install/update on this Mac with `sudo bash ~/repos/pdftools/install.sh`, then
  `readlink /usr/local/bin/pdflogo` — do not `make install` into `/usr/local/bin` (writes a
  stale copy that shadows the live repo).
