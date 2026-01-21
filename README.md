Assignment: PA01 - Processes and Threads
Roll No: MT25026


Purpose:-
    This assignment implements and compares process-based and thread-based concurrency using:
        -> fork() for processes
        -> pthread_create() for threads
    Performance is measured under CPU, memory and I/O workloads.


Source Files:-
    -> MT25026_Part_A_Program_A.c - Process-based program (uses fork)
    -> MT25026_Part_A_Program_B.c - Thread-based program (uses pthread)
    -> MT25026_Part_B.c - Worker functions (cpu, mem, io)
    -> MT25026_Part_C_Shell.sh - Automated measurement script (Part C)
    -> MT25026_Part_D_Shell.sh - Scaling & plotting script (Part D)
    -> Makefile - Builds all programs


Compilation:-
    Compile all programs using:
        make

    This generates executables for:
        -> Program A (process-based)
        -> Program B (thread-based)


Program Execution (Manual):-
    Program A - Processes
        ./MT25026_Part_A_Program_A <cpu|mem|io> <num_processes>

        Example:
            ./MT25026_Part_A_Program_A cpu 4
            This creates 4 child processes executing the CPU worker.

    Program B - Threads
        ./MT25026_Part_A_Program_B <cpu|mem|io> <num_threads>

        Example:
            ./MT25026_Part_A_Program_B mem 6
            This creates 6 worker threads executing the memory worker.


Part C - Automated Measurement:-
    Purpose
        Run all 6 combinations:
            -> Program A + cpu, mem, io
            -> Program B + cpu, mem, io
        Automatically measures:
            -> CPU usage
            -> Memory usage
            -> Disk I/O

    Command
        ./MT25026_Part_C_Shell.sh

        What thes script does:
            1. Pins execution to one CPU core using taskset
            2. Starts disk monitoring using iostat
            3. Samples CPU & memory usage using top
            4. Computes average values
            5. Writes results to CSV
    
        Output:
            -> MT25026_Part_C_CSV.csv

            CSV format:
            Program+Worker,CPU,Mem,IO


Part D - Scaling Analysis:-
    Purpose
        Evaluates how performance scales with increasing concurrency:
            -> Processes: 2, 3, 4, 5
            -> Threads: 2, 3, 4, 5, 6, 7, 8

    Command
        ./MT25026_Part_D_Shell.sh

        What the script does:
            1. Iterates over worker types and counts
            2. Collects CPU, memory, and I/O metrics
            3. Stores results in ordered CSV
            4. Generates plots using gnuplot
    
        Outputs:
            -> MT25026_Part_D_CSV.csv
            -> PNG plot files:
                MT25026_Part_D_Plot1.png ... MT25026_Part_D_Plot9.png


Measurement Tools Used:-
    -> taskset - Pin program to single CPU
    -> top - Measure CPU & memory usage
    -> iostat - Measure disk I/O
    -> gnuplot - Generate plots


Temporary Files:-
    -> iostat.txt - used internally for I/O measurement (deleted after use)
    -> io.txt - created by I/O worker and removed after execution


Units of Measurement:-
    -> CPU - Percentage (%)
    -> Memory - Percentage (%)
    -> Disk I/O - KB/s