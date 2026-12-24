# tigr_ocr_android

## Contents

- [Read a screen](#read-a-screen)
- [Where a word is](#where-a-word-is)
- [Several cores](#several-cores)
- [Limits](#limits)
- [Train the model](#train-the-model)

Needs DaoMai 0.2.41 or later (`mem` SIMD span kernels) to build.

## Read a screen

A grey image is a `bytearray` with one byte per pixel.

```python
from tigr_ocr_android import Reader
from tigr_ocr_android.lines import grey_from_pixels

reader = Reader()                                  # loads the model once
grey = grey_from_pixels(rgba, width, height, 4)    # or 3 channels
for line in reader.read(grey, width, height):
    print(line.text, line.left, line.top, line.right, line.bottom, line.confidence)
    for word in line.words:
        print("  ", word.text, word.left, word.right)
```

All coordinates are pixels of the image you passed. If you cropped the screen, add the crop's
corner. `reader.read_box(grey, width, height, Box(l, t, r, b))` reads one line you located yourself.

## Where a word is

```python
from tigr_ocr_android.search import locate

for match in locate(lines, "Cài đặt"):
    print(match.text, match.left, match.top, match.right, match.bottom)
    tap(match.tap_x(), match.tap_y())
```

`locate` returns the box of the words that hold the text, not of the whole line. Case is ignored and
one wrong character is accepted for every eight; `locate(lines, "OK", True)` needs the whole line to
equal it. `find` (same arguments) returns the lines. A query that is part of a word returns that word.

## Several cores

```python
from tigr_ocr_android.android.parallel import read_screen

lines = read_screen(reader, grey, width, height)   # one forked worker per core, up to eight
```

Android only. Lines already read are cached, so an unchanged screen costs almost nothing.

## Limits

- Text on Android screens: upright, on a fairly plain background. Not for photographs,
  handwriting, rotated text or icons; find buttons such as a drawn X by image matching instead.
- Look-alikes (`l`, `I`, `1`; `O`, `0`; the case of `o v w z`) depend on the font and may be confused.
- Characters: ASCII, Vietnamese, and `… • · – — “ ” ‘ ’ ₫ € £ ° × ÷ ± → ← ↑ ↓ ✓ © ® ™ « »`.

## Train the model

Everything is Tigr. The trainer runs on a Windows x64 PC (it draws text with GDI). Put Android
`.ttf` fonts in `work/fonts`, and list text files to take English words from in `work/corpus.txt`,
one path per line. Building the trainer needs the `mem` f32 span kernels.

```powershell
daomai build tools/train/train.tg --release --path tools/train --path . -o work/train.exe
work/train.exe --fonts work/fonts --corpus work/corpus.txt --steps 27000 --workers 48 --batch 4
work/train.exe ... --resume                      # continue from work/model.ckpt
daomai build tools/train/export.tg --release --path tools/train --path . -o work/export.exe
work/export.exe --fonts work/fonts --corpus work/corpus.txt --report    # CER and size at 8..5 bits
work/export.exe --fonts work/fonts --corpus work/corpus.txt --bits 7    # writes weights.tg
```
