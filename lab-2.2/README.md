# Laboratory Work 2.2 — Coordinate Transformations

Laboratory work for the **Systemic Programming** course at **Vilnius University Šiauliai Academy**.

**Student:** Md Nahidul Islam  
**Group:** PS24A  
**Environment:** EMU8086, 16-bit DOS assembly

## Task

Read five pairs of single-digit coordinates, apply a different transformation to each pair, and print the surname `Islam` at each resulting position. The program uses arrays, conditions, and loops.

`x` is the column and `y` is the row. Both input and BIOS output coordinates are **zero-based**. The Windows version of the exercise asks for the row first. See [lab 6](../Lab6_Islam/).

## Input and Transformations

Enter one digit from **0 to 9**, followed by Enter, for each `x` and `y` prompt. Empty or nondigit input is rejected and the same value is requested again. After all ten values are accepted, the screen is cleared to 80×25 text mode.

| Pair | Final x (column) | Final y (row) |
| --- | --- | --- |
| 1 | x | y + 10 |
| 2 | x + 5 | y |
| 3 | x | y |
| 4 | x | y + 15 |
| 5 | x + 20 | y + 10 |

All transformed positions and the five-character surname fit within the text screen. If positions overlap, later output can overwrite earlier text.

## Example

| Pair | Entered (x, y) | Output (column, row), zero-based |
| --- | --- | --- |
| 1 | (1, 1) | (1, 11) |
| 2 | (2, 2) | (7, 2) |
| 3 | (3, 3) | (3, 3) |
| 4 | (4, 4) | (4, 19) |
| 5 | (5, 5) | (25, 15) |

For example, `(1, 11)` means the second column of the twelfth screen row. Each position contains `Islam`.

## Program Structure and Interrupts

- `xcoords` and `ycoords` store the five coordinate pairs.
- `readdigit` reads buffered input and returns a digit's numeric value.
- `readpairs` collects input; `printloop` selects and applies the offsets.
- `setcursor` passes the column in `DL` and row in `DH` to BIOS.
- `studentsurname` is printed five times. `studentname` is declared but not displayed.
- DOS `int 21h`: `09h` string output, `02h` pair-number output, `0Ah` buffered input, and `4Ch` termination.
- BIOS `int 10h`: `00h` text-mode reset and `02h` cursor positioning.

## Files and Running

Source: [2.2_lab_work_Islam.asm](./2.2_lab_work_Islam.asm).

1. Open the source in **EMU8086**, then compile and emulate it.
2. Enter the five `(x, y)` pairs, one digit per prompt.
3. After the screen clears, check the surname positions against the table above.
