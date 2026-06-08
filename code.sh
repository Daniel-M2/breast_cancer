# Data QC Check
conda activate 1.readq # environment for FastQC
fastqc case3_R1.fastq.gz
fastqc case3_R2.fastq.gz


# Data Trimming 
trimmomatic PE \
case3_R1.fastq.gz case3_R2.fastq.gz \
case3_R1_paired.fastq.gz case3_R1_unpaired.fastq.gz \
case3_R2_paired.fastq.gz case3_R2_unpaired.fastq.gz \
ILLUMINACLIP:TruSeq3-SE.fa:2:30:10:2:True LEADING:30 TRAILING:30 MINLEN:36 HEADCROP:15 TAILCROP:5

# Alignment
## .fastq to .sam
conda activate 2.mapreads # environment for alignment

bwa mem -t 1 \      
-R '@RG\tID:a1\tSM:nor\tPL:ILLUMINA\tLB:lib1\tPU:f_1' \
~/capstone/reference/Homo_sapiens_assembly38.fasta \
~/capstone/capstone_project/case3_R1_paired.fastq.gz \
~/capstone/capstone_project/case3_R2_paired.fastq.gz \
> ~/capstone/outfile_fp/breast_cancer.sam

## .sam to .bam
samtools view -Shb \
-o ~/capstone/outfile_fp/breast_cancer.bam \
~/capstone/outfile_fp/breast_cancer.sam

samtools sort \
-o ~/capstone/outfile_fp/bc-sorted.bam \
~/capstone/outfile_fp/breast_cancer.bam

samtools index \
~/capstone/outfile_fp/bc-sorted.bam

# Post-Alignment process
## Marking duplicates sequence
picard MarkDuplicates \
INPUT=$HOME/capstone/outfile_fp/bc-sorted.bam \
METRICS_FILE=$HOME/capstone/outfile_fp/bc-met.txt \
OUTPUT=$HOME/capstone/outfile_fp/bc-dedup.bam \
CREATE_INDEX=true

## Quality Score evaluation of sequence alignment
gatk BaseRecalibrator \
-R $HOME/capstone/reference/Homo_sapiens_assembly38.fasta \
-I $HOME/capstone/outfile_fp/bc-dedup.bam \
--known-sites $HOME/capstone/reference/Homo_sapiens_assembly38.known_indels.vcf.gz \
-O $HOME/capstone/outfile_fp/breast_cancer.grp

gatk ApplyBQSR -R ~/capstone/reference/Homo_sapiens_assembly38.fasta \
-I  ~/capstone/outfile_fp/bc-dedup.bam \
-bqsr ~/capstone/outfile_fp/breast_cancer.grp \
-O ~/capstone/outfile_fp/bc-bqsr.bam

# Variant Calling
conda activate 3.varcall #Variant calling env

gunzip clinvar.vcf.gz
awk 'BEGIN{OFS="\t"} /^#/ {print; next} {$1="chr"$1; print}' clinvar.vcf > clinvar_chr.vcf
bgzip clinvar_chr.vcf
tabix -p vcf clinvar_chr.vcf.gz

## Filter BRCA1 & BRCA2 only
gatk HaplotypeCaller \
-L chr13 \
-L chr17 \
-R ~/capstone/reference/Homo_sapiens_assembly38.fasta \
-I ~/capstone/outfile_fp/bc-bqsr.bam \
-O ~/capstone/outfile_fp/bc-germline.vcf

## Filter params
gatk VariantFiltration \
-R ~/capstone/reference/Homo_sapiens_assembly38.fasta \
-V ~/capstone/outfile_fp/bc-germline.vcf \
-O ~/capstone/outfile_fp/bc-germline_filtered.vcf \
--filter-name "QD2" --filter-expression "QD < 2.0" \
--filter-name "FS60" --filter-expression "FS > 60.0" \
--filter-name "MQ40" --filter-expression "MQ < 40.0"

## Compress vcf file
bgzip ~/capstone/outfile_fp/bc-germline_filtered.vcf
tabix -p vcf ~/capstone/outfile_fp/bc-germline_filtered.vcf.gz

## Annotate variants
bcftools annotate \
-a ~/capstone/reference/clinvar_chr.vcf.gz \
-c ID,INFO \
-h <(bcftools view -h ~/capstone/reference/clinvar_chr.vcf.gz | grep "^##INFO=") \
~/capstone/outfile_fp/bc-germline_filtered.vcf.gz \
-Oz -o ~/capstone/outfile_fp/bc-germline_filtered_annotated.vcf.gz
