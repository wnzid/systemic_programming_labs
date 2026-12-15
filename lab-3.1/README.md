# Laboratory Work 3.1 — Bitmap Letters in Graphics Mode

Laboratory work for the **Systemic Programming** course at **Vilnius University Šiauliai Academy**.

**Student:** Md Nahidul Islam  
**Group:** PS24A  
**Environment:** EMU8086, 16-bit DOS assembly

## Task

Draw the uppercase letters **M, D, N**, taken from the beginning of `Md Nahidul` with the space omitted, using bitmap data, indirect array addressing, and nested drawing loops.

The program switches to BIOS video mode **13h**: 320×200 pixels with 256 colors. Set bits in each 5×7 bitmap are drawn in **light cyan** (color 11) against a black background. Each set bit is expanded into a 5×5 pixel square, giving each letter a nominal size of 25×35 pixels.

## Drawing Data

| Letter | Bitmap rows (decimal) | Intended top-left pixel (x, y) |
| --- | --- | --- |
| M | 17, 27, 21, 21, 17, 17, 17 | (35, 65) |
| D | 30, 17, 17, 17, 17, 17, 30 | (135, 65) |
| N | 17, 25, 25, 21, 19, 19, 17 | (235, 65) |

Bit 4 is the leftmost bitmap pixel. `lettergap = 100` is the distance between letter origins. The source uses both `scalevalue = 5` and literal five-pixel row/column steps, so changing the scale requires updating both.

The rightmost stroke of N begins at x = 255. The pixel loop passes x to the BIOS in `CX`, then clears `BH` to select page zero. Because `BX` also holds the x counter, a five-pixel row there draws at x = 255, 256, 1, 2, and 3. Part of the stroke appears at the left edge of the screen.

## Program Structure

- `patterns` stores seven bitmap rows per letter; `SI` reads them sequentially.
- `nextletter`, `nextrow`, and `nextcolumn` traverse letters and bitmap cells.
- `test al, ah` checks a bitmap bit; a shifted mask selects the next column.
- `pixelrow` and `pixelcolumn` draw each filled square one pixel at a time.
- The full name and `letters` array are declared as data; the rendered shapes come from `patterns`.

## Interrupts Used

- BIOS `int 10h`, `AH = 00h` — select graphics mode 13h and later restore text mode 03h.
- BIOS `int 10h`, `AH = 0Ch` — plot a pixel using `CX` for x and `DX` for y.
- DOS `int 21h`, `AH = 08h` — wait for a key without echo.
- DOS `int 21h`, `AH = 4Ch` — terminate.

## Files and Running

Source: [3.1_lab_work_Islam.asm](./3.1_lab_work_Islam.asm).

1. Open the source in **EMU8086**, then compile and emulate it.
2. Check the three bitmap letters against the intended positions above.
3. Press any key to restore 80×25 text mode and exit.
