from Bio import SeqIO
from Bio.SeqUtils.ProtParam import ProteinAnalysis
import pandas as pd

# Disorder-promoting and order-promoting amino acids
disorder_residues = {'G', 'A', 'P', 'E', 'K', 'S', 'Q', 'D'}
order_residues = {'C', 'W', 'Y', 'I', 'L', 'V', 'F', 'N', 'T'}

# Calculate sequence-based properties
def compute_features(seq):
    protein = ProteinAnalysis(str(seq))
    
    # Amino acid composition (fractional values)
    aa_comp = protein.amino_acids_percent  

    # Fraction of disorder-promoting and order-promoting residues
    disorder_fraction = sum(aa_comp[aa] for aa in disorder_residues if aa in aa_comp)
    order_fraction = sum(aa_comp[aa] for aa in order_residues if aa in aa_comp)
    
    return {
        "Molecular_Weight": protein.molecular_weight(),
        "Isoelectric_Point": protein.isoelectric_point(),
        "Instability_Index": protein.instability_index(),
        "GRAVY_Score": protein.gravy(),
        "Aromaticity": protein.aromaticity(),
        "Disorder_Fraction": disorder_fraction,
        "Order_Fraction": order_fraction,
        **aa_comp  # Adding amino acid composition as separate columns
    }


def process_fasta(file_name, output_csv):
    data = []
    
    for record in SeqIO.parse(file_name, "fasta"):
        features = compute_features(record.seq)
        features["Protein_ID"] = record.id  
        data.append(features)

    
    df = pd.DataFrame(data)
    df.to_csv(output_csv, index=False)
    print(f"Features saved to {output_csv}")


process_fasta("seq_dis.fasta", "features_dis.csv")

