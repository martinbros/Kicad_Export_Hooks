#!/usr/bin/env bash

notFound=true
readarray -d '' array < <(find -type f -name "*.kicad_sch" -print0)
for key in "${!array[@]}"
do 
	echo "${array[$key]}"
	#echo ${array[$key]} | sed 's/[./]/~/g'
	#awk '{split($0, a, "[.//]"); print a[4]}' <<< "${array[$key]}"
	
	IFS='/' read -a directories <<< "${array[$key]}"
	IFS='.' read -a file <<< "${directories[-1]}"
	
	if [ "${directories[-2]}" = "${file[-2]}" ]; then
		inputDirect="${file[-2]}"
		notFound=false
	fi
	echo
done

if [ $notFound = true ]; then
	echo "Could not find schematic folder pair. Please correct"
	exit 1
fi