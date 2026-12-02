#!/usr/bin/env python3

import os
import math
from Bio.PDB import PDBParser


pdb_folder = "pdb"
list_file = "list"
output_file = "Rg_results.txt"

parser = PDBParser(QUIET=True)


def calculate_rg(atoms):


    if len(atoms) == 0:
        return None

    # Coordinates
    coords = [atom.coord for atom in atoms]

    # Center of geometry
    n = len(coords)

    center = [
        sum(coord[0] for coord in coords) / n,
        sum(coord[1] for coord in coords) / n,
        sum(coord[2] for coord in coords) / n
    ]

    # Rg^2
    rg_squared = sum(
        (coord[0] - center[0]) ** 2 +
        (coord[1] - center[1]) ** 2 +
        (coord[2] - center[2]) ** 2
        for coord in coords
    ) / n

    return math.sqrt(rg_squared)


with open(list_file, "r") as f:
    pdb_ids = [
        line.strip()
        for line in f
        if line.strip()
    ]


with open(output_file, "w") as out:

    out.write(
        "PDB_ID\tChains\tCA_atoms\tRg_Angstrom\n"
    )

    for pdb_id in pdb_ids:

        pdb_file = os.path.join(
            pdb_folder,
            pdb_id + ".pdb"
        )

        # Also check lowercase filename
        if not os.path.isfile(pdb_file):
            pdb_file = os.path.join(
                pdb_folder,
                pdb_id.lower() + ".pdb"
            )

        if not os.path.isfile(pdb_file):
            print(f"{pdb_id}: PDB file not found")
            out.write(
                f"{pdb_id}\tNA\t0\tNA\n"
            )
            continue

        try:
            structure = parser.get_structure(
                pdb_id,
                pdb_file
            )

            # Use first model
            model = next(structure.get_models())

            ca_atoms = []
            chains = []

            for chain in model:

                chain_ca = []

                for residue in chain:

                    # Ignore hetero residues/water
                    if residue.id[0] != " ":
                        continue

                    # Only amino-acid residues having CA
                    if "CA" in residue:
                        chain_ca.append(
                            residue["CA"]
                        )

                if chain_ca:
                    chains.append(chain.id)
                    ca_atoms.extend(chain_ca)

            # Calculate Rg
            rg = calculate_rg(ca_atoms)

            if rg is None:
                out.write(
                    f"{pdb_id}\tNA\t0\tNA\n"
                )
                print(f"{pdb_id}: no C-alpha atoms found")
                continue

            chain_string = ",".join(chains)

            out.write(
                f"{pdb_id}\t"
                f"{chain_string}\t"
                f"{len(ca_atoms)}\t"
                f"{rg:.3f}\n"
            )

            print(
                f"{pdb_id}: "
                f"chains={chain_string}, "
                f"CA={len(ca_atoms)}, "
                f"Rg={rg:.3f} Å"
            )

        except Exception as e:

            print(f"{pdb_id}: ERROR - {e}")

            out.write(
                f"{pdb_id}\tERROR\t0\tNA\n"
            )


print("\nDone.")
print(f"Results written to: {output_file}")
