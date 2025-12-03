# Makefile for vectorsum using cuda

BASIC_TARGET = vectorsum.out
PARALLEL_TARGET = vectorsum-cuda.out
BASIC_SRC = vectorsum.cu
TECH_SRC = vectorsum-cuda.cu
STUDENT_SRC = student.cu
LIBS ?= -lm

CC = nvcc
CFLAGS = 
OPT = 
DEBUG_FLAGS = -g -G
FLAGS ?=

# Default target builds both with optimization
all: CFLAGS += $(OPT)
all: $(BASIC_TARGET) $(PARALLEL_TARGET)

$(BASIC_TARGET): $(BASIC_SRC)
	$(CC) $(CFLAGS) $(FLAGS) -o $(BASIC_TARGET) $(BASIC_SRC) $(LIBS)

$(PARALLEL_TARGET): $(TECH_SRC) $(STUDENT_SRC)
	$(CC) $(CFLAGS) $(FLAGS) -o $(PARALLEL_TARGET) $(TECH_SRC) $(STUDENT_SRC) $(LIBS)

# Debug target builds with debug symbols and no optimization
debug: CFLAGS += $(DEBUG_FLAGS)
debug: clean all

test: $(PARALLEL_TARGET)
	./test_vectorsum.sh

clean:
	rm -f *.out

.PHONY: all test clean debug
