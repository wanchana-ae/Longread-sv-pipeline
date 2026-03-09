# Long-Read Structural Variant (SV) Calling Pipeline

A simple and efficient Slurm-based bash script for mapping PacBio long reads to a reference genome and calling structural variants using Minimap2 and Sniffles2.

## 📌 Workflow Overview

1. **Mapping:** `minimap2` (optimized for PacBio reads using `map-pb`).
2. **Sorting:** `samtools sort` (configured for high-memory HPC nodes).
3. **Indexing:** `samtools index`.
4. **SV Calling:** `sniffles` (generates both VCF and SNF formats for single/multi-sample analysis).

## 🛠️ Prerequisites

Ensure the following tools are installed and available in your `PATH` or manageable via environment modules (`module load`):

* [Minimap2](https://github.com/lh3/minimap2)
* [Samtools](https://github.com/samtools/samtools)
* [Sniffles2](https://github.com/fritzsedlazeck/Sniffles)

## 🚀 Usage

Submit the job to Slurm:

```bash
sbatch run_call_sv_pacbio.sh
```

or run on local server

```bash
chmod +x run_local_sv.sh
./run_local_sv.sh
```

## Modify the script parameters

Open `run_call_sv_pacbio.sh` and update the file paths and Slurm directives to match your system.

* Slurm Settings: Adjust `#SBATCH --cpus-per-task`, `--mem`, and `--nodelist` based on your HPC configuration.

* Input Files:

  * `REF_GENOME`: Path to your reference genome (.fasta).

  * `LONG_READS`: Path to your PacBio reads (.fasta or .fastq).

* Output Prefix:
  * `OUTPUT_PREFIX`: Base name for your output files (e.g., Sample_A).

## 📁 Outputs

The script will generate a ./results directory containing:

* `*.sam` - Raw mapping file (can be very large, consider deleting after sorting).

* `*_sorted.bam` & `*.bam.bai` - Sorted mapping file and its index.

* `*_sv.vcf` - Standard Variant Call Format file containing the structural variants.

* `*_sv.snf` - Sniffles2 binary format, useful for joint calling across multiple samples.

## 💡 Notes for High Performance Computing (HPC)

Memory Management: `samtools sort` is highly memory-dependent. The script sets `-m 7G` per thread. If you run 32 threads, it will use up to `32 * 7 = 224GB` of RAM. Ensure your requested `#SBATCH --mem` is slightly higher than this total (e.g., 256GB).

Multi-sample SV Calling: If you are processing multiple samples, you can run this script for each sample to generate the `.snf` files, and then use Sniffles2 to combine them for population-level SV calling.
