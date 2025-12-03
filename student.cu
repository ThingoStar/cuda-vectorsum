#include <stdio.h>
#include <stdlib.h>

/* Technology: cuda */

#include <cuda_runtime.h>

void vector_sum(float* A, float* B, float* C, int N)  {
    for (int i = 0; i < N; i++) {
        C[i] = A[i] + B[i];
    }
}
