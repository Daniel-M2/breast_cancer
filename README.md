# Breast Cancer Genetic Risk Evaluation

---

## 📌 Program Description
This program evaluates raw data sequence quality acquired from Illumina HiSeq 2000, data trimming, sequence alignment processing, variant calling, and sequence visualization on igv.

---

## 📖 Problem Background
A female with a family history of Breast cancer underwent genetic testing to evaluate whether she carries a hereditary predisposition to the disease. Several members of her family, including a close relative, had previously been diagnosed with breast cancer. To assess the presence of germline mutations associated with hereditary breast cancer, targeted sequencing was performed focusing on the genes BRCA1 and BRCA2.

**Sampling method:**
- Peripheral blood sample ⟶ Germline Analysis
- Sequencing tools = Illumina HiSeq 2000
- Library = Illumina TruSeq3-SE (single-end)
---

## 🎯 Project Objective
The goal of this project are:

- Discover pathogenic mutation variant within the sample
- Likelihood of cancer type (breast, pancreatic, or ovarium cancer)
- Determine mutation genotype (homozygous or heterozygous)

---

## 📊 Dataset Information

The genetic sample was acquired through:
- Peripheral **blood sample** ⟶ Germline Analysis
- Sequencing tools = **Illumina HiSeq 2000**
- Library = Illumina **TruSeq3-SE** (single-end)

---

## ⚙️ Methodology

### 1. Data Cleaning
- Remove adapter and contamination bias
- Ensure reads' phred score > 28
- Low sequence duplication level

### 2. Data Filtering
Filtering data using `Trimmomatic` library. Below are the following parameters:
```
ILLUMINACLIP:TruSeq3-SE.fa:2:30:10:2:True LEADING:30 TRAILING:30 MINLEN:36 HEADCROP:15 TAILCROP:5
```

### 3. Sequence Alignment
Good quality reads are aligned towards human reference genome **(GRCh38)**.

- Converting `.fastq` file to `.sam`
- Converting `.sam` file to `.bam` (encode the `.sam` to binary to reduce memory & file size)

### 4. Post Alignment Processing
- Marking duplicates reads using `Picard` library
- Re-evaluating sequence alignment quality using `BQSR` in `GATK` library

### 5. Variant Calling
- Apply `gatk VariantFiltration` to filter the chromosome location of BRCA1 and BRCA2
- Analyze the important information (genotype, mutation significance, HGVS, mutation variant, etc.)

## 🛠️ Technology Stack & Libraries

| Library | Function |
|---|---|
| FastQC | Quality Control |
| Trimmomatic | Data Trimming |
| GATK | BQSR & Variant Calling |
| IGV | Data Visualization |

## 📂 Project Structure

Access this ➡️ [Presentation File](https://canva.link/0gvv8u90h490bbd)

```text
├── case_R1.fastq.gz          # Forward sequencing raw data
├── case_R2.fastq.gz          # Reverse-complement sequencing raw data
├── code.sh                   # Command line syntax for data processing
└── README.md                 # Project outline
```

