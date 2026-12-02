This repository contains scripts used for the analysis of sequence-derived physicochemical properties and structural properties of disordered proteins in the study **"Combination of sequence and structural descriptors for efficient classification of disordered and structured proteins."**

The repository provides scripts and command-line workflows for the analysis of:

1. Sequence-based physicochemical properties.
2. Solvent-accessible surface area (SASA).
3. Atomic packing density and cavity-related properties using Voronoia.
4. Radial distribution and amino acid abundance.
5. Radius of gyration (Rg).

The same set of analyses was also performed for the structured protein dataset using the corresponding sequences and structures (mentioned in the Supplementary Data file in the manuscript).

## Repository contents

The repository is organised as follows:

```text
STR_vs_DIS/
├── README.md
├── WORKFLOW.md
├── calculate_sequence_properties.py
├── run_voronoia_dis.sh
├── radial_distribution_calculation_dis.sh
├── radial_distribution_abundance_dis.sh
├── calculate_rg.py
├── seq_dis.fasta
├── pdb/
│   └── Input PDB structures (.pdb files)
├── NACCESS/
│   └── NACCESS-generated .asa files
└── radial_input/
    └── Input PDB structures for radial distribution analysis
```

**Note:** The input directories shown above illustrate the expected organisation of the data. Input datasets and generated results are not provided with the repository. Output directories are generated when the corresponding analyses are performed. For sequence properties, a single .fasta file of all the proteins is required. For structural properties, .pdb structure files are required from PDB Database. The corresponding PDB accession codes are available in Supplementary Data S1.

## Major Software or installation requirements

| Analysis | Software / package |

| Sequence properties | Python, Biopython, pandas |
| SASA | NACCESS, AWK |
| Atomic packing density and cavity analysis | Voronoia 1.0, Wine |
| Radial distribution | Bash, AWK, grep, sort, coreutils |
| Radius of gyration | Python, Biopython |

Python dependencies can be installed using:

```bash
pip install biopython pandas
```

For the Voronoia analysis, Voronoia 1.0 and Wine must be installed separately.

## Analysis scripts

### 1. Sequence-based physicochemical properties

**Script:** calculate_sequence_properties.py

Sequence-derived physicochemical properties were calculated using Biopython, particularly the ProteinAnalysis module.

**Input:**
- seq_dis.fasta – FASTA file containing disordered protein sequences.

**Output:**
- features_dis.csv – CSV file containing the calculated sequence-derived features.

**Features calculated:**
- Molecular weight
- Isoelectric point
- Instability index
- GRAVY score
- Aromaticity
- Amino acid composition
- Fractions of disorder-promoting and order-promoting amino acids

### 2. Solvent-accessible surface area (SASA)

**Tool:** NACCESS

SASA values were calculated using NACCESS. The resulting output from NACCESS .asa files were processed using AWK to calculate the total and average SASA values.

**Input:**
- Protein structure files processed using NACCESS.
- NACCESS-generated .asa files, for example, 1abc.asa.

**Output:**
- Individual .asa files containing atom-wise SASA information.
- Total protein SASA and average SASA per atom.

**AWK command used:**

```bash
awk '{sum+=substr($0, 55, 8)} END {print sum, sum/NR}' ./NACCESS/1abc.asa
```

The command extracts the SASA value from each atom record, calculates the sum of these values, and divides the sum by the total number of atom records (NR) to obtain the average SASA per atom.

### 3. Atomic packing density and cavity analysis

**Tool:** Voronoia 1.0  
**Script:** run_voronoia_dis.sh

Atomic packing density and cavity-related parameters were calculated using Voronoia. PDB structures of disordered proteins were processed in batch mode using Wine.

The script performs the following operations:

1. Runs Voronoia calculations on the input PDB structures.
2. Generates individual Voronoia report files.
3. Extracts the relevant parameters from the reports using grep, sed, and awk.
4. Combines the extracted parameters into a single summary file.

**Input:**
- pdb/ – Directory containing PDB structures of disordered proteins.

**Output:**
- dis_vor/ – Voronoia calculation outputs.
- dis_report/ – Individual Voronoia report files (.report.txt).
- data/summary_dis – Consolidated summary of extracted parameters.

**Parameters extracted:**
- Total number of atoms
- Average packing density
- Number of cavities
- Z-score-RMS

Before execution, the VORONOIA_DIR variable in the script must be updated to point to the local Voronoia installation directory.

### 4. Radial distribution and amino acid abundance

**Scripts:**
- radial_distribution_calculation_dis.sh
- radial_distribution_abundance_dis.sh

The radial distribution of protein atoms and amino acid abundance were analysed with respect to the geometric centre (Centroid) of individual protein structures using Bash and AWK.

**Step 1: Radial shell calculation**

The Centroid was calculated by taking the arithmetic mean of the X, Y, and Z coordinates of all protein atoms. The Euclidean distance of each atom from this centre was then calculated, and atoms were classified into three radial shells.

**Input:**
- Individual PDB files of disordered proteins.

**Output:**
- 2dist_and_com/ – Centroid coordinates and atom-wise radial distances.
- 3sorted_dist/ – Atom records sorted by increasing radial distance.
- 4dist/ – Atom records separated into three radial shells.
- 6dist_list/ – Number of atoms in each shell.

**Radial shells:**
- Inner shell: <30 Å
- Middle shell: 30–<60 Å
- Outer shell: ≥60 Å

**Step 2: Amino acid abundance calculation**

Unique residues were identified separately within each radial shell based on residue name, chain identifier, and residue number. The abundance of each of the 20 standard amino acids was then calculated for individual proteins in each shell.

**Input:**
- list – List of PDB identifiers generated during the radial distribution calculation.
- 4dist/ – Atom records assigned to the three radial shells.

**Output:**
- abundance/1_upto30/ – Inner-shell residue lists and amino acid abundance table.
- abundance/2_30to60/ – Middle-shell residue lists and amino acid abundance table.
- abundance/3_above60/ – Outer-shell residue lists and amino acid abundance table.

Each shell-specific directory contains individual unique-residue lists and an all_count_together.txt file summarising the abundance of the 20 amino acid types across proteins.

### 5. Radius of gyration (Rg)

**Script:** calculate_rg.py

The radius of gyration (Rg) was calculated from the Cα coordinates of protein structures using Biopython's Bio.PDB module.

The script calculates the centre of geometry of the collected Cα atoms and determines the radius of gyration as the root-mean-square distance of these atoms from the centre.

**Input:**
- list – Text file containing PDB identifiers, one identifier per line.
- pdb/ – Directory containing the corresponding PDB structure files.

**Output:**
- Rg_results.txt – Tab-separated file containing the PDB identifier, chain identifiers, number of Cα atoms, and calculated radius of gyration (Å).

The script checks for both uppercase and lowercase PDB filenames. If any structures for which the PDB file or Cα atoms are unavailable, they are recorded accordingly in the output file.

## Execution order

The following order is recommended:

1. Run calculate_sequence_properties.py using the disordered protein FASTA file.
2. Calculate SASA using NACCESS and process the resulting .asa files using AWK.
3. Run run_voronoia_dis.sh after configuring the Voronoia installation path and placing the input PDB files in pdb/.
4. Run the radial distribution calculation (radial_distribution_abundance_dis.sh) followed by the amino acid abundance calculation (radial_distribution_calculation_dis.sh).
5. Run calculate_rg.py using the PDB identifier list and corresponding PDB structures.

For the radial distribution and radius of gyration analyses, organise the input files as described in WORKFLOW.md and execute the scripts from the appropriate working directory.

## Additional documentation

Please refer to WORKFLOW.md for detailed descriptions of the input files, output directories, processing steps, and execution instructions for each analysis.

