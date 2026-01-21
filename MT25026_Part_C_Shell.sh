#!/bin/bash

# Output CSV file for Part C results
CSV="MT25026_Part_C_CSV.csv"

# Write CSV header
echo "Program+Worker,CPU%,Memory,IO,Time(s)" > "$CSV"

# Executable programs
# programA: process-based implementation
# programB: thread-based implementation
PROGRAMS=("MT25026_Part_A_Program_A" "MT25026_Part_A_Program_B")
LABELS=("programA" "programB")

# Types of workloads
WORKERS=("cpu" "mem" "io")

# Number of processes or threads to execute
NUM_PROCESSES=2

# Loop over both programs
for i in "${!PROGRAMS[@]}"; do
  PROG="${PROGRAMS[$i]}"
  LABEL="${LABELS[$i]}"

  # Loop over workload types
  for W in "${WORKERS[@]}"; do
    echo "Running $LABEL+$W"

    # Start disk I/O monitoring with 1-second sampling
    iostat -dx 1 > io_A.tmp &
    IOPID=$!

    # Run the program pinned to CPU core 0 and record execution time
    /usr/bin/time -f "%e" taskset -c 0 ./"$PROG" "$W" "$NUM_PROCESSES" 2> time.tmp &
    PID=$!

    # Allow time for child processes or threads to start
    sleep 0.4

    # Get process group ID to track all worker processes together
    PGID=$(ps -o pgid= "$PID" | tr -d ' ')

    # Initialize CPU and memory tracking variables
    CPU_SUM=0
    MEM_MAX=0
    SAMPLES=0

    # Sample CPU and memory usage while the program is running
    while kill -0 "$PID" 2>/dev/null; do
      PIDS=$(pgrep -g "$PGID" | paste -sd "," -)

      if [ -n "$PIDS" ]; then
        # Collect CPU and resident memory usage using top
        read CPU MEM <<< $(
          top -b -n 1 -p "$PIDS" -w 512 | awk '
            NR>7 { cpu+=$9; mem+=$6 }
            END   { print cpu+0, mem+0 }
          '
        )

        # Accumulate CPU usage
        CPU_SUM=$(echo "$CPU_SUM + $CPU" | bc)

        # Track maximum memory usage
        [ "$MEM" -gt "$MEM_MAX" ] && MEM_MAX=$MEM

        # Increment sample count
        SAMPLES=$((SAMPLES+1))
      fi

      # Sample once every second
      sleep 1
    done

    # Stop disk I/O monitoring
    kill "$IOPID"
    wait "$IOPID" 2>/dev/null

    # Compute average CPU usage
    if [ "$SAMPLES" -eq 0 ]; then
      CPU_AVG=0
    else
      CPU_AVG=$(echo "scale=2; $CPU_SUM / $SAMPLES" | bc)
    fi

    # Compute total disk I/O by integrating per-second write rates
    IO=$(grep -v "^Linux" io_A.tmp | awk '{sum+=$10} END {print sum}')

    # Read execution time
    TIME=$(cat time.tmp)

    # Append results to the CSV file
    echo "$LABEL+$W,$CPU_AVG,$MEM_MAX,$IO,$TIME" >> "$CSV"

    # Remove temporary files created during execution
    rm -f io_A.tmp time.tmp io.txt
  done
done

echo "Data stored in CSV successfully"
