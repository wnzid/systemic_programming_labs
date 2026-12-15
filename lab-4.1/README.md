# Laboratory Work 4.1 — Create a Directory and Text File

Laboratory work for the **Systemic Programming** course at **Vilnius University Šiauliai Academy**.

**Student:** Md Nahidul Islam  
**Group:** PS24A  
**Environment:** EMU8086, 16-bit DOS assembly

## Task

Read and validate a directory name, create that directory in the current DOS working directory, and create **Nahidul.txt** inside it. Write the student's full name followed by a DOS newline, then close the file.

## Input

Enter **1–8 characters** using only:

- Uppercase or lowercase Latin letters (`A–Z`, `a–z`).
- Digits (`0–9`).
- Underscore (`_`) or hyphen (`-`).

Empty input, longer names, spaces, dots, and path separators are rejected. Invalid input returns to the name prompt. DOS can still reject a name that passes these character checks, for example if the directory already exists or the location cannot be written to.

## Example and Expected Output

In a separate practice location in the DOS/emulator filesystem, enter an unused name such as:

```text
Enter directory name (1-8 letters/numbers): LAB41
Directory and Nahidul.txt created successfully.
```

The resulting structure is:

```text
LAB41/
└── Nahidul.txt
```

The file contains `Md Nahidul Islam` followed by carriage return and line feed (`13,10`), for **18 bytes** in total. The directory is relative to the program's DOS working directory, not the location of the assembly source file.

## Program Structure and DOS Services

| `int 21h` function | Purpose |
| --- | --- |
| `09h` | Display prompts and result messages |
| `0Ah` | Read buffered keyboard input |
| `39h` | Create the directory using a zero-terminated path |
| `3Ch` | Create `Nahidul.txt` and obtain a file handle |
| `40h` | Write the name and newline; check the returned byte count |
| `3Eh` | Close the file |
| `4Ch` | Terminate |

The code validates the name character by character, adds an ASCII zero terminator, and builds `DIRNAME\Nahidul.txt` in `filepath`. It reports separate directory, file-creation, write, and close errors. Filesystem failures end the program rather than returning to the input prompt. A write failure triggers a close attempt, but no rollback removes the newly created directory or incomplete file.

## Files and Running

Source: [4.1_lab_work_Islam.asm](./4.1_lab_work_Islam.asm).

1. Open the source in **EMU8086**, then compile and emulate it.
2. Try invalid input such as an empty line or `BAD NAME` to check validation.
3. Enter an unused valid directory name, such as `LAB41`.
4. From the same DOS working directory, run `TYPE LAB41\Nahidul.txt` to display the saved name.
5. Run again with the same name to check the directory-creation error message.
