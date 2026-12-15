# Laboratory Work 5 — Elapsed-Time Clock and Name Animation

Laboratory work for the **Systemic Programming** course at **Vilnius University Šiauliai Academy**.

**Student:** Md Nahidul Islam  
**Group:** PS24A  
**Environment:** EMU8086, 16-bit DOS assembly

## Task

Display an elapsed-time clock, a total-seconds counter, and an animated name on an 80×25 text screen. Both counters start at zero, and one character of `Md Nahidul Islam` is revealed on each observed system-clock second change.

The display measures elapsed ticks since launch; it does **not** show the current time of day.

## Display and Controls

```text
DIGITAL CLOCK - MD NAHIDUL ISLAM

Elapsed time  :  00:00:00
Seconds passed:  000000
Animated name :

Press ESC to exit.
```

This sketch shows the fields; the program places them at fixed screen coordinates. The clock uses `HH:MM:SS`, and the total counter has six digits with leading zeros. Press **Esc** to exit. Other keys are consumed without stopping the clock.

## Expected Progress

| Observed second changes | Elapsed time | Total seconds | Revealed name prefix |
| --- | --- | --- | --- |
| 0 | `00:00:00` | `000000` | Blank |
| 1 | `00:00:01` | `000001` | `M` |
| 2 | `00:00:02` | `000002` | `Md` |
| 16 | `00:00:16` | `000016` | `Md Nahidul Islam` |
| 17 | `00:00:17` | `000017` | `M` (animation restarts) |
| 60 | `00:01:00` | `000060` | `Md Nahidul I` |

Spaces count as characters, so some ticks produce no new visible letter. After all sixteen characters are revealed, the next tick clears the name field and reveals the first character again. Restarting the program resets both counters and the animation.

## Program Structure

- `watch_time` checks the keyboard without blocking and polls DOS system time.
- `last_second` stores the previous seconds value; a change triggers one update.
- `update_clock` increments ASCII digits with carries at 60 seconds and 60 minutes. The two-digit hour field wraps after `99:59:59`.
- `update_seconds` increments the six-digit decimal counter, wrapping after `999999`.
- `update_name` copies one character into `name_text` or clears the field with `REP STOSB` when the animation restarts.
- `print_at` positions the cursor and prints a `$`-terminated string; `show_values` refreshes the fields.

The loop counts one tick per observed change in DOS's seconds field. It does not measure hundredths or recover missed seconds after an emulator pause or slow update. The first tick occurs at the next system-second boundary, which can be less than a full second after launch.

## Interrupts Used

- DOS `int 21h`: `2Ch` system time, `09h` string output, and `4Ch` termination.
- BIOS `int 10h`: `00h` text-mode reset and `02h` cursor positioning.
- BIOS `int 16h`: `01h` nonblocking key check and `00h` key read.

## Files and Running

Source: [5_lab_work_Islam.asm](./5_lab_work_Islam.asm).

1. Open the source in **EMU8086**, then compile and emulate it.
2. Check the initial zero values and blank name field.
3. Let the program run and compare its progress with the table above.
4. Check the minute carry at `00:01:00`, then press **Esc** to exit.
