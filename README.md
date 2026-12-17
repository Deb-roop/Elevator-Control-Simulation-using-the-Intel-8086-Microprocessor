# Elevator Control Simulation using the Intel 8086 Microprocessor

A menu-driven four-floor elevator (lift) controller implemented in Intel 8086 assembly language (`.COM` format) and verified using **emu8086**.

**Khulna University of Engineering and Technology (KUET)**  
Department of Electronics & Communication Engineering  
Course: Microprocessors & Microcomputers Laboratory (`ECE 2204`)  
Group No: `B-5`

---

## Overview

This project models a sequential four-floor elevator control system in **244 bytes** of 8086 assembly code and data (92 bytes of instructions and 152 bytes of `$`-terminated strings). The current floor is tracked in register `BH` as an ASCII character (`'1'`–`'4'`), user requests are read from the keyboard via DOS interrupt `INT 21h`, and the simulated car steps one floor at a time while reporting every intermediate floor on the console. When the target floor is reached, the arrival message is displayed and the controller returns to its idle prompt.

### Key Features

- **Menu-driven console interface** displaying the current floor and accepting target requests (`1`–`4`) or quit (`q`).
- **ASCII-based state tracking** (`'1'` = `31h` through `'4'` = `34h`), allowing direct comparison (`CMP`), stepping (`INC`/`DEC`), and console display without binary-to-decimal conversion.
- **Input validation** using unsigned jumps (`JB`, `JA`) to silently reject keys outside `1`–`4` (other than lowercase `q`).
- **Step-by-step movement & delay** reporting each floor passed (`UP` or `DOWN`) with a 500-iteration software `LOOP` delay between floors.
- **Compact `.COM` executable** (`org 100h`) fitting code, data, and DOS Program Segment Prefix (PSP) within a single 64 KB segment.

---

## Project Structure

```text
.
├── README.md                        # Project documentation
├── elevator.asm                     # 8086 assembly source code
├── elevator.com                     # Assembled .COM executable (244 bytes)
├── elevator.com.debug               # emu8086 debug symbol file
├── elevator.com.list.txt            # Assembled listing (offsets, machine code, mnemonics)
└── Elevator_Project_Report.pdf.pdf  # Complete open-ended project report
```

## System Architecture & Memory Map

The program uses the `.COM` memory model (`CS = DS = SS = ES`, single 64 KB segment):

| Offset Range | Size | Section | Description |
| :--- | :--- | :--- | :--- |
| `0000h–00FFh` | 256 bytes | PSP | DOS Program Segment Prefix (first two bytes contain `INT 20h`) |
| `0100h–015Bh` | 92 bytes | Code | Entry point (`IP = 0100h`) and elevator control instructions |
| `015Ch–01F3h` | 152 bytes | Data | 5 `$`-terminated message strings (`msg_prompt`, `msg_input`, `msg_up`, `msg_down`, `msg_arrive`) |

### Register Allocation

| Register | Role |
| :--- | :--- |
| `BH` | Current floor of the elevator car (ASCII `'1'`–`'4'`; initialized to `'1'`) |
| `BL` | Requested (target) floor copied from `AL` |
| `AH` | DOS `INT 21h` function selector (`01h`, `02h`, or `09h`) |
| `AL` | Character returned by keyboard input (`AH = 01h`) |
| `DL` | Character to print on the console (`AH = 02h`) |
| `DX` | Offset of `$`-terminated string to print (`AH = 09h`) |
| `CX` | Software delay loop counter (loaded with `500`) |
| `FLAGS` | `ZF`, `SF`, `CF`, `OF` updated by `CMP` and tested by `JE`, `JB`, `JA`, `JL` |

### DOS Interrupt Services (`INT 21h`)

| `AH` | Function | Input / Output | Purpose |
| :--- | :--- | :--- | :--- |
| `01h` | Read character with echo | Returns ASCII code in `AL` | Reads requested floor or `q` |
| `02h` | Display single character | `DL` = character | Prints current/reached floor number |
| `09h` | Display string | `DS:DX` = `$`-terminated string | Prints prompts and status messages |

---

## Algorithm

1. Initialize `BH = '1'` (elevator starts at floor 1).
2. Display the prompt with the current floor (`BH`) and wait for a key press; copy `AL` to `BL`.
3. If `BL = 'q'`, terminate the program via `RET`.
4. If `BL < '1'` or `BL > '4'`, ignore the input and return to step 2.
5. Compare `BH` with `BL`. If equal, jump to step 8.
6. If `BH < BL`, display `Moving UP...` and execute `INC BH`; otherwise display `Moving DOWN...` and execute `DEC BH`.
7. Display the reached floor, execute the 500-iteration `LOOP` delay, and return to step 5.
8. Display `* ARRIVED! Doors opening *` and return to step 2.

---

## Requirements & How to Run

### Requirements

- **OS:** Microsoft Windows
- **Emulator / Assembler:** [emu8086](https://emu8086.com/) (tested with assembler version **4.08**)
- No physical 8086 trainer kit is required.

### Running in emu8086

1. Open **emu8086** on Windows.
2. Open `elevator.asm` in the editor (or load the pre-assembled `elevator.com`).
3. Click **Emulate** (if opening `elevator.asm`, this assembles the `.COM` executable automatically).
4. Click **Run** to launch the emulator console window.
5. Press keys `1`, `2`, `3`, or `4` to request a floor, or press lowercase `q` to exit.

### Example Console Output

```text
[ELEVATOR - Floor 1] Select (1-4, q to quit): 3
 ^ Moving UP... reached floor 2
 ^ Moving UP... reached floor 3
 * ARRIVED! Doors opening *

[ELEVATOR - Floor 3] Select (1-4, q to quit):
```

---

## Verification & Test Results

All seven functional test cases passed as expected in `emu8086`:

| No. | Start Floor | Key Pressed | Expected Behaviour | Observed Result |
| :---: | :---: | :---: | :--- | :--- |
| 1 | 1 | `3` | Moves up through 2 and 3, then doors open | Passed; stops at floor 3 |
| 2 | 1 | `4` | Moves up through 2, 3, and 4, then doors open | Passed; stops at floor 4 |
| 3 | 4 | `2` | Moves down through 3 and 2, then doors open | Passed; stops at floor 2 |
| 4 | 2 | `1` | Moves down to 1, then doors open | Passed; stops at floor 1 |
| 5 | 1 | `1` | No movement; doors open immediately | Passed; no move message |
| 6 | Any | `9`, `x`, `a` | Key rejected; prompt displayed again | Passed; no movement |
| 7 | Any | `q` | Program terminates | Passed; returns to DOS |

### Delay & Timing Analysis

Each floor transition executes a tight `LOOP` delay with `N = 500` iterations:

```text
T_delay ≈ [4 + 17(N - 1) + 5] / f_clk
```

For `N = 500`, this produces **8,492 clock cycles per floor** (~1.7 ms at 5 MHz on an original Intel 8086). Total delay iterations across a trip match the theoretical formula `500 × |BL − BH|`:

| Start Floor | Target Floor | Moves (Theory = Observed) | Delay Iterations (Theory = Observed) |
| :---: | :---: | :---: | :---: |
| 1 | 1 | 0 | 0 |
| 2 | 1 | 1 | 500 |
| 1 | 3 | 2 | 1000 |
| 1 | 4 | 3 | 1500 |
| 4 | 2 | 2 | 1000 |

---

## Limitations

- **Short software delay:** A single 16-bit `LOOP` counter (`CX = 500`) only produces ~1.7 ms per floor at 5 MHz (and varies with emulation speed), which marks the sequence of events rather than realistic elevator travel time.
- **Case-sensitive quit & silent rejection:** Only lowercase `q` exits the program; uppercase `Q` and other invalid keys are echoed and silently ignored without an error message.
- **Single-request operation:** No request queue is maintained, and new requests cannot be entered while the car is moving.
- **ASCII comparison constraints:** Floor validation uses unsigned jumps (`JB`/`JA`), while direction selection uses signed `JL` (safe for ASCII codes `31h`–`34h`).
- **Software-only simulation:** Physical floor sensors, motor drives, door timing, overload detection, and emergency-stop logic are not modeled.

---

## Future Improvements

- Replace the single software loop with the BIOS timer tick (`INT 1Ah`) or nested loops for realistic multi-second delays.
- Implement a memory-based request queue to serve multiple floor calls in the direction of travel.
- Interface the 8086 with an **8255A Programmable Peripheral Interface (PPI)** to connect physical push-buttons, LEDs/seven-segment floor indicators, and a stepper motor.
- Add door open/close timing, overload and emergency-stop inputs, and multi-digit support for more floors.

---

##
