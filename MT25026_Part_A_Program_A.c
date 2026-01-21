#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/wait.h>
#include "MT25026_Part_B.h"

/*
 * Program A: Process-based implementation
 *
 * This program creates N child processes using fork().
 * Each child executes a selected worker function (cpu, mem, or io).
 * The parent process waits for all child processes to complete.
 */

int main(int argc, char *argv[]) {

    /* Check for correct command-line arguments */
    if (argc < 3) {
        printf("Usage: %s <cpu|mem|io> <num_processes>\n", argv[0]);
        exit(1);
    }

    /* Number of child processes to create */
    int n = atoi(argv[2]);

    /* Create n child processes */
    for (int i = 0; i < n; i++) {

        pid_t pid = fork();

        /* Child process */
        if (pid == 0) {
            /* Execute the selected worker function */
            run_worker(argv[1]);

            /* Terminate child process after completing work */
            exit(0);
        }
    }

    /* Parent process waits for all child processes to finish */
    for (int i = 0; i < n; i++) {
        wait(NULL);
    }

    return 0;
}
