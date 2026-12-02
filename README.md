<div align="center">

# 📋 Automated Attendance System 

**A lightweight, interactive Bash-based CLI application for managing student attendance from CSV rosters, calculating session durations, and generating detailed daily & individual reports.**

[![Bash](https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Linux](https://img.shields.io/badge/Linux%20%2F%20Unix-FCC624?style=for-the-badge&logo=linux&logoColor=black)](https://www.kernel.org/)
[![CSV](https://img.shields.io/badge/Data-CSV-009688?style=for-the-badge&logo=files&logoColor=white)](#)
[![CLI](https://img.shields.io/badge/Interface-CLI-1f2937?style=for-the-badge&logo=windowsterminal&logoColor=white)](#)

</div>

---

## 🛠️ Tech Stack

![Tech Stack](<img width="100" height="78" alt="image" src="https://github.com/user-attachments/assets/8ca4a56c-c534-4af6-8cd9-a77a2ba58959"/>
)

<img width="1376" height="768" alt="WhatsApp Image 2026-12-02 at 8 16 48 PM" src="https://github.com/user-attachments/assets/258b57e2-b6c6-47d5-b2ab-e951ca2f1a57" />


| Technology / Utility | Purpose in Project |
| :--- | :--- |
| **Bash Shell (`#!/bin/bash`)** | Core scripting language, arrays, loops, functions, and interactive `read` prompts |
| **Linux / Unix CLI (`date`, `mkdir`, `xargs`, `seq`, `printf`, `tee`)** | Timestamps, directory creation, whitespace trimming, formatted output, and dual file/console logging |
| **`bc` (Basic Calculator)** | Floating-point calculation (`scale=2`) for attendance percentage |
| **CSV (Comma-Separated Values)** | Input student roster parsing (`IFS=','`) and structured report exports |
| **Bash Regex (`=~`)** | Strict 24-hour `HH:MM` time format validation (`^([0-1][0-9]\|2[0-3]):[0-5][0-9]$`) |

---

## ✨ Features

- **📂 CSV Roster Import:** Reads student IDs and names from any user-specified `.csv` file (automatically skipping the header row) and verifies file existence.
- **⌨️ Interactive Attendance Entry:** Prompts for Student IDs, validates them against the loaded roster, and records **Login** and **Logout** times.
- **⏱️ Automatic Duration Calculation:** Computes exact attendance duration (`HH:MM`) for each present student, including overnight wrap-around support.
- **✅ Auto Present / Absent Tracking:** Automatically marks unlisted students from the roster as `Absent` with `00:00` duration.
- **📊 Real-Time Statistics:** Computes total students, present count, absent count, and attendance percentage.
- **🗂️ Multi-Level Reporting:** Generates a main daily CSV, a formatted `.txt` summary report, and individual CSV files for every student.

---

## 📁 Project Structure

```text
.
├── code.sh                        # Main Automated Attendance System script
├── Readme.md                      # Project documentation
├── assets/
│   └── tech-stack.jpg             # Tech stack banner image
└── reports/                       # Auto-generated on script execution
    ├── attendance_YYYY-MM-DD.csv  # Main daily attendance report
    ├── summary_YYYY-MM-DD.txt     # Formatted summary report
    └── individual_reports/
        └── <ID>_<Name>_YYYY-MM-DD.csv
```

---

## 🚀 Getting Started

### Prerequisites

- A **Linux / macOS** environment or **WSL / Git Bash** on Windows
- `bash` and standard GNU/Unix utilities (`date`, `bc`, `xargs`, `tee`)

### 1. Prepare Your Student CSV File

Create a `.csv` file (e.g., `students.csv`) in the same directory as `code.sh` with a header row:

```csv
ID,Name
101,Alice Rahman
102,Bob Hasan
103,Charlie Karim
```

### 2. Run the Script

Make the script executable and run it:

```bash
chmod +x code.sh
./code.sh
```

*(Or run directly with `bash code.sh`)*

### 3. Follow the Interactive Prompts

1. **Select CSV File:** Enter the filename (e.g., `students.csv`).
2. **Enter Attendance:**
   - Input a valid **Student ID** from the displayed list.
   - Enter **Login Time** in 24-hour `HH:MM` format (e.g., `09:00`).
   - Enter **Logout Time** in 24-hour `HH:MM` format (e.g., `17:30`).
3. **Finish:** Type `done` (or `DONE`) when all present students are recorded.

---

## 📄 Sample Output

After completion, the script displays a summary in the terminal and saves all reports under `reports/`:

- **Main Report (`reports/attendance_YYYY-MM-DD.csv`):**
  ```csv
  ID,Name,Date,Status,Login_Time,Logout_Time,Duration
  101,Alice Rahman,2026-12-02,Present,09:00,17:30,08:30
  102,Bob Hasan,2026-12-02,Absent,N/A,N/A,00:00
  ```
- **Summary Report (`reports/summary_YYYY-MM-DD.txt`):** Includes date, total/present/absent counts, attendance percentage, and a list of present students with their durations.
- **Individual Reports (`reports/individual_reports/`):** One `.csv` file per student (`ID_Name_Date.csv`).
