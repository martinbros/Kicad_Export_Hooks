#!/usr/bin/env bash

#Goal: add date and time to file name, rename it git for continued tracking

vars=("$@")
inputDirect="${vars[0]}"
output="${vars[1]}"

schemPath="${inputDirect}/${inputDirect}.kicad_sch"
branch="$(git rev-parse --abbrev-ref HEAD)"
outDir="${output}_${branch}"
addFiles=true

deleteExt=("*sch.pdf" "*.csv" "*.svg")
#cmdList=("kicad-cli sch export pdf $schemPath -o ./$outDir/${inputDirect}_sch.pdf" "kicad-cli sch export bom $schemPath -o ./$outDir/${inputDirect}_bom.csv" "kicad-cli sch export svg $schemPath -o ./$outDir")
cmdList=("kicad-cli sch export pdf $schemPath -o " "kicad-cli sch export bom $schemPath -o " "kicad-cli sch export svg $schemPath -o ")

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
		
		#IF file is svg, need to change "file" string so that it is just the output directory
		if [[${deleteExt[$key]} == "*.svg"]]; then
			echo "THIS IS SVG"
		fi
		
		${cmdList[$key]} ${file}
		echo
		
		#Create new file name using current date
		#Do a git mv for old file and then new file
	done
else
	echo "Making Directory: $outDir"
	mkdir "$outDir"
fi

echo "Cleaning up files"
echo
