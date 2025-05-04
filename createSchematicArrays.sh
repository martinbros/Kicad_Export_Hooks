#!/bin/bash
#https://stackoverflow.com/questions/16860877/remove-an-element-from-a-bash-array
declare -a globPaths=()
declare -a globParent=()
declare -a globUUIDs=()

trackedFiles=( $(git ls-tree --full-tree --name-only -r HEAD) )  # Retrieves tracked Git files
#declare -p trackedFiles

findPathsAndIds(){

	for idx in "${!trackedFiles[@]}"
	do
		IFS='.' read -a ext <<< "${trackedFiles[$idx]}"  # Get file's extension
		
		if [ "${ext[-1]}" = "kicad_sch" ]; then  # If the file is a schematic
			# Get the first UUID in sheet, add it to array
			globUUIDs+=($(grep -P [0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12} ${trackedFiles[$idx]} -o | head -1))
			
			# Add the path to the array
			globPaths+=(${trackedFiles[$idx]})
		fi
	done

	# Fill globParent so that it is the same size as the others
	for ix in "${!globPaths[@]}"
	do
		globParent+=("idx")
	done
}

identifyParent(){
	local proPath=$1
	local parentUUID="notFound"
	local parentIndex="notFound"

	# Retrieve array of UUIDs
	local sheetsUUID=($(grep -P [0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12} $proPath -o))
	
	# Retrieve array of sheet names
	local sheetsName=($(awk '/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/{getline; print}' $proPath))
	
	#declare -p sheetsUUID
	#declare -p sheetsName

	# Iterate through the sheets found in the project file, identify the parent UUID
	for keyName in "${!sheetsName[@]}"
	do
		if [ ${sheetsName[$keyName]} = "\"Root\"" ]; then  # Identify which element is the parent sheet
			parentUUID=${sheetsUUID[$keyName]}
		fi
	done
	
	######################
	# Put in an exception here if root was not found
	######################
		
	# Find the index of the parent UUID in "globUUIDs"
	for keyID in "${!globUUIDs[@]}"
	do
		if [ ${globUUIDs[$keyID]} = $parentUUID ]; then
			parentIndex=$keyID			
		fi
	done

	######################
	# Put in an exception here if parent index could not be identified
	######################
}

findParents(){
	for idx in "${!trackedFiles[@]}"
	do
		IFS='.' read -a ext <<< "${trackedFiles[$idx]}"  # Get file's extension
		
		if [ "${ext[-1]}" = "kicad_pro" ]; then  # If the file is a project file
			identifyParent ${trackedFiles[$idx]}		
		fi
	done
}

findPathsAndIds
findParents

#declare -p globPaths
#declare -p globParent
#declare -p globUUIDs

for idx in "${!globPaths[@]}"
do
	echo ${globPaths[$idx]} : ${globUUIDs[$idx]} : ${globParent[$idx]}
done
echo
