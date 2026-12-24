# tigr_ocr_android

OCR for Android screens, written in [Tigr](https://github.com/conkiubebong/Tigr). It returns every
text line of a screenshot with its box, a confidence and the position of each word, so you can tap
a word you searched for. No native library, no model file and no runtime dependency: the weights are
Tigr source, and the model is trained by a Tigr program.

- Vietnamese with full diacritics, ASCII and common symbols.
- Light and dark themes.
- Runs on the phone (arm64 and armv7), where it can fork one worker per core.

## Install

Needs DaoMai 0.2.41 or later.

```powershell
daomai install -y tigr_ocr_android
```

## Use

```python
from tigr_ocr_android import Reader
from tigr_ocr_android.lines import grey_from_pixels
from tigr_ocr_android.search import locate

reader = Reader()
grey = grey_from_pixels(rgba, width, height, 4)
lines = reader.read(grey, width, height)
for line in lines:
    print(line.text, line.left, line.top, line.right, line.bottom)

for match in locate(lines, "cài đặt"):
    print(match.text, match.tap_x(), match.tap_y())   # screen pixels
```

More: [tigr_ocr_android/docs/README.md](tigr_ocr_android/docs/README.md). Files and design:
[tigr_ocr_android/MODULE_MAP.md](tigr_ocr_android/MODULE_MAP.md).

## Measured

Galaxy S21 FE (SM-G990E, arm64), a Settings screen of 1080x2340 with 39 lines, release build:

| Step | Time |
| --- | --- |
| Load the model | 32 ms |
| Grey conversion | 49 ms |
| Find the lines | 108 ms |
| Recognise, 1 worker | 221-224 ms |
| Recognise, 4 to 8 workers | 87-99 ms |
| Unchanged screen (line cache) | 25 ms |

| Check | Result |
| --- | --- |
| 7 real Settings screens of that phone, against `uiautomator dump`: 89 text nodes | 85 read exactly (95.5%), character error rate 0.49% |
| Same screens: tap point of `locate()` for each word of 3 or more letters | 264 of 267 inside the node's bounds |
| Rendered lines with known word positions (PC): 132 words | 129 located, mean edge error 0.23 px, worst 2 px |
| 1,000 rendered lines never trained on (PC) | 91.6% of lines exact, character error rate 0.75% |

The four misread nodes: `100%` read as `100.`, a non-breaking hyphen read as `-`, a plus icon read
as `-`, and a slider icon beside "Media" read as letters. The screens are a small sample from one
phone and one system font, and they were looked at during development, including to choose the
weight precision. Treat the figures as what to expect on ordinary settings screens, not on every app.

The armv7 build gives the same results on the same phone, about twice as slow.

## Model

A small CNN with a CTC decoder, 86,480 parameters. It was trained for 27,000 steps (5.2 million
lines drawn with Android fonts) by the trainer in `tools/train/`, on the CPU of a dual Xeon
E5-2686 v4. The weights are quantised to 7 bits per channel and Huffman coded: 94 KB of source.
The float model and the training checkpoint are attached to the release.

Training needs the `mem` f32 span kernels, which are not in a DaoMai release yet (branch
`claude/simd-f32-span`). Using the module does not.

## Limits

Upright rendered text on a fairly plain background. Not for photographs, handwriting, rotated text
or icons: to find a drawn button such as an X, match its image instead.

## Test

```powershell
.\tests\run_tests.ps1
```
