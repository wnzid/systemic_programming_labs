# Laboratory Work 3.2 — Letter Swap Animation

Laboratory work for the **Systemic Programming** course at **Vilnius University Šiauliai Academy**.

**Student:** Md Nahidul Islam  
**Group:** PS24A  
**Environment:** EMU8086, 16-bit DOS assembly

## Task

Display `Md Nahidul` and `Islam` in graphics mode, then animate the exchange of the first and last characters of either word in response to keyboard input. The middle characters stay in place, and the exchanged endpoints are saved in the original character arrays.

The program uses BIOS graphics mode **13h** (320×200 pixels, 256 colors), drawing white character glyphs on black. Positioning uses the mode's **40×25 character cells**, with zero-based rows and columns.

## Controls and Expected Results

| Key | Action | Result after the first swap |
| --- | --- | --- |
| N or n | Animate the name's endpoint exchange | `Md Nahidul` → `ld NahiduM` |
| S or s | Animate the surname's endpoint exchange | `Islam` → `mslaI` |
| E or e | Restore text mode and exit | Return to DOS |

Other keys are ignored. Pressing N or S again exchanges the current endpoints and restores the original corresponding word. Keyboard input is read between animations; an active animation runs to completion before another key is handled.

## Animation

1. Save the first and last characters, then erase their original screen positions.
2. Move the first character right along the row above the word.
3. Move the last character left along the row below the word.
4. Clear each frame's temporary characters before drawing the next frame.
5. Exchange the endpoint bytes in memory and redraw them on the original row.

The name begins at cell `(column 15, row 7)` and the surname at `(column 17, row 16)`. `framedelay` uses counted loops, so animation speed depends on emulator or CPU execution speed.

## Program Structure and Interrupts

- `drawstring` traverses an array with `SI` and `LOOP`.
- `drawchar` uses BIOS `int 10h`, functions `02h` and `09h`, to position and draw one glyph.
- `animateword` handles either array through its address, length, row, and column.
- DOS `int 21h`, function `08h`, reads keys without echo; function `4Ch` exits.
- BIOS `int 10h`, function `00h`, selects graphics mode and restores text mode.

## Files and Running

Source: [3.2_lab_work_Islam.asm](./3.2_lab_work_Islam.asm).

1. Open the source in **EMU8086**, then compile and emulate it.
2. Press **N** once, without Enter, and check the name's animation and resulting text.
3. Press **S** and check the surname's animation and resulting text.
4. Repeat either key to restore that word, then press **E** to exit.
