#!/bin/bash

SOURCE="matrixmult.cpp"
RUNS=5
RESULTS_FILE="results.csv"
CPU_FILE="cpu_extensions.txt"

BENCH_ARGS=("bench" "c" "8" "5" "1200")

echo "Matrix multiplication optimization benchmark"
echo "Source file: $SOURCE"
echo "Benchmark arguments: ${BENCH_ARGS[*]}"
echo "Runs per configuration: $RUNS"
echo

echo "Saving CPU information and supported extensions to $CPU_FILE"
lscpu > "$CPU_FILE"

echo "category,config,flags,run,real_time_sec" > "$RESULTS_FILE"

CONFIGS=(
"optimization|O0|-std=c++0x -O0"
"optimization|O1|-std=c++0x -O1"
"optimization|O2|-std=c++0x -O2"
"optimization|O3|-std=c++0x -O3"
"optimization|Ofast|-std=c++0x -Ofast"
"cpu_extension|sse2|-std=c++0x -O3 -msse2"
"cpu_extension|sse4_2|-std=c++0x -O3 -msse4.2"
"cpu_extension|avx|-std=c++0x -O3 -mavx"
"cpu_extension|avx2_fma|-std=c++0x -O3 -mavx2 -mfma"
"cpu_extension|march_native|-std=c++0x -O3 -march=native"
)

for ENTRY in "${CONFIGS[@]}"
do
    IFS="|" read -r CATEGORY CONFIG FLAGS <<< "$ENTRY"
    APP="./matrixmult_${CONFIG}"

    echo
    echo "========================================"
    echo "Building configuration: $CONFIG"
    echo "Category: $CATEGORY"
    echo "Flags: $FLAGS"
    echo "Output: $APP"
    echo "========================================"

    g++ $FLAGS "$SOURCE" -o "$APP"

    if [ $? -ne 0 ]; then
        echo "Build failed for $CONFIG"
        continue
    fi

    for RUN in $(seq 1 $RUNS)
    do
        echo "Running $CONFIG, run $RUN..."

        /usr/bin/time -o /tmp/matrixmult_time.txt -f "%e" "$APP" "${BENCH_ARGS[@]}" > /tmp/matrixmult_output.txt

        REAL_TIME=$(cat /tmp/matrixmult_time.txt)

        echo "$CATEGORY,$CONFIG,\"$FLAGS\",$RUN,$REAL_TIME" >> "$RESULTS_FILE"

        RESULT_LINE=$(head -1 /tmp/matrixmult_output.txt)
        echo "Program output: $RESULT_LINE"
        echo "Time: $REAL_TIME sec"
    done
done

echo
echo "Benchmark finished."
echo "Results saved to $RESULTS_FILE"
echo "CPU information saved to $CPU_FILE"
