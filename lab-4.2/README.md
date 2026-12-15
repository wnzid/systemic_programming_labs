# Laboratory Work 4.2 — Directory Operations Menu

Laboratory work for the **Systemic Programming** course at **Vilnius University Šiauliai Academy**.

**Student:** Md Nahidul Islam  
**Group:** PS24A  
**Environment:** EMU8086, 16-bit DOS assembly

## Task and Menu

Provide a repeating menu for creating, renaming, and removing directories using DOS filesystem services.

```text
DIRECTORY OPERATIONS
1 - Clean (remove) directory
2 - Rename directory
3 - Create directory and Islam.txt
4 - End program
Select 1-4:
```

Enter one menu digit followed by Enter. Invalid choices show an error and redisplay the menu. Each operation also returns to the menu after success or failure.

| Option | Input | Behavior |
| --- | --- | --- |
| 1 | Directory path to clean | Try removing an empty directory; otherwise try deleting its `Islam.txt`, then removing the directory |
| 2 | Current directory path and new directory path | Rename using DOS function `56h` |
| 3 | Existing parent path and a new DOS 8.3 directory name | Create the directory and write `Islam.txt` inside it |
| 4 | None | Exit to DOS |

## Paths and File Contents

Paths refer to the **DOS/emulator filesystem**. Use `.` for the current parent directory and backslashes as separators. The parent must already exist. Use DOS-compatible names and paths; the program rejects empty input but does not fully validate path syntax or enforce 8.3 naming rules itself.

The new file is **Islam.txt** and contains exactly **`Md Nahidul`**: ten bytes with no trailing newline. Lab 4.1 instead writes the full name to `Nahidul.txt`.

## Example Session

Use unused names in a separate practice directory:

1. Select **3**, enter parent `.`, and enter directory name `LAB42`.
2. Verify that `LAB42\Islam.txt` contains `Md Nahidul`.
3. Select **2**, enter current path `LAB42`, and new path `LAB42NEW`.
4. Select **1** and enter `LAB42NEW`. Its `Islam.txt` is deleted and the now-empty directory is removed.
5. Select **4** to exit.

## Removal and Error Handling

The clean operation is **not recursive**. It removes an empty directory or attempts to delete the specifically named `Islam.txt` before retrying directory removal. Any file with that name can be deleted, regardless of who created it. If other files or subdirectories remain, directory removal fails, but `Islam.txt` may already have been deleted.

Creation checks for partial writes as well as DOS errors. If creating, writing, or closing the file fails after directory creation, the program attempts to remove the incomplete file and new directory. Rollback is attempted rather than guaranteed.

## Program Structure and DOS Services

- `read_input` reads a DOS input buffer and replaces its final carriage return with an ASCII zero for path calls.
- `copy_path` uses `LODSB` and `STOSB` to build zero-terminated paths. `DS` and `ES` point to the data segment; `CLD` selects forward copying.
- `clean_directory`, `rename_directory`, and `create_directory` implement the menu actions.
- DOS `int 21h` functions: `09h` output, `0Ah` input, `39h` create directory, `3Ah` remove directory, `56h` rename, `3Ch` create file, `40h` write, `3Eh` close, `41h` delete file, and `4Ch` exit.

## Files and Running

1. Open [4.2_lab_work_Islam.asm](./4.2_lab_work_Islam.asm) in **EMU8086** and select **Compile and Emulate**.
2. Run the program and follow the example session above to create, rename, and remove a practice directory.
