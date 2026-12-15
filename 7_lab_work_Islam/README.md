# Laboratory Work 7 — Favorite Country Selection Window

Laboratory work for the **Systemic Programming** course at **Vilnius University Šiauliai Academy**.

**Student:** Md Nahidul Islam  
**Group:** PS24A  
**Environment:** Visual Studio, 32-bit MASM, Win32 API

## Task

Create a **Favorite Country** window with seven radio buttons and a **Confirm** button. The choices are Bangladesh, Lithuania, Germany, Japan, Canada, Italy, and Australia. The window starts with all choices clear. Selecting a country clears the previous selection.

## Controls and Expected Output

| Action | Expected result |
| --- | --- |
| Click **Confirm** before choosing a country | A **Warning** dialog displays `Please select a country first.` |
| Select **Lithuania** and click **Confirm** | A **Selected Country** dialog displays `Your favorite country is: Lithuania` |
| Dismiss the dialog, select **Japan**, and confirm again | The dialog now displays `Your favorite country is: Japan` |
| Close the main window | The application exits |

## Program Structure

- `start` registers the window class, creates the main window, and dispatches messages to `WndProc`.
- On `WM_CREATE`, the window procedure uses the `countries` array to create seven radio buttons with consecutive control IDs.
- On `WM_COMMAND` from **Confirm**, it calls `IsDlgButtonChecked` to find the selection and `MessageBoxA` to display the result.
- On `WM_DESTROY`, it calls `PostQuitMessage` to end the message loop.

## Files and Running

1. Open [7_lab_work_Islam.slnx](./7_lab_work_Islam.slnx) in **Visual Studio** with the Desktop development with C++ workload, v145 toolset, and Windows SDK installed.
2. Select the **x86** solution platform and build the **Win32** project. The linker uses the Windows subsystem and the SDK libraries `kernel32.lib` and `user32.lib`.
3. Run with **Ctrl+F5** and try the actions in the table above.

The window procedure and control definitions are in [7_lab_work_Islam.asm](./7_lab_work_Islam/7_lab_work_Islam.asm).
