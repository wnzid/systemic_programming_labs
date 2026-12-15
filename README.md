<div align="center">

# Systemic Programming Labs

**x86 assembly laboratory work for the Systemic Programming course at Vilnius University Šiauliai Academy.**

`8086 Assembly` · `EMU8086` · `DOS / BIOS interrupts` · `MASM` · `Win32 API`

</div>

This repository contains eleven assembly exercises. Each lab has a README with its task, running instructions, and expected output.

## Labs

| Lab | Topic | Main concepts |
| --- | --- | --- |
| [1.1](lab-1.1/) | Fixed-position text output | ASCII control codes, data blocks, DOS string output |
| [1.2](lab-1.2/) | Flower ring from name and surname | Formatted text, repeating letter sequence, output without loops |
| [2.1](lab-2.1/) | Conditions and loops | Coordinate validation, vertical and horizontal repetition, BIOS cursor positioning |
| [2.2](lab-2.2/) | Coordinate transformations | Five coordinate pairs, arrays, conditional offsets, zero-based screen coordinates |
| [3.1](lab-3.1/) | Bitmap letters in graphics mode | Mode 13h, 5×7 bitmaps, scaled pixels, nested loops |
| [3.2](lab-3.2/) | Letter swap animation | Keyboard controls, character arrays, endpoint swapping, graphics-mode text |
| [4.1](lab-4.1/) | Create a directory and text file | DOS name validation, ASCIIZ paths, file handles, writing and closing files |
| [4.2](lab-4.2/) | Directory operations menu | Create, rename, remove, string copying, error handling and rollback |
| [5](lab-5/) | Elapsed-time clock and name animation | DOS time polling, decimal counters, character reveal, nonblocking keyboard checks |
| [6](Lab6_Islam/) | Coordinate transformations in the Windows console | Irvine32 input, row and column offsets, console cursor positioning |
| [7](7_lab_work_Islam/) | Favorite country selection window | Win32 message loop, radio buttons, confirmation dialog |

## Environment

- **Labs 1.1–5** use the 16-bit DOS small memory model and run in **EMU8086**. They use DOS and BIOS interrupts for input, output, video, timing, and file operations. Labs 3.1 and 3.2 use VGA graphics mode 13h (320×200, 256 colors).
- **Labs 6 and 7** are 32-bit Windows programs. Their Visual Studio projects use MASM, the v145 C++ toolset, and a Windows SDK. Lab 6 includes Irvine32 for console input and output. Lab 7 uses the Win32 API to create a desktop window.

## Running a Lab

1. For labs 1.1–5, open the lab's `.asm` file in **EMU8086**, select **Compile and Emulate**, and run the program. Use a practice directory in the emulator for the file operations in labs 4.1 and 4.2.
2. For labs 6 and 7, open the lab's `.slnx` file in **Visual Studio** with the Desktop development with C++ workload. Select the **x86** solution platform (**Win32** project), build, and run with **Ctrl+F5**.
3. Use the example in the individual README to check the output or try the controls.

## Repository Structure

```text
systemic_programming_labs/
├── .gitignore
├── README.md
├── lab-1.1/
│   ├── 1.1_lab_work_Islam.asm
│   └── README.md
├── lab-1.2/
│   ├── 1.2_lab_work_Islam.asm
│   └── README.md
├── lab-2.1/
│   ├── 2.1_lab_work_Islam.asm
│   └── README.md
├── lab-2.2/
│   ├── 2.2_lab_work_Islam.asm
│   └── README.md
├── lab-3.1/
│   ├── 3.1_lab_work_Islam.asm
│   └── README.md
├── lab-3.2/
│   ├── 3.2_lab_work_Islam.asm
│   └── README.md
├── lab-4.1/
│   ├── 4.1_lab_work_Islam.asm
│   └── README.md
├── lab-4.2/
│   ├── 4.2_lab_work_Islam.asm
│   └── README.md
├── lab-5/
│   ├── 5_lab_work_Islam.asm
│   └── README.md
├── Lab6_Islam/
│   ├── Lab6_Islam.slnx
│   ├── 6_lab_work_Islam.asm
│   └── README.md
└── 7_lab_work_Islam/
    ├── 7_lab_work_Islam.slnx
    ├── 7_lab_work_Islam/
    │   └── 7_lab_work_Islam.asm
    └── README.md
```

The tree shows the source files, solutions, and lab guides. The Windows lab directories also contain their project files, and lab 6 includes the Irvine32 library and headers. Reports, screenshots, and generated build output stay local.

## Course

**Systemic Programming**  
Vilnius University Šiauliai Academy  
Group **PS24A**

## License

No license is currently declared. All rights are reserved by default.
