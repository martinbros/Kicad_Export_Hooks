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

# Take 4
## Get all sheets UUIDs, save to array
## Get all sheets paths, save to array
## Create array of same length as sheets array, this is where parent indexes will be saved
## Iterate through kicad_pro files
	- Determine parent UUID
	- Find parent UUID index in UUID array
	- Find sheet UUID index in UUID array
	- in the parent array, save the parent UUID index in the same location as the sheet

UUID=(ad831-cdk-1	a1e93-di1-4		be5ke-3fi-1		adu22-d12-d)<- UUIDs
path=(sheet/.sch 	sheet1.sch 		fold/.sch 		fold2/.sch)	<- paths of schematics
prnt=(0 			1 				1  				0) 			<-Number stored here points to the index of the parent

# Take 5
it looks like the UUID found in the pro file only matches the root sheet identifier at the top of the schematic file. the UUID found in the pro file for all sub sheets _does not_ match the UUID at the top of the schematic file. 
## Identify the parent sheets from .pro files
	- Save IDs and paths to a list
## Get sheets which changes from GIT
## Iterate through sheets
	- Iterate through parents, find a match in UUID
	- Add Parent path to things to be updated