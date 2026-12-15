# Laboratory Work 6 — Coordinate Transformations in the Windows Console

Laboratory work for the **Systemic Programming** course at **Vilnius University Šiauliai Academy**.

**Student:** Md Nahidul Islam  
**Group:** PS24A  
**Environment:** Visual Studio, 32-bit MASM, Irvine32

## Task

Read five coordinate pairs, add a different offset to each pair, and display `Islam` at each resulting console position. The prompts use **x for the row** and **y for the column**. Both start at zero.

## Input and Expected Output

Enter one digit from **0 to 9** and press **Enter** at each prompt. The program asks for the same value again if the line is empty, contains several characters, or contains a nondigit. After the fifth pair, it clears the console and prints the surname at the five calculated positions.

| Pair | Example input (row, column) | Offset (row, column) | Output (row, column) |
| --- | --- | --- | --- |
| 1 | (1, 1) | (0, 10) | (1, 11) |
| 2 | (2, 2) | (5, 0) | (7, 2) |
| 3 | (3, 3) | (0, 0) | (3, 3) |
| 4 | (4, 4) | (0, 15) | (4, 19) |
| 5 | (5, 5) | (20, 10) | (25, 15) |

For the first pair, the `I` appears on the second console line in the twelfth column. If two results overlap, the later surname can overwrite part of the earlier one.

## Program Structure

- `read_digit` checks the length returned by Irvine32's `ReadString` and converts one ASCII digit into a number.
- `print_loop` adds `row_offsets` and `col_offsets` to the stored values. It passes the row in `DH` and column in `DL` to `Gotoxy`, then calls `WriteString`.
- The program requests an 80×40 console buffer and a 33-row window. It places the exit prompt on zero-based row 32 and waits for a key.

## Files and Running

1. Open [Lab6_Islam.slnx](./Lab6_Islam.slnx) in **Visual Studio** with the Desktop development with C++ workload, v145 toolset, and Windows SDK installed.
2. Select the **x86** solution platform and build the **Win32** project. The project reads the Irvine32 headers and library from its own directory.
3. Run with **Ctrl+F5**, enter the example pairs, and check the five positions. Press any key at the exit prompt.

The coordinate arrays and console routines are in [6_lab_work_Islam.asm](./6_lab_work_Islam.asm).
