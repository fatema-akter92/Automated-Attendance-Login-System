#!/bin/bash

#==================================================
# Automated Attendance System using linus
#==================================================

echo ""
echo "╔════════════════════════════════════════════════════════════════════════════════╗"
echo "║          WELCOME TO OUR AUTOMATED ATTENDANCE SYSTEM                            ║"
echo "║    (CSV Files + Student Entry + Auto Present/Absent Count)                     ║"
echo "╚════════════════════════════════════════════════════════════════════════════════╝"
echo ""

DATE=$(TZ="Asia/Dhaka" date +"%Y-%m-%d")
TIME=$(TZ="Asia/Dhaka" date +"%I:%M %p")

echo "Date: $DATE | Time: $TIME"
echo ""

#==================================================
# STEP 1: GET CSV FILE NAME FROM USER
#==================================================

echo "════════════════════════════════════════════════════════════════════════════════"
echo "STEP 1: CSV File Selection"
echo "════════════════════════════════════════════════════════════════════════════════"
echo ""

while true; do
    read -p " Enter CSV file name (with .csv extension): " CSV_FILE
    CSV_FILE=$(echo "$CSV_FILE" | xargs)
    
    if [ -z "$CSV_FILE" ]; then
        echo " File name cannot be empty!"
continue
    fi
    
    if [ ! -f "$CSV_FILE" ]; then
        echo " File not found: $CSV_FILE"
        echo "   Make sure the file is in the current folder."
        continue
    fi
    
    echo " File found: $CSV_FILE"
    break
done

echo ""

#==================================================
# STEP 2: READ STUDENTS FROM CSV FILE
#==================================================

echo "════════════════════════════════════════════════════════════════════════════════"
echo "Reading students from CSV file..."
echo "════════════════════════════════════════════════════════════════════════════════"
echo ""

declare -a STUDENT_IDS
declare -a STUDENT_NAMES
declare -a ALL_STUDENTS

row=0
while IFS=',' read -r id name; do
    # Skip header row
    if [ $row -eq 0 ]; then
row=$((row + 1))
        continue
    fi
    
   
    id=$(echo "$id" | xargs)
    name=$(echo "$name" | xargs)
    
    STUDENT_IDS[$row]=$id
    STUDENT_NAMES[$row]=$name
    ALL_STUDENTS[$row]="$id - $name"
    
    row=$((row + 1))
done < "$CSV_FILE"

TOTAL=$((row - 1))

echo "✓ Total Students Loaded: $TOTAL"
echo ""
echo "Student List:"
echo ""

for i in $(seq 1 $TOTAL); do
    printf "  %3d) %-20s - %s\n" "$i" "${STUDENT_IDS[$i]}" "${STUDENT_NAMES[$i]}"
done

echo ""
echo "════════════════════════════════════════════════════════════════════════════════"
echo ""

#==================================================
# STEP 3: CREATE REPORTS DIRECTORY
#==================================================

if [ ! -d "reports" ]; then
    mkdir -p "reports/individual_reports"
    echo "✓ Created reports directory"
fi

#==================================================
# STEP 4: TAKE ATTENDANCE INPUT
#==================================================

echo "════════════════════════════════════════════════════════════════════════════════"
echo "STEP 2: Student Attendance Entry"
echo "════════════════════════════════════════════════════════════════════════════════"
echo ""
echo "Instructions:"
echo "  • For each student, enter their ID, login time, and logout time"
echo "  • Time format: HH:MM (24-hour, 09:00, 14:30)"
echo "  • When done with a student, system will ask if more students present"
echo "  • Type 'done' when finished entering all students"
echo ""
echo "════════════════════════════════════════════════════════════════════════════════"
echo ""

declare -a PRESENT_IDS
declare -a PRESENT_NAMES
declare -a LOGIN_TIMES
declare -a LOGOUT_TIMES
PRESENT_COUNT=0

while true; do
    echo ""
read -p " Enter Student ID (or 'done' to finish): " STU_ID
    STU_ID=$(echo "$STU_ID" | xargs)
    
    # Check if user wants to finish
    if [ "$STU_ID" = "done" ] || [ "$STU_ID" = "DONE" ]; then
        echo ""
        echo "✓ Data entry finished!"
        break
    fi
    
    if [ -z "$STU_ID" ]; then
        echo " ID cannot be empty!"
        continue
    fi
    
    # Check if ID exists in students file
    found=false
    student_idx=0
    for ((j=1; j<=TOTAL; j++)); do
        if [ "${STUDENT_IDS[$j]}" = "$STU_ID" ]; then
            found=true
            student_idx=$j
            break
        fi
    done
    
    if [ "$found" = false ]; then
        echo " Student ID not found! Please check the student list above."
        continue
    fi

echo "✓ Found: ${STUDENT_NAMES[$student_idx]}"
    
    # Get Login Time
    while true; do
        read -p " Enter Login Time (HH:MM): " LOGIN_TIME
        LOGIN_TIME=$(echo "$LOGIN_TIME" | xargs)

        if [[ $LOGIN_TIME =~ ^([0-1][0-9]|2[0-3]):[0-5][0-9]$ ]]; then
            break
        else
            echo " Invalid format! Use HH:MM (e.g., 09:00)"
        fi
    done
    
    # Get Logout Time
    while true; do
        read -p " Enter Logout Time (HH:MM): " LOGOUT_TIME
        LOGOUT_TIME=$(echo "$LOGOUT_TIME" | xargs)

        if [[ $LOGOUT_TIME =~ ^([0-1][0-9]|2[0-3]):[0-5][0-9]$ ]]; then
            break
        else
            echo " Invalid format! Use HH:MM (e.g., 17:30)"
        fi
    done
    
    # Store data
    PRESENT_IDS[$PRESENT_COUNT]=$STU_ID
    PRESENT_NAMES[$PRESENT_COUNT]=${STUDENT_NAMES[$student_idx]}
LOGIN_TIMES[$PRESENT_COUNT]=$LOGIN_TIME
    LOGOUT_TIMES[$PRESENT_COUNT]=$LOGOUT_TIME
    PRESENT_COUNT=$((PRESENT_COUNT + 1))
    
    echo "✓ Student recorded!"
done

#==================================================
# STEP 5: CALCULATE DURATION FUNCTION
#==================================================

calculate_duration() {
    local login=$1
    local logout=$2
    
    IFS=: read -r lh lm <<< "$login"
    IFS=: read -r oh om <<< "$logout"
    
    lh=$((10#$lh))
    lm=$((10#$lm))
    oh=$((10#$oh))
    om=$((10#$om))
    
    START=$((lh * 60 + lm))
    END=$((oh * 60 + om))
    
    DUR_MIN=$((END - START))
    
    if [ $DUR_MIN -lt 0 ]; then
        DUR_MIN=$((DUR_MIN + 1440))
    Fi
DUR_H=$((DUR_MIN / 60))
    DUR_M=$((DUR_MIN % 60))
    
    printf "%02d:%02d" $DUR_H $DUR_M
}

#==================================================
# STEP 6: PROCESS ATTENDANCE & GENERATE REPORTS
#==================================================

echo ""
echo "════════════════════════════════════════════════════════════════════════════════"
echo " Processing Attendance Data..."
echo "════════════════════════════════════════════════════════════════════════════════"
echo ""


MAIN_REPORT="reports/attendance_${DATE}.csv"
echo "ID,Name,Date,Status,Login_Time,Logout_Time,Duration" > "$MAIN_REPORT"

PRESENT=0
ABSENT=0

# Process all students
for ((i=1; i<=TOTAL; i++)); do
    current_id=${STUDENT_IDS[$i]}
    current_name=${STUDENT_NAMES[$i]}
    found=false
    
   
    for ((j=0; j<PRESENT_COUNT; j++)); do
if [ "${PRESENT_IDS[$j]}" = "$current_id" ]; then
            login=${LOGIN_TIMES[$j]}
            logout=${LOGOUT_TIMES[$j]}
            duration=$(calculate_duration "$login" "$logout")

            # Add to main report
            echo "$current_id,$current_name,$DATE,Present,$login,$logout,$duration" >> "$MAIN_REPORT"


            INDIVIDUAL_FILE="reports/individual_reports/${current_id}_${current_name}_${DATE}.csv"

            echo "ID,Name,Date,Status,Login_Time,Logout_Time,Duration" > "$INDIVIDUAL_FILE"
            echo "$current_id,$current_name,$DATE,Present,$login,$logout,$duration" >> "$INDIVIDUAL_FILE"

            PRESENT=$((PRESENT + 1))
            found=true
break
fi
    done
    
    # Mark absent if not found
    if [ "$found" = false ]; then
        echo "$current_id,$current_name,$DATE,Absent,N/A,N/A,00:00" >> "$MAIN_REPORT"

# Create individual student report for absent
        INDIVIDUAL_FILE="reports/individual_reports/${current_id}_${current_name}_${DATE}.csv"
        echo "ID,Name,Date,Status,Login_Time,Logout_Time,Duration" > "$INDIVIDUAL_FILE"
        echo "$current_id,$current_name,$DATE,Absent,N/A,N/A,00:00" >> "$INDIVIDUAL_FILE"
        ABSENT=$((ABSENT + 1))
    fi
done

#==================================================
# STEP 7: CALCULATE STATISTICS
#==================================================

PERCENT=$(echo "scale=2; ($PRESENT*100)/$TOTAL" | bc 2>/dev/null || echo "0.00")

#==================================================
# STEP 8: CREATE SUMMARY REPORT
#==================================================

SUMMARY_FILE="reports/summary_${DATE}.txt"
{
    echo "╔════════════════════════════════════════════════════════════════════════════════╗"
    echo "║                    ATTENDANCE SUMMARY REPORT                                   ║"
    echo "╚════════════════════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "Report Generated: $(date '+%Y-%m-%d %H:%M:%S')"
    echo ""
    echo "─────────────────────────────────────────────────────────────────────────────────"
    echo "DATE                     : $DATE"
    echo "TOTAL STUDENTS           : $TOTAL"
    echo "PRESENT                  : $PRESENT"
    echo "ABSENT                   : $ABSENT"
    echo "ATTENDANCE PERCENTAGE    : $PERCENT %"
    echo "─────────────────────────────────────────────────────────────────────────────────"
    echo ""
    echo "PRESENT STUDENTS:"
    echo "─────────────────────────────────────────────────────────────────────────────────"
    for ((i=0; i<PRESENT_COUNT; i++)); do
        printf "  %-20s | %-6s | %s - %s (Duration: %s)\n" \
            "${PRESENT_NAMES[$i]}" \
            "${PRESENT_IDS[$i]}" \
            "${LOGIN_TIMES[$i]}" \
"${LOGOUT_TIMES[$i]}" \
            "$(calculate_duration ${LOGIN_TIMES[$i]} ${LOGOUT_TIMES[$i]})"
    done
    echo ""
    echo "════════════════════════════════════════════════════════════════════════════════════"
    echo "Generated Files:"
    echo "  ✓ Main Report     : $MAIN_REPORT"
    echo "  ✓ Summary Report  : $SUMMARY_FILE"
    echo "  ✓ Individual Files: reports/individual_reports/"
    echo "════════════════════════════════════════════════════════════════════════════════════"
} | tee "$SUMMARY_FILE"

#==================================================
# STEP 9: DISPLAY FINAL SUMMARY
#==================================================

echo ""
echo "╔════════════════════════════════════════════════════════════════════════════════╗"
echo "║                  ✓ ATTENDANCE GENERATED SUCCESSFULLY!                         ║"
echo "╚════════════════════════════════════════════════════════════════════════════════╝"
echo ""
echo " ATTENDANCE STATISTICS:"
echo "───────────────────────────────────────────────────────────────────────────────────"
echo "  Total Students       : $TOTAL"
echo "  Present              : $PRESENT ✓"
echo "  Absent               : $ABSENT ✗"
echo "  Attendance %         : $PERCENT %"
echo "───────────────────────────────────────────────────────────────────────────────────"
echo ""
echo " GENERATED FILES:"
echo "───────────────────────────────────────────────────────────────────────────────────"
echo "   Main Attendance Report:"
echo "     → $MAIN_REPORT"
echo ""
echo "   Summary Report:"
echo "     → $SUMMARY_FILE"
echo ""
echo "   Individual Student Reports ($TOTAL files):"
echo "     → reports/individual_reports/"
echo "     Each student has: ID_Name_Date.csv"
echo "───────────────────────────────────────────────────────────────────────────────────"
echo ""
echo " ALL DONE!"
echo " THANK YOU FOR USING THE ATTENDANCE SYSTEM!"
echo ""
    