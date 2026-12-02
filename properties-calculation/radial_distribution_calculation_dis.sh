#!/bin/bash

# Creating directories for amino acid abundance in each shell

mkdir -p abundance abundance/1_upto30 abundance/2_30to60 abundance/3_above60


# Read list of PDB ids

x=$(cat list)

for i in $x

do

	awk '{print substr($0,18,3), substr($0,22,1), substr($0,23,4)}' ./4dist/${i}_1_upto30 | awk '!seen[$2$3]++' > ./abundance/1_upto30/${i}_ab1
	
	awk '{print substr($0,18,3), substr($0,22,1), substr($0,23,4)}' ./4dist/${i}_2_30to60 | awk '!seen[$2$3]++' > ./abundance/2_30to60/${i}_ab2
	
	awk '{print substr($0,18,3), substr($0,22,1), substr($0,23,4)}' ./4dist/${i}_3_above60 | awk '!seen[$2$3]++' > ./abundance/3_above60/${i}_ab3


done



# Amino acid types
amino_acids="ALA CYS ASP GLU PHE GLY HIS ILE LYS LEU MET ASN PRO GLN ARG SER THR VAL TRP TYR"


# Inner shell: <30 Å

echo "PDBid,ALA,CYS,ASP,GLU,PHE,GLY,HIS,ILE,LYS,LEU,MET,ASN,PRO,GLN,ARG,SER,THR,VAL,TRP,TYR" > ./abundance/1_upto30/all_count_together.txt

for file in ./abundance/1_upto30/*ab1
do
    line="$(basename "$file")"

    for aa in $amino_acids
    do
        count=$(grep -c "$aa" "$file")
        line="$line,$count"
    done

    echo "$line" >> ./abundance/1_upto30/all_count_together.txt

done


# For Middle shell: 30–60 Å

echo "PDBid,ALA,CYS,ASP,GLU,PHE,GLY,HIS,ILE,LYS,LEU,MET,ASN,PRO,GLN,ARG,SER,THR,VAL,TRP,TYR"  > ./abundance/2_30to60/all_count_together.txt

for file in ./abundance/2_30to60/*ab2
do
    line="$(basename "$file")"

    for aa in $amino_acids
    do
        count=$(grep -c "$aa" "$file")
        line="$line,$count"
    done

    echo "$line" >> ./abundance/2_30to60/all_count_together.txt

done


# Outer shell: >60 Å

echo "PDBid,ALA,CYS,ASP,GLU,PHE,GLY,HIS,ILE,LYS,LEU,MET,ASN,PRO,GLN,ARG,SER,THR,VAL,TRP,TYR" > ./abundance/3_above60/all_count_together.txt

for file in ./abundance/3_above60/*ab3
do
    line="$(basename "$file")"

    for aa in $amino_acids
    do
        count=$(grep -c "$aa" "$file")
        line="$line,$count"
    done

    echo "$line" >> ./abundance/3_above60/all_count_together.txt

done


