#!/usr/bin/env bash

#Goal: add date and time to file name, rename it git for continued tracking

# Input Arguments
#vars=("$@")
#inputDirect="${vars[0]}" # Where the kicad files can be found
#output="${vars[1]}" # Directory to put exports

inputDirect="circuitSchematic" # Where the kicad files can be found
output="delivery" # Directory to put exports

schemPath="${inputDirect}/${inputDirect}.kicad_sch" # From arguments, get sch file name
branch="$(git rev-parse --abbrev-ref HEAD)" # Get the git branch 
outDir="${output}_${branch}" # Combine argument folder and git branch
date=$(date '+%Y%m%d-%H%M%S')
echo ${date}

fileNames=("./$outDir/${date}${inputDirect}_sch.pdf" "./$outDir/${date}${inputDirect}_bom.csv")
cmdList=("kicad-cli sch export pdf $schemPath -o " "kicad-cli sch export bom $schemPath -o ")
deleteExt=("*sch.pdf" "*bom.csv")

#Run ERC
kicad-cli sch erc $schemPath --exit-code-violations
status=$?
if [ $status -eq 5 ]; then
	echo "ERC has errors. Please correct"
	exit 1
fi

echo "output folder: $outDir"
echo

if [ -d "$outDir" ]; then
	echo "$outDir exists"
	echo
	
	for key in "${!deleteExt[@]}"
	do
		echo "Delete array val: ${deleteExt[$key]}"
		file=$(find . -path "*/${outDir}/${deleteExt[$key]}")
		echo "$file"
		rm $file
		
		${cmdList[$key]}${file}
		$(git mv ${file} ${fileNames[$key]})
		echo
		
		#Create new file name using current date
		#Do a git mv for old file and then new file
	done
else
	echo "Making Directory: $outDir"
	mkdir "$outDir"
	
	for key in "${!fileNames[@]}"
	do
		${cmdList[$key]}${fileNames[$key]} # This works
		$(git add ${fileNames[$key]})
		echo
	done
fi