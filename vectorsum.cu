#include <stdio.h>
#include <stdlib.h>
#include <cuda_runtime.h>
#include <random>
#include <time.h>

// ================== STUDENT CODE BEGIN ==================
void vector_sum(float* A, float* B, float* C, int N) {
    for (int i = 0; i < N; i++) {
        C[i] = A[i] + B[i];
    }
}
// =================== STUDENT CODE END ===================


int main(int argc, char *argv[]) {
    if (argc != 2) {
        fprintf(stderr, "Usage: %s <file_name|size>\n", argv[0]);
        fprintf(stderr, "  <file_name|size> : Name of the file containing the vector data, or size for random data\n");
        return EXIT_FAILURE;
    }

    float *h_A, *h_B, *h_C;
    bool randomData = false;
    int N;

    if (atoi(argv[1]) != 0) {
        srand(time(NULL));
        randomData = true;
        N = atoi(argv[1]); // Use the provided size
        h_A = (float *)malloc(N * sizeof(float));
        h_B = (float *)malloc(N * sizeof(float));
        h_C = (float *)malloc(N * sizeof(float));

        for (int i = 0; i < N; i++) {
            h_A[i] = static_cast<float>(rand()) / RAND_MAX; // Random floats between 0 and 1
            h_B[i] = static_cast<float>(rand()) / RAND_MAX; // Random floats between 0 and 1
        }
    } else {
        FILE *file = fopen(argv[1], "rb");
        if (!file) {
            fprintf(stderr, "Error opening file: %s\n", argv[1]);
            return EXIT_FAILURE;
        }

        fread(&N, sizeof(int), 1, file);
        h_A = (float *)malloc(N * sizeof(float));
        h_B = (float *)malloc(N * sizeof(float));
        h_C = (float *)malloc(N * sizeof(float));

        fread(h_A, sizeof(float), N, file);
        fread(h_B, sizeof(float), N, file);
        fclose(file);
    }

    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);

    vector_sum(h_A, h_B, h_C, N);

    cudaEventRecord(stop);
    cudaEventSynchronize(stop);

    cudaError_t err = cudaGetLastError();
    if (err != cudaSuccess) {
        fprintf(stderr, "CUDA Unchecked Error: %s\n", cudaGetErrorString(err));
    }

    float milliseconds = 0;
    cudaEventElapsedTime(&milliseconds, start, stop);

    printf("Execution Time: %f milliseconds\n", milliseconds);

    if (randomData) {
        // test correctness for random data
        bool correct = true;
        for (int i = 0; i < N; i++) {
            if (h_C[i] != h_A[i] + h_B[i]) {
                printf("Mismatch at index %d (%f + %f): got %f, expected %f\n", i, h_A[i], h_B[i], h_C[i], h_A[i] + h_B[i]);
                correct = false;
                break;
            }
        }
        if (correct) {
            printf("Result is correct (%d elements).\n", N);
        } else {
            printf("Result is incorrect.\n");
        }
    }

    free(h_A);
    free(h_B);
    free(h_C);
    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    return 0;
}