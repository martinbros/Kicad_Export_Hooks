#!/usr/bin/env bash

#TODO longterm
# - Figure out how adding date works
# - Only generate if there is a Change
#	- Easy for parent schematic, need to figure out how changes in sub-pages can be linked back to parent

output="release" # Directory to put exports

generateBom(){
	local schemPath=$1
	local outputDirectory=$2
	IFS='/' read -a directories <<< $1
	IFS='.' read -a file <<< "${directories[-1]}"
	local fileName="./$outputDirectory/${file[-2]}_bom.csv"
	
	if test -f "$fileName"; then  # Change to check if the file exists
		echo "Deleting File: "$fileName
		rm $fileName
	fi
		
	#kicad-cli sch export bom circuitSchematic/circuitSchematic.kicad_sch --fields 'Reference,Value,Footprint,${QUANTITY},${DNP},MFG,MPN' --labels 'Refs,Value,Footprint,Qty,DNP,Manufacturer,Manufacturer Part Number'
	#kicad-cli sch export bom circuitSchematic/circuitSchematic.kicad_sch --fields 'Reference,Value,${QUANTITY},${DNP},MFG,MPN' --labels 'Refs,Value,Qty,DNP,Manufacturer,Manufacturer Part Number' --group-by "MPN"
	kicad-cli sch export bom $schemPath -o $fileName --fields '*'

	echo
}

generateSvg(){
	local schemPath=$1
	local outputDirectory=$2
	IFS='/' read -a directories <<< $1
	IFS='.' read -a file <<< "${directories[-1]}"
	local outDir="./$outputDirectory/svg_${file[-2]}"
	
	if [ -d "$outDir" ]; then
		echo "Deleting Folder: "$outDir
		rm -rf $outDir
	fi
	
	kicad-cli sch export svg $schemPath -o $outDir
	echo
}

generatePdf(){
	local schemPath=$1
	local outputDirectory=$2
	IFS='/' read -a directories <<< $1
	IFS='.' read -a file <<< "${directories[-1]}"
	local fileName="./$outputDirectory/${file[-2]}_sch.pdf"
	
	if test -f "$fileName"; then  # Change to check if the file exists
		echo "Deleting File: "$fileName
		rm $fileName
	fi
	
	kicad-cli sch export pdf $schemPath -o $fileName
	echo
}

exportSvg(){
	local schemPath=$1
	local outputDirectory=$2
	IFS='/' read -a directories <<< $1
	IFS='.' read -a file <<< "${directories[-1]}"
	local fileName="./$outputDirectory/${file[-2]}_brd.svg"
	
	if test -f "$fileName"; then  # Change to check if the file exists
		echo "Deleting File: "$fileName
		rm $fileName
	fi
	
	kicad-cli pcb export svg $schemPath -o $fileName -l "B.Cu,F.Cu,B.Silkscreen,F.Silkscreen,Edge.Cuts" --mode-single
	echo
}

exportPdf(){
	local schemPath=$1
	local outputDirectory=$2
	IFS='/' read -a directories <<< $1
	IFS='.' read -a file <<< "${directories[-1]}"
	local fileName="./$outputDirectory/${file[-2]}_brd.pdf"
	
	if test -f "$fileName"; then  # Change to check if the file exists
		echo "Deleting File: "$fileName
		rm $fileName
	fi
	
	kicad-cli pcb export pdf $schemPath -o $fileName -l "B.Cu,F.Cu,B.Silkscreen,F.Silkscreen,Edge.Cuts" --mode-single --ibt
	echo
}

exportGbs(){
	local schemPath=$1
	local outputDirectory=$2
	IFS='/' read -a directories <<< $1
	IFS='.' read -a file <<< "${directories[-1]}"
	local outDir="./$outputDirectory/gbs_${file[-2]}"
	
	if [ -d "$outDir" ]; then
		echo "Deleting Folder: "$outDir
		rm -rf $outDir
	fi
	
	kicad-cli pcb export gerbers $schemPath -o $outDir --board-plot-params
	echo
	kicad-cli pcb export drill $schemPath -o $outDir
	echo
	kicad-cli pcb export pos $schemPath -o $outDir"/${file[-2]}.pos"
	echo
	
}

findExtension(){
	local extension=$1
	
	IFS=$'\n'
	array=( $(git ls-tree --full-tree --name-only -r HEAD) )  # Retrives tracked Git files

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

ruleCheck(){
	local filePath=$1
	IFS='.' read -a ext <<< "$filePath"
	
	
	if [ "${ext[-1]}" = "kicad_sch" ]; then
		kicad-cli sch erc $filePath --exit-code-violations --severity-error
		status=$?
		echo
		if [ $status -eq 5 ]; then
			echo "ERC has errors. Please correct: "$filePath
			echo
			return 1
		fi
		return 0
	fi
	
	if [ "${ext[-1]}" = "kicad_pcb" ]; then
		kicad-cli pcb drc $filePath --exit-code-violations --severity-error
		status=$?
		echo
		if [ $status -eq 5 ]; then
			echo "DRC has errors. Please correct: "$filePath
			echo
			return 1
		fi
		return 0
	fi
}

#Find source files, it must match its parent folder's name
schemFilePaths=$(findExtension "kicad_sch")
boardFilePaths=$(findExtension "kicad_pcb")
IFS=$'\n' schemFilePaths=($schemFilePaths)
IFS=$'\n' boardFilePaths=($boardFilePaths)

#declare -p schemFilePaths
#declare -p boardFilePaths

if [ "${#schemFilePaths[@]}" -lt 1 ]; then
	if [ "${#boardFilePaths[@]}" -lt 1 ]; then
		echo "Could not find source files. Please correct"
		echo
		exit 0
	fi
fi

branch="$(git rev-parse --abbrev-ref HEAD)" # Get the Git branch
outDir="${output}_${branch}" # Combine argument folder and git branch

for idx in "${!schemFilePaths[@]}"
do
	# Check if schematic passes Rule Check
	ruleCheck ${schemFilePaths[$idx]}
	if [ $? -eq 1 ]; then
		break
	fi
	
	# Generate Deliverables
	generatePdf ${schemFilePaths[$idx]} $outDir
	generateBom ${schemFilePaths[$idx]} $outDir
	generateSvg ${schemFilePaths[$idx]} $outDir
	git add ./$outDir
done

for idx in "${!boardFilePaths[@]}"
do
	# Check if the board passes Rule Check
	ruleCheck ${boardFilePaths[$idx]}
	if [ $? -eq 1 ]; then
		break
	fi
	
	#Generate Deliverables
	exportSvg ${boardFilePaths[$idx]} $outDir
	exportPdf ${boardFilePaths[$idx]} $outDir
	exportGbs ${boardFilePaths[$idx]} $outDir
	git add ./$outDir
done


