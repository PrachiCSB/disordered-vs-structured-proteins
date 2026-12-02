
#!/bin/bash

# Directories
VORONOIA_DIR="/path_to/Voronoia_1.0_Linux"
PDB_DIR="./pdb"
VOR_DIR="./dis_vor"
REPORT_DIR="./dis_report"
DATA_DIR="./data"

# Create output directories
mkdir -p "$VOR_DIR" "$REPORT_DIR" "$DATA_DIR"


# Step 1: Run Voronoia calculations
wine "$VORONOIA_DIR/Voronoia.exe" calc -e "$VORONOIA_DIR/data/get_volume.exe" -d "$PDB_DIR" -o "$VOR_DIR"


# Step 2: Generate Voronoia reports
wine "$VORONOIA_DIR/Voronoia.exe" report -d "$VOR_DIR" -o "$VOR_DIR"


# Step 3: Move report files to the report directory
mv "$VOR_DIR"/*.report.txt "$REPORT_DIR"/


# Step 4: Extract parameters from individual report files
echo -e "Filename\tTotal_Atoms\tAvg_Packing_Density\tNum_Cavities\tZ-Score-RMS" > "$DATA_DIR/summary_dis"

for file in "$REPORT_DIR"/*.report.txt; do

    [ -f "$file" ] || continue

    filename=$(basename "$file" .report.txt)

    total_atoms=$(grep -m1 "total atoms in structure" "$file" | sed 's/[[:space:]]*$//' | awk '{print $NF}')
    avg_packing=$(grep -m1 "average packing density" "$file" | sed 's/[[:space:]]*$//' | awk '{print $NF}')
    num_cavities=$(grep -m1 "number of cavities" "$file" | sed 's/[[:space:]]*$//' | awk '{print $NF}')
    z_score=$(grep -m1 "z-score-rms" "$file" | sed 's/[[:space:]]*$//' | awk '{print $NF}')

    echo -e "$filename\t$total_atoms\t$avg_packing\t$num_cavities\t$z_score" >> "$DATA_DIR/summary_dis"

done

