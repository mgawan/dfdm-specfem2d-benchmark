#!/bin/bash
set -e

# Base directories
DFDM_FOM_DIR="/pscratch/sd/m/mgawan/dfdm_fom/dfdm_fom"
DFDM_128_RUN_DIR="${DFDM_FOM_DIR}/dfdm_128_run"

# Create output directories for DFDM
mkdir -p "${DFDM_128_RUN_DIR}/mesh"
mkdir -p "${DFDM_128_RUN_DIR}/output"
mkdir -p "${DFDM_128_RUN_DIR}/logs"

echo "=================================================================="
echo "Running SPECFEM2D with 128 processes (baseline profile)"
echo "=================================================================="

# Run SPECFEM
cd "${DFDM_FOM_DIR}"
PROFILE=baseline ./run_benchmark.sh specfem 128 2>&1 | tee "${DFDM_128_RUN_DIR}/specfem_128_run.log"

echo "=================================================================="
echo "Running DFDM with 128 processes"
echo "=================================================================="

# DFDM Mesh Generation
echo "Generating DFDM mesh..."
cd "${DFDM_FOM_DIR}/DFDM_2D_1.0/mesh_gen_ak135/build"
./mesh_gen "${DFDM_128_RUN_DIR}/config.toml" "${DFDM_128_RUN_DIR}/mesh/" 2>&1 | tee "${DFDM_128_RUN_DIR}/mesh_generation.log"

# DFDM Solver
echo "Running DFDM solver..."
cd "${DFDM_FOM_DIR}/DFDM_2D_1.0/build"
srun -n 128 ./dfdm \
    -c "${DFDM_128_RUN_DIR}/config.toml" \
    -o "${DFDM_128_RUN_DIR}/output/" \
    -m "${DFDM_128_RUN_DIR}/mesh/" \
    -d "${DFDM_128_RUN_DIR}/output/" \
    --log-files="${DFDM_128_RUN_DIR}/logs" \
    --print-debug=false 2>&1 | tee "${DFDM_128_RUN_DIR}/dfdm_128_run.log"

echo "=================================================================="
echo "Both simulations completed!"
echo "=================================================================="
echo "SPECFEM output: ${DFDM_FOM_DIR}/specfem2d_mf8/OUTPUT_FILES/"
echo "SPECFEM log: ${DFDM_128_RUN_DIR}/specfem_128_run.log"
echo "DFDM mesh log: ${DFDM_128_RUN_DIR}/mesh_generation.log"
echo "DFDM solver log: ${DFDM_128_RUN_DIR}/dfdm_128_run.log"
echo "DFDM output: ${DFDM_128_RUN_DIR}/output/"
echo "DFDM logs: ${DFDM_128_RUN_DIR}/logs/"
