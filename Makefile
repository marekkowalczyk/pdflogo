PREFIX ?= /usr/local
BINDIR := $(DESTDIR)$(PREFIX)/bin

.PHONY: install uninstall lint check test

install:
	install -d "$(BINDIR)"
	ln -sf "$(CURDIR)/pdflogo" "$(BINDIR)/pdflogo"

uninstall:
	rm -f "$(BINDIR)/pdflogo"

lint:
	shellcheck -x pdflogo
	shellcheck -s bash lib/pdftools-globs.sh

check:
	@command -v cpdf >/dev/null || { echo "cpdf not found in PATH"; exit 1; }

test:
	bats tests/pdflogo.bats
	@if command -v cpdf >/dev/null 2>&1 && command -v gs >/dev/null 2>&1 && command -v pdftoppm >/dev/null 2>&1; then \
		bash tests/test-stamp-placement.sh; \
	else \
		echo "pdflogo: skipping visual placement test (needs cpdf, gs, pdftoppm)" >&2; \
	fi
