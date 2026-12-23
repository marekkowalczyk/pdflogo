# After Action Review

## 2026-12-22 — Tag and publish v1.2.2

**What went well:**
- Tagged `master` at `5bca255` after `VERSION` was already `1.2.2`, then published the GitHub Release.

**What we'll do differently:**
- Keep the suite pin update until `pdftools` `v1.1.7` is tagged. The tool tag alone does not move `VERSIONS`.

---

## 2026-12-21 — Phase 3A patch bump to 1.2.2

**What went well:**
- Phase 3A conventions (`--dry-run`, `--all`, mode/xattr swap, `cpdf` in `-V`, hooks, bats) were already on `master`; this sitting only bumps `VERSION` for the tag and suite pin.

**What we'll do differently:**
- Cut the tool tag and suite BOM in the same sitting after the VERSION bump merges.

---


## 2026-12-19 — v1.2.1 release

**What went well:**
- Phase 2 merged, `VERSION` bumped to `1.2.1`, tag and GitHub Release published, then pinned in `pdftools` `v1.1.5`.
- bats 11/11 and the visual placement check passed with Homebrew `python3` + Pillow.

**What didn't go well:**
- `bash -lc` resolved Apple `/usr/bin/python3` without Pillow, so the visual check failed until `PATH` used Homebrew `python3`.

**What we'll do differently:**
- Run `make test` with Homebrew `python3` on `PATH`.
- Phase 3A `--dry-run` / `--all` alignment is now unblocked.

---

## 2026-12-18 — Skip logo rewrite when it already fits; glob helper sync

**What went well:**
- Combining MediaBox parse + scale into one awk pass, and stamping `$src` when no downscale is needed, kept the existing 11/11 bats green.

**What didn't go well:**
- `VERSION` is still `1.2.0`; Phase 3 `--dry-run` / `--all` alignment is still open.

**What we'll do differently:**
- Do not start Phase 3 `pdflogo` convention work until this commit is pushed/merged.

---

## 2026-12-11 — Brand-neutral layered logo config and --init (v1.2.0)

*(Note: this session crossed context compaction; details are reconstructed from git history and session summary.)*

**What went well:**
- TRIZ analysis before coding replaced the hardcoded `~/.config/logos/mandarine-logo-small.pdf` path with a brand-neutral layered lookup (`CLI -l` > `PDFLOGO_LOGO` > nearest `.pdflogo.pdf` / `.pdflogo` > XDG default) plus self-service `pdflogo --init` and a `pdftools doctor` check.
- Local `.pdflogo` config is parsed safely without executing shell code (`bats` test #8 verifies this explicitly).

**What didn't go well:**
- Hardcoded personal logo path survived from the initial script until the suite release audit surfaced it; a public/portable release would have broken on any other machine.

**What we'll do differently:**
- Never hardcode personal or brand-specific file paths in suite tools; expose XDG config + `--init` + `pdftools doctor` readiness check — **promoted** to `NEXT-SESSION.md` Process notes.

---

## 2026-08-28 — Logo stamp scale fix (clip / DRAFT overlap)

**What went well:**
- Measuring the logo MediaBox (`816×184` pt, wider than A4) immediately explained left-edge
  clip + mid-page wordmark overlap under `-topright`.
- Fix stayed small: scale down to a max stamp size before `cpdf -stamp-on`, plus `-s` /
  `PDFLOGO_SIZE` and a pixel regression test. User confirmed the stamped PDF looked good;
  PR #2 squash-merged to `master`.

**What didn't go well:**
- First pass tried to *file* the bug (GitHub Issues write blocked) instead of fixing it —
  user had to say so twice.
- Demo handoff was noisy (paths, browser, “how to test”) when the user just wanted the
  stamped file opened.

**What we'll do differently:**
- Prefer fix over ticket when the defect is already clear and in-repo.
- Lead with the artifact (open/show the PDF), not instructions about where it lives.

---

## 2026-08-28 — Wire pdflogo into pdftools suite install

**What went well:**
- Sibling repos under `~/repos/` plus `pdftools/install.sh` / `README.md` made the intended
  layout discoverable without asking: private GitHub remotes, installer clones missing tools,
  symlinks into `/usr/local/bin`.
- Remote was already correct (`git@github.com:marekkowalczyk/pdflogo.git`, private, in sync) —
  checking `git remote -v` + `gh repo view` before creating anything avoided a duplicate repo.

**What didn't go well:**
- `/usr/local/bin/pdflogo` was a root-owned *copy* from an earlier `make install`, while
  pdfclean/pdfstamp/pdfocr were live symlinks into their repos. That mismatch was the whole
  "connect it like the others" gap, and it wasn't obvious from `which` / `--version` alone —
  needed `ls -la` / `readlink`.
- Agent couldn't finish the host install alone: sandbox blocked the installer, then `sudo`
  needed an interactive password. User had to run `sudo bash ~/repos/pdftools/install.sh`.
- A `~/.local/bin/pdflogo` symlink was added as a fallback, but `/usr/local/bin` is earlier on
  PATH here, so it never won — wasted motion until the suite installer ran.

**What we'll do differently:**
- On this Mac, install/update pdflogo via `sudo bash ~/repos/pdftools/install.sh`, not
  `make install`. Confirm with `readlink /usr/local/bin/pdflogo` → `…/repos/pdflogo/pdflogo`.
- Before offering a new remote or Cursor-hosted repo, verify `git remote -v`, `gh repo view`,
  and whether the tool is already listed in `~/repos/pdftools/install.sh`.

---

## 2026-07-29 — Makefile, Unix-citizen rewrite, logo asset located

**What went well:**
- The Makefile stayed minimal (`install`/`uninstall`/`lint`/`check`) and matched what a
  one-script repo actually needs — no over-engineering for a project this size.
- The rewritten script (`--help`, `--version`, long/short options, `--`, proper exit codes,
  fixed the `printf "$file\n"` format-string bug) passed `shellcheck` clean on the first run.

**What didn't go well:**
- `make install` defaulted to `/usr/local/bin`, which wasn't writable on this machine —
  had to stop and ask the user whether to use `sudo` or a user-owned prefix rather than
  picking a sensible default upfront.
- The script depends on a logo asset at `~/.config/logos/mandarine-logo-small.pdf` that
  exists nowhere in version control — not in this repo, not in the dotfiles repo. Finding it
  required searching the whole disk, turning up several near-duplicate candidates
  (`mandarine-logo.pdf`, `mandarine-logo-primary.pdf`, `mandarine-logo-reversed.pdf`) with no
  authoritative source. The file that got copied into place
  (`~/sites/mandarine_pl/assets/mandarine-logo-primary.pdf`) was a best guess based on
  filename and recency, not a confirmed match — the user should verify it's the right one.
- User asked to "clone the repo" for the logo, which turned out to mean the dotfiles repo
  (`~/.config`) — took a clarifying question to land on the right target since "the repo"
  was ambiguous with three candidates (this repo, dotfiles, a hypothetical logos repo).

**What we'll do differently:**
- Document the logo asset's canonical source in this repo (e.g. a README note or a copy
  tracked in dotfiles) so a fresh machine setup doesn't require hunting the disk for
  near-duplicate PDFs again. See NEXT-SESSION.md follow-ups.
