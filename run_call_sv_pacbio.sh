#!/bin/bash
#SBATCH --job-name=Call_SV_Pacbio
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=32
#SBATCH --mem=256G
#SBATCH --nodelist=compute-01
#SBATCH --output ./logs/SV_calling_%A_%a.log

# ==============================================================================
# Script for mapping PacBio long reads to a reference genome and calling SVs.
# Requirements: minimap2, samtools, sniffles (v2+)
# ==============================================================================

# Load necessary modules (Adjust these commands based on your HPC environment)
ml load minimap2
ml load sniffles
ml load samtools

# --- Configuration & File Paths ---
# Please change these paths to your actual files before submitting the job.
REF_GENOME="/path/to/your/reference_genome.fasta"
LONG_READS="/path/to/filtered_subreads.fasta"
OUTPUT_PREFIX="Sample_Name"
OUTPUT_DIR="./results"

# --- Thread and Memory settings ---
THREADS=$SLURM_CPUS_PER_TASK
SORT_MEM_PER_THREAD="7G" # Memory per thread for samtools sort (Ensure THREADS * SORT_MEM < Total RAM)

# --- Derived variables ---
mkdir -p ${OUTPUT_DIR}
mkdir -p ./logs

SAM_OUT="${OUTPUT_DIR}/${OUTPUT_PREFIX}.sam"
BAM_SORTED="${OUTPUT_DIR}/${OUTPUT_PREFIX}_sorted.bam"
VCF_OUT="${OUTPUT_DIR}/${OUTPUT_PREFIX}_sv.vcf"
SNF_OUT="${OUTPUT_DIR}/${OUTPUT_PREFIX}_sv.snf"

echo "Pipeline started at: $(date)"
echo "Using Reference: ${REF_GENOME}"
echo "Using Reads: ${LONG_READS}"

# --- 1. Mapping with Minimap2 ---
echo "[1/4] Starting Minimap2 mapping..."
minimap2 -t $THREADS -ax map-pb $REF_GENOME $LONG_READS > $SAM_OUT
echo "[1/4] Minimap2 finished at: $(date)"

# --- 2. Sorting with Samtools ---
echo "[2/4] Starting Samtools sort..."
# Sorting is memory-intensive. Using $SORT_MEM_PER_THREAD per core.
samtools sort -@ $THREADS -m $SORT_MEM_PER_THREAD $SAM_OUT -o $BAM_SORTED
echo "[2/4] Sorting finished at: $(date)"

# --- 3. Indexing ---
echo "[3/4] Starting Samtools index..."
samtools index -@ $THREADS $BAM_SORTED
echo "[3/4] Indexing finished at: $(date)"

# --- 4. Structural Variant Calling with Sniffles2 ---
echo "[4/4] Starting Sniffles2 SV Calling..."
# Sniffles2 handles complex regions better with adequate memory and threads
sniffles -i $BAM_SORTED -v $VCF_OUT --snf $SNF_OUT --reference $REF_GENOME --threads $THREADS
echo "[4/4] Sniffles2 finished at: $(date)"

# --- Optional Cleanup ---
# Uncomment the line below to remove the bulky SAM file and save space
# rm $SAM_OUT

echo "Pipeline fully completed at: $(date)"