#!/bin/bash


# Create separate directories

mkdir -p 2dist_and_com 3sorted_dist 4dist 6dist_list


# Process each PDB structure id
x=$(cat list)

for i in $x
do

    # Calculate geometric centre (centroid of the structure) using the average of X, Y and Z coordinates
    com_x=$(awk '{sum+=substr($0,31,8); n++} END {if (n>0) print sum/n;}' ${i}.pdb)
    com_y=$(awk '{sum+=substr($0,39,8); n++} END {if (n>0) print sum/n;}' ${i}.pdb)
    com_z=$(awk '{sum+=substr($0,47,8); n++} END {if (n>0) print sum/n;}' ${i}.pdb)

    # Keeping centroid coordinates as the first line
    echo {$com_x, $com_y, $com_z} > ./2dist_and_com/${i}_out

    # Calculate distance of each atom from the centroid
    awk -v com_x=$com_x -v com_y=$com_y -v com_z=$com_z '{
        if (substr($0, 1, 4) == "ATOM")
        {
            x = substr($0, 31, 8)
            y = substr($0, 39, 8)
            z = substr($0, 47, 8)

            dx = x - com_x
            dy = y - com_y
            dz = z - com_z

            distance = sqrt(dx*dx + dy*dy + dz*dz)

            print substr($0, 1, 55), distance
        }
    }' ${i}.pdb >> ./2dist_and_com/${i}_out



    # Sort atoms in ascending order of radial distance
    sort -n -k1.55 ./2dist_and_com/${i}_out  > ./3sorted_dist/${i}_sort_dist


    # Separate atoms into three radial shells


    # Inner shell: <30 Å

    grep "^ATOM" ./3sorted_dist/${i}_sort_dist |  awk '{value = substr($0, 55, 9); gsub(/^[ \t]+|[ \t]+$/, "", value); if (value + 0 < 30.0) print}'  > ./4dist/${i}_1_upto30


    # Middle shell: 30–60 Å

    grep "^ATOM" ./3sorted_dist/${i}_sort_dist |  awk '{value = substr($0, 55, 9); gsub(/^[ \t]+|[ \t]+$/, "", value); if (value + 0 >= 30.0 && value + 0 < 60.0) print}' > ./4dist/${i}_2_30to60


    # Outer shell: >60 Å

    grep "^ATOM" ./3sorted_dist/${i}_sort_dist |  awk '{value = substr($0, 55, 9); gsub(/^[ \t]+|[ \t]+$/, "", value); if (value + 0 >= 60.0) print}'  > ./4dist/${i}_3_above60


    # Print the ids which are done
    echo $i >> list_done

done


# Counting number of atoms in each radial shell
wc -l ./4dist/*1_upto30 > ./6dist_list/1_upto30
wc -l ./4dist/*2_30to60 > ./6dist_list/2_30to60
wc -l ./4dist/*3_above60 > ./6dist_list/3_above60


