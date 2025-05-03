*Schematics use S-Expression file format*
https://en.wikipedia.org/wiki/S-expression
https://stackoverflow.com/questions/31232843/jq-or-xsltproc-alternative-for-s-expressions
https://github.com/mjsottile/sfsexp

# Take 1
## Get parent sheets
- Using existing function, get paths to parent sheets

## Get parent UUID
- Pair UUID of parent sheets to paths

## Get Paths of Modified Files
- Using existing function, get paths to modified Files

## Get info of parent UUID in modified Files
- Open modified files, get parent UUID paths
- Extract the first UUID
- Remove duplicates

## Pair UUID found in modified files to UUID of parent schematic
- echo the paired parent path

# Take 2
## Get parent sheets
- Using existing function, get paths to parent sheets tracked in Git

## Get schematic files which have changed in Git
- Have the command already, returns array
- Reduce array to schematics only

## Pass "changed schematic" array and "parent sheets" array to function
- Iterate though changed schematics
	- If schematic is a parent
		- output path
	- Else
		- Iterate though parent schematics
			- If changed schematic matches parent
				- output path of parent
				
## Remove duplicate paths

# Take 3
## From tracked git files, reduce to ".kicad_pro"
- Two arrays, one save .kicad_pro path, the other the parent sheet UUID found using grep -E '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}' circuitCruiseButtonAndIndicator.kicad_pro
- 