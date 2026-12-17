<div align="center">

# Smart Parking Management System

### A menu-driven parking manager written in pure 8086 Assembly Language

[![Language](https://img.shields.io/badge/Language-8086%20Assembly-blue?style=for-the-badge)](#)
[![Emulator](https://img.shields.io/badge/Runs%20on-EMU8086-orange?style=for-the-badge)](#getting-started)
[![Format](https://img.shields.io/badge/Format-.COM%20(ORG%20100h)-lightgrey?style=for-the-badge)](#program-architecture)
[![Tests](https://img.shields.io/badge/Test%20Cases-7%2F7%20Passing-brightgreen?style=for-the-badge)](#testing)

**Computer Architecture Lab · Complex Computing Problem (CCP) Project**
Bahria University · Department of Computer Science

[Features](#features) •
[Demo](#demo) •
[Getting Started](#getting-started) •
[Architecture](#program-architecture) •
[Testing](#testing) •
[Concepts](#8086-concepts-used)

</div>

## About

A parking area needs a simple computerized system to manage vehicle entry and exit. Manual handling causes wrong slot counts and fee mistakes.

This project solves that with a **menu-driven Smart Parking Management System written entirely in 8086 Assembly Language**. It tracks a 10-slot parking area, admits and releases Cars and Bikes, calculates fixed parking charges, and shows the live parking status. All of it runs through keyboard input and console output with DOS `INT 21h` services.

> **Software-only project:** no sensors, LEDs, 8255 PPI or external hardware are needed. Everything runs inside the EMU8086 emulator.

## Features

| Feature | Details |
|---|---|
| **Vehicle Entry** | Accepts a Car or Bike, checks capacity, allocates a slot and shows the updated status |
| **Vehicle Exit** | Releases a slot and calculates the fee: **Car = Rs. 100**, **Bike = Rs. 50** |
| **Parking Status** | Displays total capacity, occupied slots and available slots |
| **Fee Rules** | Shows the fixed parking charges for each category |
| **Menu Loop** | The menu returns after every operation until the user chooses Exit |
| **Input Validation** | Rejects invalid menu keys and invalid vehicle categories |
| **Boundary Protection** | The occupied count can never go below **0** or above **10** |
| **Multi-digit Output** | A custom decimal routine prints 10, 50 and 100 correctly |

## Demo

```text
==========================================
      SMART PARKING MANAGEMENT SYSTEM
==========================================
  1) Vehicle Entry
  2) Vehicle Exit
  3) View Parking Status
  4) View Fee Rules
  5) Exit
------------------------------------------
Enter your choice (1-5): 1
--- VEHICLE ENTRY ---
Enter vehicle category (C = Car, B = Bike): C
Car entered successfully. Slot allocated.
--- PARKING STATUS ---
Total Capacity  : 10
Occupied Slots  : 1
Available Slots : 9

Press any key to return to the menu...
```

```text
Enter your choice (1-5): 2
--- VEHICLE EXIT ---
Enter vehicle category (C = Car, B = Bike): C
Car exited successfully. Slot released.
Parking Fee: Rs. 100
--- PARKING STATUS ---
Total Capacity  : 10
Occupied Slots  : 0
Available Slots : 10
```

<!--
### Screenshots
Add your EMU8086 screenshots to the screenshots/ folder, then uncomment this block.

| Program Start | Vehicle Entry | Parking Full |
|:-:|:-:|:-:|
| ![Start](screenshots/01-status-start.png) | ![Entry](screenshots/02-car-entry.png) | ![Full](screenshots/04-parking-full.png) |
-->

## Getting Started

### Prerequisites

- **EMU8086** (8086 microprocessor emulator) on Windows
- That's it. No other tools or libraries.

### Run the program

```text
1. Clone or download this repository
2. Open EMU8086  →  File  →  Open  →  select PARKING.ASM
3. Click  [compile]   → confirm "assembled successfully"
4. Click  [emulate]   → the emulator window opens
5. Click  [run]       → the menu appears in the emulator screen
6. Click inside the emulator screen and press single keys (no Enter needed)
```

> **Tip:** If output appears slowly, set the emulator's **step delay** to `0 ms`.
> Open **view → variables** in the emulator to watch `OCCUPIED`, `AVAILABLE` and `FEE` change live.

### Controls

| Context | Key | Action |
|---|:-:|---|
| Main menu | `1` | Vehicle Entry |
| Main menu | `2` | Vehicle Exit |
| Main menu | `3` | View Parking Status |
| Main menu | `4` | View Fee Rules |
| Main menu | `5` | Exit program |
| Category prompt | `C` / `c` | Car |
| Category prompt | `B` / `b` | Bike |
| After any operation | any key | Return to menu |

## Program Architecture

### System block diagram

```mermaid
flowchart LR
    A[Keyboard Input<br/>INT 21h · 01h] --> B[8086 Assembly Program<br/>menu + validation]
    B --> C[(Memory / Registers<br/>OCCUPIED · FEE · ...)]
    B --> D[🅿Slot & Fee Processing<br/>INC · DEC · SUB]
    D --> E[Console Output<br/>INT 21h · 02h / 09h]
```

### Main menu flow

```mermaid
flowchart TD
    S([Start]) --> I[TOTAL = 10, OCCUPIED = 0, AVAILABLE = 10]
    I --> M[Display menu, read choice]
    M --> Q{Choice?}
    Q -- 1 --> EN[Vehicle Entry]
    Q -- 2 --> EX[Vehicle Exit]
    Q -- 3 --> ST[Show Status]
    Q -- 4 --> FR[Show Fee Rules]
    Q -- other --> IV[Invalid choice message]
    Q -- 5 --> BY[Goodbye · INT 21h 4Ch]
    EN & EX & ST & FR & IV --> P[Press any key]
    P --> M
    BY --> E([End])
```

### Entry and exit logic

```mermaid
flowchart TD
    subgraph ENTRY [Vehicle Entry]
        A1[Read category] --> A2{Valid C/B?}
        A2 -- no --> A3[Invalid category · no change]
        A2 -- yes --> A4{"OCCUPIED < 10?"}
        A4 -- no --> A5[Parking Full! · stays 10]
        A4 -- yes --> A6[INC OCCUPIED] --> A7[Show updated status]
    end
    subgraph EXIT [Vehicle Exit]
        B1[Read category] --> B2{Valid C/B?}
        B2 -- no --> B3[Invalid category · no change]
        B2 -- yes --> B4{"OCCUPIED > 0?"}
        B4 -- no --> B5[Parking empty! · stays 0]
        B4 -- yes --> B6[DEC OCCUPIED<br/>Fee: Car 100 / Bike 50] --> B7[Show fee + status]
    end
```

### Code structure

| Label / Procedure | Responsibility |
|---|---|
| `START` | Sets `DS = CS` and initializes all parking variables |
| `MAIN_MENU` | Prints the menu, reads and dispatches the user's choice |
| `INVALID_CHOICE` | Handles any key other than 1 to 5 |
| `VEHICLE_ENTRY` | Validates the category, checks capacity, increments the count |
| `VEHICLE_EXIT` | Validates the category, checks for parked vehicles, decrements the count, shows the fee |
| `VIEW_STATUS` / `VIEW_FEES` | Menu options 3 and 4 |
| `RETURN_MENU` | Waits for a key, then loops back to `MAIN_MENU` |
| `EXIT_PROGRAM` | Prints the goodbye message and terminates (`INT 21h`, `AH = 4Ch`) |
| `PRINT_STR` *(proc)* | Prints a `$`-terminated string at `DS:DX` |
| `PRINT_NL` *(proc)* | Prints a carriage return + line feed |
| `READ_CATEGORY` *(proc)* | Reads C/B, returns `'C'`, `'B'` or `0` (invalid) in `AL` |
| `SHOW_STATUS` *(proc)* | Calculates `AVAILABLE = TOTAL − OCCUPIED` and prints all three counts |
| `PRINT_NUM` *(proc)* | Prints an unsigned 16-bit number in decimal |
### Memory variables

| Variable | Type | Initial | Purpose |
|---|:-:|:-:|---|
| `TOTAL_SLOTS` | `DB` | 10 | Total parking capacity |
| `OCCUPIED` | `DB` | 0 | Occupied slots, always 0 to 10 |
| `AVAILABLE` | `DB` | 10 | `TOTAL_SLOTS − OCCUPIED`, recalculated on every display |
| `CATEGORY` | `DB` | 0 | `'C'` = Car, `'B'` = Bike |
| `CHOICE` | `DB` | 0 | Last menu key pressed |
| `CAR_FEE` | `DW` | 100 | Car charge (Rs.) |
| `BIKE_FEE` | `DW` | 50 | Bike charge (Rs.) |
| `FEE` | `DW` | 0 | Fee charged on the latest exit |

## Testing

All seven test cases from the project brief pass, along with additional validation checks.

| # | Test Case | Input | Expected Result | Status |
|:-:|---|---|---|:-:|
| 1 | View status at program start | `3` | Total = 10, Occupied = 0, Available = 10 | Pass |
| 2 | Enter a Car | `1` → `C` | Occupied increases by 1, Available decreases by 1 | Pass |
| 3 | Fill all 10 slots, then try again | `1` × 11 | 11th entry rejected with **"Parking Full"**; stays 10 | Pass |
| 4 | Exit a Car | `2` → `C` | Fee = **Rs. 100**; Occupied decreases by 1 | Pass |
| 5 | Exit a Bike | `2` → `B` | Fee = **Rs. 50**; Occupied decreases by 1 | Pass |
| 6 | Exit when the lot is empty | `2` → `C` | Exit rejected; count stays 0 | Pass |
| 7 | Invalid menu option | `9` | Invalid choice message; menu returns | Pass |

<details>
<summary><b>Additional validation tests</b></summary>

| Test | Input | Expected Result | Status |
|---|---|---|:-:|
| Invalid category on entry | `1` → `X` | Error message, no change | Pass |
| Invalid category on exit | `2` → `Z` | Error message, no fee, no change | Pass |
| Lower-case categories | `c` / `b` | Accepted as Car / Bike | Pass |
| Repeated exits down to 0, then once more | `2` → `B` (repeat) | Stops at 0; extra exit rejected | Pass |
| Fee rules display | `4` | Car = Rs. 100, Bike = Rs. 50 | Pass |
| Every option returns to the menu | `1` to `4`, invalid | Menu reappears each time | Pass |
| Clean termination | `5` | Goodbye message; program ends | Pass |

</details>

**Invariant guaranteed at all times:**

```text
0 ≤ OCCUPIED ≤ 10        and        AVAILABLE = 10 − OCCUPIED
```

## 8086 Concepts Used

### DOS interrupt services (`INT 21h`)

| `AH` | Service | Used for |
|:-:|---|---|
| `01h` | Read key with echo → `AL` | Menu choice and vehicle category |
| `02h` | Print character in `DL` | Printing digits of numbers |
| `07h` | Read key without echo | "Press any key to return to the menu" |
| `09h` | Print `$`-terminated string at `DS:DX` | All messages and the menu |
| `4Ch` | Terminate program | Option 5 (Exit) |
### Registers

| Register | Role in this program |
|:-:|---|
| `AH` | Selects the DOS service before `INT 21h` |
| `AL` | Holds the key pressed; working byte for comparisons |
| `AX` | Number to print; dividend for `DIV` |
| `BX` | Divisor `10` in `PRINT_NUM` |
| `CX` | Digit counter for the `LOOP` instruction |
| `DX` | String address for `09h`; remainder after `DIV`; `DL` = character for `02h` |
### Instructions at a glance

| Category | Instructions | Where |
|---|---|---|
| **Arithmetic** | `INC`, `DEC`, `SUB`, `ADD`, `DIV` | Slot counting, available-slot calculation, decimal conversion |
| **Comparison** | `CMP` | Menu dispatch, capacity checks, category validation |
| **Conditional jumps** | `JE`, `JNE`, `JB`, `JA` | Decisions; `JB` / `JA` are unsigned, which suits counts |
| **Loops** | `JMP` (menu loop), `LOOP` (digit printing) | Repeating menu; printing multi-digit numbers |
| **Procedures** | `CALL`, `RET`, `PUSH`, `POP` | Reusable routines that preserve the caller's registers |
### How decimal printing works

The `PRINT_NUM` routine converts a binary value into decimal text with a divide-and-stack technique:

```text
100 ÷ 10 = 10  remainder 0   → PUSH 0
 10 ÷ 10 =  1  remainder 0   → PUSH 0
  1 ÷ 10 =  0  remainder 1   → PUSH 1
POP → '1'  POP → '0'  POP → '0'      →   prints "100"
```

The stack is last-in, first-out, so the digits come out in the correct order.

## Repository Structure

```text
smart-parking-8086/
    PARKING.ASM              Complete, commented 8086 source code
    README.md                Project documentation (this file)
    docs/
        Project_Report.pdf   Full project report
    screenshots/             EMU8086 execution screenshots
```

## Design Notes

- **`.COM` format:** `ORG 100h` is used because DOS loads `.COM` programs at offset `100h`, after the 256-byte Program Segment Prefix.
- **Jump range:** 8086 conditional jumps reach only −128 to +127 bytes. Menu dispatch therefore uses `JNE` to the next check plus an unconditional `JMP` to each handler.
- **Saving the choice:** DOS service `09h` modifies `AL`, so the menu choice is saved to memory and reloaded before it is compared.
- **Scope:** As the brief specifies, the system tracks a single occupied-slot count. The category selects the confirmation message on entry and the fee on exit. It does not keep individual vehicle records.

## Learning Outcomes

- Mapping a real-world problem onto registers, memory variables and low-level control flow
- Console I/O through DOS software interrupts
- Building safe boundary checks with `CMP` and unsigned conditional jumps
- Converting binary values to decimal text using `DIV` and the stack
- Writing reusable procedures that preserve register state

<div align="center">

### Author

**Ali Waqar Zafar** · Enrollment No. `01-XXXXXX-268`
Computer Architecture Lab · Bahria University
Course Instructor: **Fawad Rahim**

<sub>Built with 8086 Assembly · Tested in EMU8086</sub>

*If you found this project helpful, consider giving it a star!*

</div>
