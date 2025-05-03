#!/usr/bin/env bash

findExtension(){
	local extension=$1
	
	IFS=$'\n'
	array=( $(git ls-tree --full-tree --name-only -r HEAD) )  # Retrives tracked Git files
	#array=( $(git diff --name-only) )  # Retrives files that have made changes

	for key in "${!array[@]}"
	do 
		IFS='.' read -a ext <<< "${array[$key]}"
		IFS='/' read -a directories <<< "${array[$key]}"
		IFS='.' read -a file <<< "${directories[-1]}"
		
		if [ "${ext[-1]}" = $extension ]; then  # Check if the file name has the "kicad_sch" extension
			if [ "${#directories[@]}" -gt 1 ]; then  # Check if file is in a sub-directory
				if [ "${directories[-2]}" = "${file[-2]}" ]; then  # Check if sub-directory name matches file name
					echo "${array[$key]}"
				fi
			fi
		fi
	done
}

#Find source files, it must match its parent folder's name
parentFilePaths=$(findExtension "kicad_sch")
IFS=$'\n' parentFilePaths=($parentFilePaths)

declare -p parentFilePaths