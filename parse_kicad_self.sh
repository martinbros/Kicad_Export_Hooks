#!/bin/bash

# Regex for UUID: [0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}

# Main script execution
if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <path_to_kicad_sch_file>"
    exit 1
fi

input_file="$1"

# Check if the file exists
if [[ ! -f "$input_file" ]]; then
    echo "Error: File '$input_file' not found!"
    exit 1
fi

# Parse the KiCad schematic and get project info
projects=( $(grep -o '(?<=[(]project[ ]["])(.*)(?=["])' $input_file -P) )  # Get projects within schematic
IFS=" " read -r -a projects <<< "$(tr ' ' '\n' <<< "${projects[@]}" | sort -u | tr '\n' ' ')"  # Remove duplicate entries
declare -p projects