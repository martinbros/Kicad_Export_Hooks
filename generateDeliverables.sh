#!/usr/bin/env bash
source "D:\Users\Ryzen\Projects\Kicad_Export_Hooks\createSchematicArrays.sh"

#TODO longterm
# - Figure out how adding date works
# - Only generate if there is a Change
#	- Easy for parent schematic, need to figure out how changes in sub-pages can be linked back to parent

output="release" # Directory to put exports

exportSchBom(){
	local schemPath=$1
	local outputDirectory=$2
	IFS='/' read -a directories <<< $1
	IFS='.' read -a file <<< "${directories[-1]}"
	local fileName="./$outputDirectory/${file[-2]}_bom.csv"
	local fileNameOrder="./$outputDirectory/${file[-2]}_bomOrder.csv"
	
	if test -f "$fileName"; then  # Change to check if the file exists
		echo "Deleting File: "$fileName
		rm $fileName
	fi
	
	if test -f "$fileNameOrder"; then  # Change to check if the file exists
		echo "Deleting File: "$fileNameOrder
		rm $fileNameOrder
	fi
		
	#kicad-cli sch export bom circuitSchematic/circuitSchematic.kicad_sch --fields 'Reference,Value,Footprint,${QUANTITY},${DNP},MFG,MPN' --labels 'Refs,Value,Footprint,Qty,DNP,Manufacturer,Manufacturer Part Number'
	#kicad-cli sch export bom circuitSchematic/circuitSchematic.kicad_sch --fields 'Reference,Value,${QUANTITY},${DNP},MFG,MPN' --labels 'Refs,Value,Qty,DNP,Manufacturer,Manufacturer Part Number' --group-by "MPN"
	kicad-cli sch export bom $schemPath -o $fileName --fields '*'
	kicad-cli sch export bom $schemPath -o $fileNameOrder --fields '${QUANTITY},MPN,MFG,Reference' --group-by "MPN"

	git add $fileName
	git add $fileNameOrder
	echo
}

exportSchSvg(){
	local schemPath=$1
	local outputDirectory=$2
	IFS='/' read -a directories <<< $1
	IFS='.' read -a file <<< "${directories[-1]}"
	local outDir="./$outputDirectory/${file[-2]}_svgSch"
	
	if [ -d "$outDir" ]; then
		echo "Deleting Folder: "$outDir
		rm -rf $outDir
	fi
	
	kicad-cli sch export svg $schemPath -o $outDir
	
	git add $outDir
	echo
}

exportSchPdf(){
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
	
	git add $fileName
	echo
}

exportBrdSvg(){
	local schemPath=$1
	local outputDirectory=$2
	IFS='/' read -a directories <<< $1
	IFS='.' read -a file <<< "${directories[-1]}"
	local outDir="./$outputDirectory/${file[-2]}_svgBrd"
	
	if [ -d "$outDir" ]; then
		echo "Deleting Folder: "$outDir
		rm -rf $outDir
	fi
	
	kicad-cli pcb export svg $schemPath -o $outDir -l "B.Cu,F.Cu,B.Silkscreen,F.Silkscreen,Edge.Cuts" --mode-multi --exclude-drawing-sheet --fit-page-to-board --black-and-white
	
	git add $outDir
	echo
}

exportBrdPdf(){
	local schemPath=$1
	local outputDirectory=$2
	IFS='/' read -a directories <<< $1
	IFS='.' read -a file <<< "${directories[-1]}"
	local fileName="./$outputDirectory/${file[-2]}_brd.pdf"
	
	if test -f "$fileName"; then  # Change to check if the file exists
		echo "Deleting File: "$fileName
		rm $fileName
	fi
	
	kicad-cli pcb export pdf $schemPath -o $outputDirectory -l "F.Cu,B.Cu,F.Silkscreen,B.Silkscreen,Edge.Cuts" --mode-single --ibt --mode-multipage
	mv "./$outputDirectory/${file[-2]}.pdf" "./$outputDirectory/${file[-2]}_brd.pdf"  # --mode-multipage saves to directory instead of direct file path, need to rename after export
	
	git add "./$outputDirectory/${file[-2]}_brd.pdf"
	echo
}

exportBrdGbs(){
	local schemPath=$1
	local outputDirectory=$2
	IFS='/' read -a directories <<< $1
	IFS='.' read -a file <<< "${directories[-1]}"
	local outDir="./$outputDirectory/${file[-2]}_gbs"
	
	if [ -d "$outDir" ]; then
		echo "Deleting Folder: "$outDir
		rm -rf $outDir
	fi
	
	kicad-cli pcb export gerbers $schemPath -o $outDir --board-plot-params
	echo
	kicad-cli pcb export drill $schemPath -o $outDir
	echo
	kicad-cli pcb export pos $schemPath -o $outDir"/${file[-2]}.pos"
	
	git add $outDir
	echo
}

findExtension(){
	local extension=$1
	
	for key in "${!diffedFiles[@]}"
	do 
		IFS='.' read -a ext <<< "${diffedFiles[$key]}"
		IFS='/' read -a directories <<< "${diffedFiles[$key]}"
		IFS='.' read -a file <<< "${directories[-1]}"
		
		if [ "${ext[-1]}" = $extension ]; then  # Check if the file name has the "kicad_sch" extension
			if [ "${#directories[@]}" -gt 1 ]; then  # Check if file is in a sub-directory
				if [ "${directories[-2]}" = "${file[-2]}" ]; then  # Check if sub-directory name matches file name
					echo "${diffedFiles[$key]}"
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
			echo "################ ERC has errors. Please correct: "$filePath
			echo
			return 1
		fi
		return 0
	fi
	
	if [ "${ext[-1]}" = "kicad_pcb" ]; then
		kicad-cli pcb drc $filePath --exit-code-violations --severity-error --schematic-parity
		status=$?
		echo
		if [ $status -eq 5 ]; then
			echo "################ DRC has errors. Please correct: "$filePath
			echo
			return 1
		fi
		return 0
	fi
}

#Find source files, it must match its parent folder's name
#pairPathToId  # Generate paths and UUID pairing
#findParentsAndPairPath  # Identify parents UUID, pair UUID to path
#pairSheetToParentPath  # Pair diff sheet to parent path
#declare -p globUpdatePath

#schemFilePaths=$(findExtension "kicad_sch")
#IFS=$'\n' schemFilePaths=($schemFilePaths)

boardFilePaths=$(findExtension "kicad_pcb")
IFS=$'\n' boardFilePaths=($boardFilePaths)

#declare -p schemFilePaths
#declare -p boardFilePaths

if [ "${#globUpdatePath[@]}" = 0 ]; then
	if [ "${#boardFilePaths[@]}" = 0 ]; then
		echo "################Could not find source files. Please correct"
		echo
		exit 0
	fi
fi

branch="$(git rev-parse --abbrev-ref HEAD)" # Get the Git branch
outDir="${output}_${branch}" # Combine argument folder and git branch

for idx in "${!globUpdatePath[@]}"
do
	# Check if schematic passes Rule Check
	ruleCheck ${globUpdatePath[$idx]}
	if [ $? -eq 0 ]; then
		# Generate Deliverables
		exportSchPdf ${globUpdatePath[$idx]} $outDir
		exportSchBom ${globUpdatePath[$idx]} $outDir
		exportSchSvg ${globUpdatePath[$idx]} $outDir
		#git add ./$outDir
	fi	
done

for idx in "${!boardFilePaths[@]}"
do
	# Check if the board passes Rule Check
	ruleCheck ${boardFilePaths[$idx]}
	if [ $? -eq 0 ]; then
		#Generate Deliverables
		exportBrdPdf ${boardFilePaths[$idx]} $outDir
		exportBrdSvg ${boardFilePaths[$idx]} $outDir
		exportBrdGbs ${boardFilePaths[$idx]} $outDir
		#git add ./$outDir
	fi
done


