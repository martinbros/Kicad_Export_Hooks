#!/usr/bin/env bash

#TODO longterm
# - if multiple PCBs in repo, save different deliveries

# Input Arguments
#vars=("$@")
#inputDirect="${vars[0]}" # Where the kicad files can be found
#output="${vars[1]}" # Directory to put exports

output="delivery" # Directory to put exports
#Find schematic file, it must match its parent folder's name
notFound=true
readarray -d '' array < <(find -type f -name "*.kicad_sch" -print0)
for key in "${!array[@]}"
do 
	IFS='/' read -a directories <<< "${array[$key]}"
	IFS='.' read -a file <<< "${directories[-1]}"
	
	if [ "${directories[-2]}" = "${file[-2]}" ]; then
		if [ "${file[-1]}" = "kicad_sch" ]; then
			inputDirect="${file[-2]}"
			schemPath="${array[$key]}"
			notFound=false
		fi
	fi
done

if [ $notFound = true ]; then
	echo "Could not find schematic folder pair. Please correct"
	exit 1
fi

#schemPath="${inputDirect}/${inputDirect}.kicad_sch" # From arguments, get sch file name
branch="$(git rev-parse --abbrev-ref HEAD)" # Get the git branch 
outDir="${output}_${branch}" # Combine argument folder and git branch
date=$(date '+%Y%m%d-%H%M%S')
echo ${date}

#fileNames=("./$outDir/${date}${inputDirect}_sch.pdf" "./$outDir/${date}${inputDirect}_bom.csv" "./$outDir")
fileNames=("./$outDir/${inputDirect}_sch.pdf" "./$outDir/${inputDirect}_bom.csv" "./$outDir")
cmdList=("kicad-cli sch export pdf $schemPath -o " "kicad-cli sch export bom $schemPath -o " "kicad-cli sch export svg $schemPath -o ")
deleteExt=("*sch.pdf" "*bom.csv" "*.svg")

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
		
		${cmdList[$key]}${fileNames[$key]}
		$(git add "./$outDir")
		#$(git mv ${file} ${fileNames[$key]})
		echo
	done
else
	echo "Making Directory: $outDir"
	mkdir "$outDir"
	
	for key in "${!fileNames[@]}"
	do
		${cmdList[$key]}${fileNames[$key]} # This works
		$(git add "./$outDir")
		echo
	done
fi