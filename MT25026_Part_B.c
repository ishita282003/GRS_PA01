#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "MT25026_Part_B.h"

/*
 * LOOP_COUNT controls the duration of each workload.
 * The value is fixed as per assignment instructions.
 */
#define LOOP_COUNT 6000

/*
 * CPU-bound worker function
 *
 * Performs intensive arithmetic computations using nested loops.
 * The use of a volatile variable prevents the compiler from
 * optimizing away the computation.
 * This function primarily stresses the CPU.
 */
void cpu() {
    volatile double x = 0;

    for (int i = 0; i < LOOP_COUNT; i++) {
        for (int j = 0; j < 100000; j++) {
            x += (i * j) % 97;
        }
    }
}

/*
 * Memory-bound worker function
 *
 * Allocates a 1 MB memory block and repeatedly accesses it.
 * The stride of 64 bytes ensures cache-line level access,
 * stressing memory bandwidth and cache behavior.
 */
void mem() {
    size_t size = 1024 * 1024;  // 1 MB
    char *arr = malloc(size);

    for (int i = 0; i < LOOP_COUNT; i++) {
        for (int j = 0; j < size; j += 64) {
            arr[j] = (i + j) % 256;
        }
    }

    /* Free allocated memory */
    free(arr);
}

/*
 * I/O-bound worker function
 *
 * Performs repeated write operations to a file to generate disk I/O.
 * Explicit flushing and synchronization force data to be written to disk
 * rather than remaining in memory buffers.
 * The temporary output file is removed by the calling script after execution.
 */
void io() {
    FILE *fp = fopen("io.txt", "w");
    if (!fp) return;

    /* Small buffer: 8 KB */
    size_t buf_size = 8 * 1024;
    char *buffer = (char *)malloc(buf_size);
    if (!buffer) {
        fclose(fp);
        return;
    }

    memset(buffer, 'A', buf_size);

    for (int i = 0; i < LOOP_COUNT; i++) {

        /* Write small chunks repeatedly */
        fwrite(buffer, 1, buf_size, fp);

        /* Force actual disk write */
        fflush(fp);
        fsync(fileno(fp));
    }

    free(buffer);
    fclose(fp);
}

/*
 * Dispatcher function
 *
 * Selects and executes the appropriate worker function
 * based on the input string ("cpu", "mem", or "io").
 * This function is shared by both process-based and
 * thread-based programs.
 */
void run_worker(const char *name) {
    if (strcmp(name, "cpu") == 0)
        cpu();
    else if (strcmp(name, "mem") == 0)
        mem();
    else if (strcmp(name, "io") == 0)
        io();
}


