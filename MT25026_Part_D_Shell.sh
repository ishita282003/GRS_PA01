#!/bin/bash

# Output CSV file for Part D results
CSV="MT25026_Part_D_CSV.csv"

# Write CSV header
echo "Program+Worker,Count,CPU%,Memory,IO" > "$CSV"

# Workload types
WORKERS=("cpu" "mem" "io")

# Program A: process-based implementation
for W in "${WORKERS[@]}"; do
  for P in 2 3 4 5; do
    echo "Running programA+$W with $P processes"

    # Start disk I/O monitoring with 1-second sampling
    iostat -dx 1 > io_A.tmp &
    IOPID=$!

    # Run Program A pinned to CPU core 0
    taskset -c 0 ./MT25026_Part_A_Program_A "$W" "$P" &
    PID=$!

    # Allow time for child processes to start
    sleep 0.4

    # Obtain process group ID to track all worker processes
    PGID=$(ps -o pgid= "$PID" | tr -d ' ')

    # Initialize CPU and memory tracking variables
    CPU_SUM=0
    MEM_MAX=0
    SAMPLES=0

    # Sample CPU and memory usage while the program runs
    while kill -0 "$PID" 2>/dev/null; do
      PIDS=$(pgrep -g "$PGID" | paste -sd "," -)

      if [ -n "$PIDS" ]; then
        # Collect CPU and resident memory usage using top
        read CPU MEM <<< $(
          top -b -n 1 -p "$PIDS" -w 512 | awk '
            NR>7 { cpu+=$9; mem+=$6 }
            END { print cpu+0, mem+0 }
          '
        )

        # Accumulate CPU usage
        CPU_SUM=$(echo "$CPU_SUM + $CPU" | bc)

        # Track peak memory usage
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

    # Append results to CSV
    echo "programA+$W,$P,$CPU_AVG,$MEM_MAX,$IO" >> "$CSV"

    # Remove temporary files
    rm -f io_A.tmp io.txt
  done
done

# Program B: thread-based implementation
for W in "${WORKERS[@]}"; do
  for T in 2 3 4 5 6 7 8; do
    echo "Running programB+$W with $T threads"

    # Start disk I/O monitoring
    iostat -dx 1 > io_A.tmp &
    IOPID=$!

    # Run Program B pinned to CPU core 0
    taskset -c 0 ./MT25026_Part_A_Program_B "$W" "$T" &
    PID=$!

    # Allow time for threads to start
    sleep 0.4

    # Obtain process group ID
    PGID=$(ps -o pgid= "$PID" | tr -d ' ')

    # Initialize CPU and memory tracking variables
    CPU_SUM=0
    MEM_MAX=0
    SAMPLES=0

    # Sample CPU and memory usage while the program runs
    while kill -0 "$PID" 2>/dev/null; do
      PIDS=$(pgrep -g "$PGID" | paste -sd "," -)

      if [ -n "$PIDS" ]; then
        read CPU MEM <<< $(
          top -b -n 1 -p "$PIDS" -w 512 | awk '
            NR>7 { cpu+=$9; mem+=$6 }
            END { print cpu+0, mem+0 }
          '
        )

        CPU_SUM=$(echo "$CPU_SUM + $CPU" | bc)
        [ "$MEM" -gt "$MEM_MAX" ] && MEM_MAX=$MEM
        SAMPLES=$((SAMPLES+1))
      fi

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

    # Compute total disk I/O
    IO=$(grep -v "^Linux" io_A.tmp | awk '{sum+=$10} END {print sum}')

    # Append results to CSV
    echo "programB+$W,$T,$CPU_AVG,$MEM_MAX,$IO" >> "$CSV"

    # Remove temporary files
    rm -f io_A.tmp io.txt
  done
done

# Generate plots using gnuplot
DATA="$CSV"

gnuplot << EOF
set datafile separator ","
set terminal png size 900,600
set grid
set key left top

set output "MT25026_Part_D_Plot1.png"
set title "CPU Worker: CPU vs Count"
set xlabel "Count"
set ylabel "CPU Usage (%)"
plot "$DATA" using (strcol(1) eq "programA+cpu" ? \$2 : 1/0):3 with linespoints lw 2 title "Process", \
     "$DATA" using (strcol(1) eq "programB+cpu" ? \$2 : 1/0):3 with linespoints lw 2 title "Thread"

set output "MT25026_Part_D_Plot2.png"
set title "CPU Worker: Memory vs Count"
set ylabel "Memory (KB)"
plot "$DATA" using (strcol(1) eq "programA+cpu" ? \$2 : 1/0):4 with linespoints lw 2 title "Process", \
     "$DATA" using (strcol(1) eq "programB+cpu" ? \$2 : 1/0):4 with linespoints lw 2 title "Thread"

set output "MT25026_Part_D_Plot3.png"
set title "CPU Worker: IO vs Count"
set ylabel "Disk IO (wkB)"
plot "$DATA" using (strcol(1) eq "programA+cpu" ? \$2 : 1/0):5 with linespoints lw 2 title "Process", \
     "$DATA" using (strcol(1) eq "programB+cpu" ? \$2 : 1/0):5 with linespoints lw 2 title "Thread"

set output "MT25026_Part_D_Plot4.png"
set title "Memory Worker: CPU vs Count"
set ylabel "CPU Usage (%)"
plot "$DATA" using (strcol(1) eq "programA+mem" ? \$2 : 1/0):3 with linespoints lw 2 title "Process", \
     "$DATA" using (strcol(1) eq "programB+mem" ? \$2 : 1/0):3 with linespoints lw 2 title "Thread"

set output "MT25026_Part_D_Plot5.png"
set title "Memory Worker: Memory vs Count"
set ylabel "Memory (KB)"
plot "$DATA" using (strcol(1) eq "programA+mem" ? \$2 : 1/0):4 with linespoints lw 2 title "Process", \
     "$DATA" using (strcol(1) eq "programB+mem" ? \$2 : 1/0):4 with linespoints lw 2 title "Thread"

set output "MT25026_Part_D_Plot6.png"
set title "Memory Worker: IO vs Count"
set ylabel "Disk IO (wkB)"
plot "$DATA" using (strcol(1) eq "programA+mem" ? \$2 : 1/0):5 with linespoints lw 2 title "Process", \
     "$DATA" using (strcol(1) eq "programB+mem" ? \$2 : 1/0):5 with linespoints lw 2 title "Thread"

set output "MT25026_Part_D_Plot7.png"
set title "IO Worker: CPU vs Count"
set ylabel "CPU Usage (%)"
plot "$DATA" using (strcol(1) eq "programA+io" ? \$2 : 1/0):3 with linespoints lw 2 title "Process", \
     "$DATA" using (strcol(1) eq "programB+io" ? \$2 : 1/0):3 with linespoints lw 2 title "Thread"

set output "MT25026_Part_D_Plot8.png"
set title "IO Worker: Memory vs Count"
set ylabel "Memory (KB)"
plot "$DATA" using (strcol(1) eq "programA+io" ? \$2 : 1/0):4 with linespoints lw 2 title "Process", \
     "$DATA" using (strcol(1) eq "programB+io" ? \$2 : 1/0):4 with linespoints lw 2 title "Thread"

set output "MT25026_Part_D_Plot9.png"
set title "IO Worker: IO vs Count"
set ylabel "Disk IO (wkB)"
plot "$DATA" using (strcol(1) eq "programA+io" ? \$2 : 1/0):5 with linespoints lw 2 title "Process", \
     "$DATA" using (strcol(1) eq "programB+io" ? \$2 : 1/0):5 with linespoints lw 2 title "Thread"
EOF

echo "Data stored in CSV file and Plots generated successfully"
