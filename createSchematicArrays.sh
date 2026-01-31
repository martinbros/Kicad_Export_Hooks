#!/bin/bash
#https://stackoverflow.com/questions/16860877/remove-an-element-from-a-bash-array
declare -a globPaths=()  # Array of .kicad_sch file paths
declare -a globUUID=()  # Array of .kicad_sch UUID

declare -a globParentPath=()  # Array of .kicad_sch file paths identified as parent sheets
declare -a globParentUUID=()  # Array of .kicad_sch UUID identified as parent sheets

declare -a globUpdatePath=()

declare -a fileSource=()

trackedFiles=( $(git ls-tree --full-tree --name-only -r HEAD) )  # Retrieves tracked Git files
diffedFiles=( $(git diff --name-only HEAD) )  # Retrieves files that have made changes

pairPathToId(){

	for idx in "${!trackedFiles[@]}"
	do
		IFS='.' read -a ext <<< "${trackedFiles[$idx]}"  # Get file's extension
		
		if [ "${ext[-1]}" = "kicad_sch" ]; then  # If the file is a schematic
			# Get the first UUID in sheet, add it to array
			globUUID+=($(grep -E [0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12} ${trackedFiles[$idx]} -o | head -1))
			
			# Add the path to the array
			globPaths+=(${trackedFiles[$idx]})
		fi
	done
}

identifyParent(){
	local proPath=$1
	local foundUUID=0
	local foundParent=0

	# Retrieve array of UUIDs
	local sheetsUUID=($(grep -E [0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12} $proPath -o))
	
	# Retrieve array of sheet names
	local sheetsName=($(awk '/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/{getline; print}' $proPath))
	
	#declare -p sheetsUUID
	#declare -p sheetsName
	
	# Iterate through the sheets found in the project file, identify the parent UUID
	for keyName in "${!sheetsName[@]}"
	do
		if [ ${sheetsName[$keyName]} = "\"Root\"" ]; then  # Identify which element is the parent sheet
			globParentUUID+=(${sheetsUUID[$keyName]})
			foundParent=1
			break
		fi
	done

	if [ $foundParent = 0 ]; then
		echo "################ Could not find parent in project file: "$proPath
		exit 0
	fi
	
	
	# Iterate through the "globUUID" and find the ID that matches
	for idx in "${!globUUID[@]}"
	do
		if [ ${globUUID[$idx]} = ${sheetsUUID[$keyName]} ]; then  # Identify the found ID matches the large source
			globParentPath+=(${globPaths[$idx]})
			foundUUID=1
			break
		fi
	done

	if [ $foundUUID = 0 ]; then
		echo "################ Could not pair parent UUID in project file to built UUID array: "$proPath
		exit 0
	fi
}

findParentsAndPairPath(){
	for idx in "${!trackedFiles[@]}"
	do
		IFS='.' read -a ext <<< "${trackedFiles[$idx]}"  # Get file's extension
		
		if [ "${ext[-1]}" = "kicad_pro" ]; then  # If the file is a project file
			identifyParent ${trackedFiles[$idx]}		
		fi
	done
}

identifyPath(){
	local schPath=$1
	local foundMatch=0

	# Iterate through the parent UUID, identify if UUID is in schematic
	for idx in "${!globParentUUID[@]}"
	do
		# Retrieve array of UUIDs
		local foundUUID=($(grep -E ${globParentUUID[$idx]} $schPath -o))
		#declare -p foundUUID
		
		if [ "${#foundUUID[@]}" != 0 ]; then
			globUpdatePath+=(${globParentPath[$idx]})
			foundMatch=1
			break
		fi
	done

	if [ $foundMatch = 0 ]; then
		echo "################ Could not pair sub-sheet to parent: "$schPath
		exit 0
	fi
}

pairSheetToParentPath(){
	for idx in "${!fileSource[@]}"
	do
		IFS='.' read -a ext <<< "${fileSource[$idx]}"  # Get file's extension
		
		if [ "${ext[-1]}" = "kicad_sch" ]; then  # If the file is a schematic file
			identifyPath ${fileSource[$idx]}
		fi
	done

	IFS=" " read -r -a globUpdatePath <<< "$(tr ' ' '\n' <<< "${globUpdatePath[@]}" | sort -u | tr '\n' ' ')"  # Remove duplicate entries
}

whichFiles(){
	if [ -d "$outDir" ]; then  # If the output directory exists as defined in "generateDeliverables.sh"
		echo Directory Does Exist
		echo
		fileSource=("${diffedFiles[@]}")
	else
		echo Directory Does Not Exist
		echo
		fileSource=("${trackedFiles[@]}")
	fi
	#declare -p fileSource
}

pairPathToId  # From "trackedFiles", fill arrays "globUUID" and "globPaths" with pairs

echo
echo All schematic files tracked 
for idx in "${!globPaths[@]}"
do
	echo ${globPaths[$idx]} : ${globUUID[$idx]}
done
echo


findParentsAndPairPath  # From "trackedFiles", find kicad_pro files, pass to function identifyParent, fill "globUUID" with UUID of parent sheets
whichFiles  # If export directory exists, source from diffed files, else source from tracked files
pairSheetToParentPath  # Given the source of files, find UUID of a parent and fill "globUpdatePath" with paths of schematic files to be used to generate deliverables

echo All parent sheets
for idx in "${!globParentPath[@]}"
do
	echo ${globParentPath[$idx]} : ${globParentUUID[$idx]}
done
echo

echo All sheets to be updated
for idx in "${!globUpdatePath[@]}"
do
	echo ${globUpdatePath[$idx]}
done
echo