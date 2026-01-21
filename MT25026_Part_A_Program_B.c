#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include "MT25026_Part_B.h"

/*
 * Thread function executed by each worker thread.
 * It calls the appropriate worker function (cpu, mem, or io).
 */
void* thread_func(void *arg) {
    char *worker = (char *)arg;

    /* Execute the selected worker workload */
    run_worker(worker);

    /* Terminate the thread */
    return NULL;
}

/*
 * Program B: Thread-based implementation
 *
 * This program creates N worker threads using pthread_create().
 * Each thread executes the selected worker function.
 * The main thread waits for all worker threads to complete.
 */

int main(int argc, char *argv[]) {

    /* Check for correct command-line arguments */
    if (argc < 3) {
        printf("Usage: %s <cpu|mem|io> <num_threads>\n", argv[0]);
        exit(1);
    }

    /* Number of threads to create */
    int n = atoi(argv[2]);

    /* Array to store thread identifiers */
    pthread_t threads[n];

    /* Create n worker threads */
    for (int i = 0; i < n; i++) {
        pthread_create(&threads[i], NULL, thread_func, argv[1]);
    }

    /* Main thread waits for all worker threads to finish */
    for (int i = 0; i < n; i++) {
        pthread_join(threads[i], NULL);
    }

    return 0;
}
