#!/bin/bash

# ==============================================================================
# Standalone Script for SV Calling (No HPC required)
# ==============================================================================

# --- Configuration & File Paths ---
REF_GENOME="/path/to/your/reference_genome.fasta"
LONG_READS="/path/to/filtered_subreads.fasta"
OUTPUT_PREFIX="Sample_Name"
OUTPUT_DIR="./results"

# --- Resource Settings ---
THREADS=8                     # Core CPU 
SORT_MEM_PER_THREAD="4G"      # ram per 1 Thread (8 threads x 4G = 32GB)

# # --- Derived variables ---
mkdir -p ${OUTPUT_DIR}

SAM_OUT="${OUTPUT_DIR}/${OUTPUT_PREFIX}.sam"
BAM_SORTED="${OUTPUT_DIR}/${OUTPUT_PREFIX}_sorted.bam"
VCF_OUT="${OUTPUT_DIR}/${OUTPUT_PREFIX}_sv.vcf"
SNF_OUT="${OUTPUT_DIR}/${OUTPUT_PREFIX}_sv.snf"

echo "Pipeline started at: $(date)"

# 1. Minimap2
echo "Running Minimap2..."
minimap2 -t $THREADS -ax map-pb $REF_GENOME $LONG_READS > $SAM_OUT

# 2. Samtools Sort
echo "Running Samtools sort..."
samtools sort -@ $THREADS -m $SORT_MEM_PER_THREAD $SAM_OUT -o $BAM_SORTED

# 3. Indexing
echo "Running Samtools index..."
samtools index -@ $THREADS $BAM_SORTED

# 4. Sniffles2
echo "Running Sniffles2..."
sniffles -i $BAM_SORTED -v $VCF_OUT --snf $SNF_OUT --reference $REF_GENOME --threads $THREADS

echo "Pipeline finished at: $(date)"