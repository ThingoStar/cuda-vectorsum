#include <stdio.h>
#include <stdlib.h>

/* Technology: cuda */

#include <cuda_runtime.h>

// cuda info dump ===========================================================
void printCudaDeviceProperties(const struct cudaDeviceProp* prop) {
    if (!prop) return;

    printf("==================================================\n");
    printf(" CUDA Device Properties for: %s\n", prop->name);
    printf("==================================================\n");

    // Compute Capability & General Info
    printf("Compute Capability:               %d.%d\n", prop->major, prop->minor);
    printf("Number of Multiprocessors (SMs):  %d\n", prop->multiProcessorCount);
    printf("PCI Bus ID / Device ID / Domain:  %d / %d / %d\n", prop->pciBusID, prop->pciDeviceID, prop->pciDomainID);
    printf("Integrated (vs Discrete) GPU:     %s\n", prop->integrated ? "Yes (Integrated)" : "No (Discrete)");
    printf("TCC Driver Mode:                  %s\n", prop->tccDriver ? "Enabled" : "Disabled");

    // UUID & LUID
    printf("UUID:                             ");
    for (int i = 0; i < 16; i++) {
        printf("%02x", (unsigned char)prop->uuid.bytes[i]);
        if (i == 3 || i == 5 || i == 7 || i == 9) printf("-");
    }
    printf("\n");
    
    // Memory Info
    printf("\n--- Memory Properties ---\n");
    printf("Total Global Memory:              %.2f GB (%zu bytes)\n", (double)prop->totalGlobalMem / (1024 * 1024 * 1024), prop->totalGlobalMem);
    printf("Total Constant Memory:            %.2f KB (%zu bytes)\n", (double)prop->totalConstMem / 1024, prop->totalConstMem);
    printf("L2 Cache Size:                    %.2f MB (%d bytes)\n", (double)prop->l2CacheSize / (1024 * 1024), prop->l2CacheSize);
    printf("Global Memory Bus Width:          %d-bit\n", prop->memoryBusWidth);
    printf("Peak Memory Clock Rate:           %d kHz (Deprecated)\n", prop->memoryClockRate);
    printf("ECC Support Enabled:              %s\n", prop->ECCEnabled ? "Yes" : "No");

    // Thread, Block, and Grid Configuration Limits
    printf("\n--- Execution Configuration Limits ---\n");
    printf("Warp Size (Threads):              %d\n", prop->warpSize);
    printf("Max Threads per Block:            %d\n", prop->maxThreadsPerBlock);
    printf("Max Threads Dimensions (X,Y,Z):   [%d, %d, %d]\n", prop->maxThreadsDim[0], prop->maxThreadsDim[1], prop->maxThreadsDim[2]);
    printf("Max Grid Dimensions (X,Y,Z):      [%d, %d, %d]\n", prop->maxGridSize[0], prop->maxGridSize[1], prop->maxGridSize[2]);
    printf("Max Threads per SM:               %d\n", prop->maxThreadsPerMultiProcessor);
    printf("Max Blocks per SM:                %d\n", prop->maxBlocksPerMultiProcessor);
    printf("Registers per Block:              %d\n", prop->regsPerBlock);
    printf("Registers per SM:                 %d\n", prop->regsPerMultiprocessor);

    // Shared Memory Properties
    printf("\n--- Shared Memory Properties ---\n");
    printf("Shared Memory per Block:          %.2f KB (%zu bytes)\n", (double)prop->sharedMemPerBlock / 1024, prop->sharedMemPerBlock);
    printf("Shared Memory per Block (Opt-in): %.2f KB (%zu bytes)\n", (double)prop->sharedMemPerBlockOptin / 1024, prop->sharedMemPerBlockOptin);
    printf("Shared Memory per SM:             %.2f KB (%zu bytes)\n", (double)prop->sharedMemPerMultiprocessor / 1024, prop->sharedMemPerMultiprocessor);
    printf("Reserved Shared Memory per Block: %zu bytes\n", prop->reservedSharedMemPerBlock);

    // Advanced Features & Support Flags
    printf("\n--- Feature & Architecture Support ---\n");
    printf("Concurrent Kernels Execution:     %s\n", prop->concurrentKernels ? "Supported" : "Not Supported");
    printf("Unified Addressing (UVA):         %s\n", prop->unifiedAddressing ? "Supported" : "Not Supported");
    printf("Managed Memory (UVM):             %s\n", prop->managedMemory ? "Supported" : "Not Supported");
    printf("Stream Priorities:                %s\n", prop->streamPrioritiesSupported ? "Supported" : "Not Supported");
    printf("Cooperative Launch:               %s\n", prop->cooperativeLaunch ? "Supported" : "Not Supported");
    printf("Cluster Launch Support:           %s\n", prop->clusterLaunch ? "Supported" : "Not Supported");
    printf("Unified Function Pointers:        %s\n", prop->unifiedFunctionPointers ? "Supported" : "Not Supported");
    printf("Memory Pools Support (Async):     %s\n", prop->memoryPoolsSupported ? "Supported" : "Not Supported");
    printf("Asynchronous Engines Count:       %d\n", prop->asyncEngineCount);

    // Host Memory & Hardware Integration
    printf("\n--- Host Memory & Hardware Interop ---\n");
    printf("Can Map Host Memory:              %s\n", prop->canMapHostMemory ? "Yes" : "No");
    printf("Host Native Atomic Support:       %s\n", prop->hostNativeAtomicSupported ? "Yes" : "No");
    printf("Pageable Memory Access:           %s\n", prop->pageableMemoryAccess ? "Supported" : "Not Supported");
    printf("Concurrent Managed Access:        %s\n", prop->concurrentManagedAccess ? "Supported" : "Not Supported");
    printf("Direct Managed Access from Host:  %s\n", prop->directManagedMemAccessFromHost ? "Supported" : "Not Supported");
    printf("Host Register Supported:          %s\n", prop->hostRegisterSupported ? "Supported" : "Not Supported");
    printf("GPUDirect RDMA Support:           %s\n", prop->gpuDirectRDMASupported ? "Supported" : "Not Supported");

    // Texture and Surface Limits (Truncated to major 1D/2D/3D blocks for readability)
    printf("\n--- Maximum Texture & Surface Dimensions ---\n");
    printf("Max Texture 1D / 2D / 3D:         %d / [%d, %d] / [%d, %d, %d]\n", 
           prop->maxTexture1D, prop->maxTexture2D[0], prop->maxTexture2D[1], 
           prop->maxTexture3D[0], prop->maxTexture3D[1], prop->maxTexture3D[2]);
    printf("Max Surface 1D / 2D / 3D:         %d / [%d, %d] / [%d, %d, %d]\n", 
           prop->maxSurface1D, prop->maxSurface2D[0], prop->maxSurface2D[1], 
           prop->maxSurface3D[0], prop->maxSurface3D[1], prop->maxSurface3D[2]);
    printf("Texture Alignment Requirement:    %zu bytes\n", prop->textureAlignment);
    printf("Surface Alignment Requirement:    %zu bytes\n", prop->surfaceAlignment);

    printf("==================================================\n\n");
}

void cudaDeviceInfo()
{
    int deviceCount = 0;
    int cudaError = cudaGetDeviceCount(&deviceCount);

    //printf( "cudaError %d\n", cudaError );

    if (deviceCount == 0)
    {
        printf("no CUDA compatible GPU exists. \n");
    }
    else
    {
        cudaDeviceProp pr;
        for ( int i = 0; i < deviceCount; i++ )
        {
            cudaGetDeviceProperties(&pr, i);
            printCudaDeviceProperties(&pr);
        }
    }
}
//==============================================================

// on 3080, max threads x sm 1536
// on a100, max threads x sm 2048
#define BLOCK_SIZE 1024

//#include <cuda_profiler_api.h>

__global__ void cuda_sum( float4* __restrict__ A, const float4* __restrict__ B, int N )
{
    int tid = BLOCK_SIZE * blockIdx.x + threadIdx.x;

    if ( tid < N )
    {
        A[tid].w += B[tid].w;
        A[tid].x += B[tid].x;
        A[tid].y += B[tid].y;
        A[tid].z += B[tid].z;
    }

}

void vector_sum(float* A, float* B, float* C, int N)  
{
    //cudaProfilerStart();

    //cudaHostRegister( A, N*sizeof(float), cudaHostRegisterDefault);
    //cudaHostRegister( B, N*sizeof(float), cudaHostRegisterDefault);
    cudaHostRegister( C, N*sizeof(float), cudaHostRegisterDefault);

    int N4 = ( N + 3 ) / 4;
    int blocks = (N4 + BLOCK_SIZE - 1) / BLOCK_SIZE;

    float4 *Ac, *Bc;

    cudaMalloc( &Ac, N4*sizeof(float4) );
    cudaMalloc( &Bc, N4*sizeof(float4) );

    cudaStream_t stream;
    cudaStreamCreate( &stream );

    cudaMemcpyAsync( Ac, A, N*sizeof(float), cudaMemcpyHostToDevice, stream );
    cudaMemcpyAsync( Bc, B, N*sizeof(float), cudaMemcpyHostToDevice, stream );

    cuda_sum <<< blocks , BLOCK_SIZE, 0, stream >>> ( Ac, Bc, N4 );

    cudaMemcpyAsync( C, Ac, N*sizeof(float), cudaMemcpyDeviceToHost, stream );

    cudaStreamSynchronize( stream );

    //cudaProfilerStop();
}
