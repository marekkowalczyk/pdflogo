# pdflogo

Stamp a logo onto one or more PDF files in place.

## Requirements

- `cpdf`

## Usage

```sh
pdflogo file.pdf
pdflogo '*.pdf'
pdflogo --all
pdflogo .
pdflogo --dry-run file.pdf
pdflogo --init /path/to/logo.pdf
pdflogo -l acme file.pdf
```

Quoted globs, including `**`, are expanded. Only `.pdf` / `.PDF` paths are stamped. `.` and `--all` / `-a` process every PDF in the current directory and cannot be combined with explicit filenames.

`--dry-run` / `-n` prints the files that would be stamped and does not modify them. `-q` suppresses that preview.

Successful stamps are silent. `-v` prints each file. `-q` suppresses non-error output.

`-V` / `--version` prints `pdflogo VERSION` and the `cpdf` version.

## Logo resolution

1. `-l` / `--logo`
2. `PDFLOGO_LOGO`
3. Nearest `.pdflogo.pdf` or `logo=` in `.pdflogo`, walking up from the current directory
4. `logo=` in `$XDG_CONFIG_HOME/pdflogo/config`
5. `$XDG_CONFIG_HOME/pdflogo/default.pdf`

## Install

```sh
bash hooks/install.sh
```

Install the command itself through `pdftools install pdflogo`.
