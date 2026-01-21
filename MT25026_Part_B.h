#pragma once

/*
 * Worker function declarations
 *
 * These functions implement different types of workloads:
 *  - cpu(): CPU-bound workload
 *  - mem(): Memory-bound workload
 *  - io():  I/O-bound workload
 *
 * The functions are used by both the process-based and
 * thread-based programs.
 */

/* CPU-intensive workload */
void cpu();

/* Memory-intensive workload */
void mem();

/* I/O-intensive workload */
void io();

/*
 * Dispatcher function
 *
 * Selects and executes the appropriate worker function
 * based on the input string ("cpu", "mem", or "io").
 */
void run_worker(const char *name);
