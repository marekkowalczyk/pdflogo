#!/usr/bin/env bats

PDFLOGO="$BATS_TEST_DIRNAME/../pdflogo"

setup() {
    WORK="$BATS_TEST_TMPDIR/work"
    MOCK_BIN="$WORK/bin"
    XDG_DIR="$WORK/xdg"
    PROJ="$WORK/project"
    mkdir -p "$MOCK_BIN" "$XDG_DIR" "$PROJ/sub/deep"

    export XDG_CONFIG_HOME="$XDG_DIR"
    export HOME="$WORK/home"
    mkdir -p "$HOME"
    unset PDFLOGO_LOGO PDFLOGO_POSITION PDFLOGO_OFFSET PDFLOGO_SIZE || true

    # Mock cpdf that records every invocation and copies input to -o output
    CPDF_LOG="$WORK/cpdf.log"
    export CPDF_LOG
    cat > "$MOCK_BIN/cpdf" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$CPDF_LOG"
if [ "$1" = "-page-info" ]; then
    echo "MediaBox: 0 0 100 30"
    exit 0
fi
# Extract -o <out> and copy the source PDF (or stamp) into it
out=""
src=""
prev=""
for arg in "$@"; do
    if [ "$prev" = "-o" ]; then
        out="$arg"
    fi
    prev="$arg"
done
if [ "$1" = "-stamp-on" ]; then
    # cpdf -stamp-on <stamp> -<pos> <offset> <file> all -o <tmp>
    stamp_file="$2"
    src="$5"
    cat "$src" "$stamp_file" > "$out"
elif [ "$1" = "-scale-page" ]; then
    cp "$3" "$out"
else
    cp "$1" "$out"
fi
EOF
    chmod +x "$MOCK_BIN/cpdf"
    export PATH="$MOCK_BIN:$PATH"

    printf '%%PDF-1.4\nDEFAULT_LOGO\n' > "$WORK/logo-default.pdf"
    printf '%%PDF-1.4\nACME_LOGO\n' > "$WORK/logo-acme.pdf"
    printf '%%PDF-1.4\nLOCAL_LOGO\n' > "$WORK/logo-local.pdf"
    printf '%%PDF-1.4\nCLI_LOGO\n' > "$WORK/logo-cli.pdf"
    printf '%%PDF-1.4\nDOC_BODY\n' > "$PROJ/sub/deep/doc.pdf"
}

@test "--help and --version / -V work without any configured logo" {
    run "$PDFLOGO" --help
    [ "$status" -eq 0 ]
    [[ "$output" == *"--init"* ]]
    [[ "$output" == *"XDG_CONFIG_HOME/pdflogo/default.pdf"* ]]

    run "$PDFLOGO" -V
    [ "$status" -eq 0 ]
    [[ "$output" == *"pdflogo 1.2.0"* ]]
}

@test "no configured logo fails fast with self-service --init hint" {
    cd "$PROJ/sub/deep"
    run "$PDFLOGO" doc.pdf
    [ "$status" -eq 1 ]
    [[ "$output" == *"no logo configured"* ]]
    [[ "$output" == *"pdflogo --init"* ]]
    [[ "$output" == *"-l /path/to/logo.pdf"* ]]
}

@test "--init links default.pdf into XDG_CONFIG_HOME/pdflogo and stamps with zero flags" {
    run "$PDFLOGO" --init "$WORK/logo-default.pdf"
    [ "$status" -eq 0 ]
    [ -L "$XDG_DIR/pdflogo/default.pdf" ]

    cd "$PROJ/sub/deep"
    run "$PDFLOGO" doc.pdf
    [ "$status" -eq 0 ]
    grep -q "DEFAULT_LOGO" doc.pdf
}

@test "--init with NAME creates named logo usable via -l NAME" {
    run "$PDFLOGO" --init "$WORK/logo-acme.pdf" acme
    [ "$status" -eq 0 ]
    [ -L "$XDG_DIR/pdflogo/acme.pdf" ]

    cd "$PROJ/sub/deep"
    run "$PDFLOGO" -l acme doc.pdf
    [ "$status" -eq 0 ]
    grep -q "ACME_LOGO" doc.pdf
}

@test "--init rejects non-PDF files and unsafe logo names" {
    echo "not a pdf" > "$WORK/logo.png"
    run "$PDFLOGO" --init "$WORK/logo.png"
    [ "$status" -eq 1 ]
    [[ "$output" == *"must be a PDF"* ]]

    run "$PDFLOGO" --init "$WORK/logo-acme.pdf" "../escape"
    [ "$status" -eq 1 ]
    [[ "$output" == *"invalid logo name"* ]]
}

@test "XDG config file sets default logo, position, offset, and size safely" {
    mkdir -p "$XDG_DIR/pdflogo"
    cat > "$XDG_DIR/pdflogo/config" <<EOF
# comment line
logo = "$WORK/logo-acme.pdf"
position = bottomleft
offset = 24
size = "120 35"
EOF

    cd "$PROJ/sub/deep"
    run "$PDFLOGO" doc.pdf
    [ "$status" -eq 0 ]
    grep -q "ACME_LOGO" doc.pdf
    grep -q -- "-bottomleft 24" "$CPDF_LOG"
}

@test "nearest .pdflogo.pdf walking up from cwd overrides XDG default" {
    "$PDFLOGO" --init "$WORK/logo-default.pdf"
    cp "$WORK/logo-local.pdf" "$PROJ/.pdflogo.pdf"

    cd "$PROJ/sub/deep"
    run "$PDFLOGO" doc.pdf
    [ "$status" -eq 0 ]
    grep -q "LOCAL_LOGO" doc.pdf
}

@test "local .pdflogo config resolves relative logo path and overrides XDG config without executing shell" {
    "$PDFLOGO" --init "$WORK/logo-default.pdf"
    cp "$WORK/logo-local.pdf" "$PROJ/brand.pdf"
    local pwn="$WORK/pwned"
    cat > "$PROJ/.pdflogo" <<EOF
logo = brand.pdf
position = topleft
offset = 18
$(printf 'unused = $(touch %s)' "$pwn")
EOF

    cd "$PROJ/sub/deep"
    run "$PDFLOGO" doc.pdf
    [ "$status" -eq 0 ]
    [ ! -e "$pwn" ]
    grep -q "LOCAL_LOGO" doc.pdf
    grep -q -- "-topleft 18" "$CPDF_LOG"
}

@test "precedence: CLI -l > PDFLOGO_LOGO env > local .pdflogo.pdf > XDG default" {
    "$PDFLOGO" --init "$WORK/logo-default.pdf"
    cp "$WORK/logo-local.pdf" "$PROJ/.pdflogo.pdf"

    cd "$PROJ/sub/deep"

    # Env beats local .pdflogo.pdf
    cp doc.pdf env.pdf
    PDFLOGO_LOGO="$WORK/logo-acme.pdf" run "$PDFLOGO" env.pdf
    [ "$status" -eq 0 ]
    grep -q "ACME_LOGO" env.pdf

    # CLI -l beats env
    cp doc.pdf cli.pdf
    PDFLOGO_LOGO="$WORK/logo-acme.pdf" run "$PDFLOGO" -l "$WORK/logo-cli.pdf" cli.pdf
    [ "$status" -eq 0 ]
    grep -q "CLI_LOGO" cli.pdf
}

@test "PDFLOGO_LOGO accepts a short named logo" {
    "$PDFLOGO" --init "$WORK/logo-acme.pdf" acme
    cd "$PROJ/sub/deep"
    PDFLOGO_LOGO="acme" run "$PDFLOGO" doc.pdf
    [ "$status" -eq 0 ]
    grep -q "ACME_LOGO" doc.pdf
}

@test "-q overrides -v and suppresses stdout" {
    "$PDFLOGO" --init "$WORK/logo-default.pdf"
    cd "$PROJ/sub/deep"
    run "$PDFLOGO" -v -q doc.pdf
    [ "$status" -eq 0 ]
    [ -z "$output" ]
}
