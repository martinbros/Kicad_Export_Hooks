# Define location of Kicad CLI, or put cli in path
small edit here to generate a commit
## Gather info
- Get folder name
- Get branch name
- Get date and time
- Get existing file names

## Create or clean up export directory
- Create or delete contents of delivery folder
	- format should be "folder name"_"branch name"
	- if folder is created, set a flag for the files to be added to the index

## Export from schematic
- Run ERC
	- If high level errors, exit script
	- if warnings, continue
	- no errors, continue
- name files what was found originally in the folder
	- Export PDF to directory (schem in name)
	- Export BOM to direcory
- If folder exists, use "git mv", update the names of the files
- If folder is made, add the files

## Export from board
- Run ERC
	- If high level errors, exit script
	- if warnings, continue
	- no errors, continue
- EXPORT pdf to directory (board in name)
- EXPORT step to directory
- EXPORT gerbers to directory
- EXPORT drill files to directory
- EXPORT position file

## Add all of the files expliciately made to git index
