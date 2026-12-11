#!/usr/bin/env bash
# Regression: oversized logo must not clip the left edge or cover mid-page content.
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
export PATH="${HOME}/bin:${PATH:-}"
PDFLOGO="${PDFLOGO:-$ROOT/pdflogo}"

command -v cpdf >/dev/null || { echo "cpdf not found"; exit 1; }
command -v gs >/dev/null || { echo "gs not found"; exit 1; }
command -v pdftoppm >/dev/null || { echo "pdftoppm not found"; exit 1; }

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

# Wide logo (~816x184) that must be scaled down to fit max stamp size
gs -q -dNOPAUSE -dBATCH -sDEVICE=pdfwrite -sOutputFile="$tmpdir/logo.pdf" - <<'EOF'
%!
<< /PageSize [816 184] >> setpagedevice
0.95 0.45 0.05 setrgbcolor
92 92 70 0 360 arc fill
0 0 0 setrgbcolor
/Helvetica-Bold findfont 64 scalefont setfont
190 110 moveto (ACME CORP) show
/Helvetica findfont 36 scalefont setfont
190 55 moveto (Example Stamp) show
showpage
EOF

# A4 memo with top body text and a DRAFT watermark
gs -q -dNOPAUSE -dBATCH -sDEVICE=pdfwrite -sOutputFile="$tmpdir/memo.pdf" - <<'EOF'
%!
<< /PageSize [595 842] >> setpagedevice
0.75 0.75 0.75 setrgbcolor
/Helvetica-Bold findfont 72 scalefont setfont
160 380 moveto 45 rotate (DRAFT) show
0 rotate
0 0 0 setrgbcolor
/Helvetica findfont 12 scalefont setfont
70 780 moveto (Memo title near the top of the page) show
70 760 moveto (Body text that must remain readable) show
showpage
EOF

cp "$tmpdir/memo.pdf" "$tmpdir/out.pdf"
PDFLOGO_LOGO="$tmpdir/logo.pdf" "$PDFLOGO" "$tmpdir/out.pdf"

pdftoppm -png -r 72 "$tmpdir/out.pdf" "$tmpdir/out"
png="$tmpdir/out-1.png"

python3 - "$png" <<'PY'
import sys
from PIL import Image

im = Image.open(sys.argv[1]).convert("RGB")
w, h = im.size
px = im.load()

def is_orange(rgb):
    r, g, b = rgb
    return r > 180 and g < 160 and b < 100 and r > g + 40

# Left strip: orange disc must not be clipped off the page.
left_orange = sum(
    1 for y in range(h) for x in range(min(3, w)) if is_orange(px[x, y])
)
if left_orange:
    raise SystemExit(f"FAIL: orange pixels on left edge ({left_orange}) — logo clipped")

# Top-right quadrant should contain the scaled logo disc.
tr_orange = sum(
    1
    for y in range(h // 5)
    for x in range(w * 2 // 3, w)
    if is_orange(px[x, y])
)
if tr_orange < 20:
    raise SystemExit(f"FAIL: no logo in top-right (orange={tr_orange})")

# Mid-page band should not be covered by a full-width stamp.
mid_orange = sum(
    1
    for y in range(h // 3, 2 * h // 3)
    for x in range(w)
    if is_orange(px[x, y])
)
if mid_orange > 50:
    raise SystemExit(f"FAIL: logo covers mid-page content (orange={mid_orange})")

print("PASS: logo scaled into top-right without left-edge clip or mid-page cover")
PY
