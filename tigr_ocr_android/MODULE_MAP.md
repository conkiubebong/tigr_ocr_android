# Module map

| File | Holds |
| --- | --- |
| `__init__.tg` | `Reader`, `TextLine`: the public API and the line cache |
| `lines.tg` | grey conversion, line finding, the strip the network reads |
| `net.tg` | the integer network on SIMD span kernels, CTC decoding with the column of each character |
| `words.tg` | `Word`, word boxes from the columns and the blank runs of the image |
| `search.tg` | `find`, `locate`, `Match` |
| `android/parallel.tg` | forked workers (bionic) |
| `charset.tg` | the classes |
| `weights.tg` | generated: Huffman-coded weights and the layer shifts |

Outside the released package: `tools/train/` (renderer, data, layers, trainer, exporter),
`tests/` (`eval_screens.tg` and `locate_screens.tg` score real screens).

Dependencies on other modules: none. No third-party source code.
