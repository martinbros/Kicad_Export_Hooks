import pcbnew

sch_numHeaderLines = 7
sch_string = "Failed ERC"
sch_coord = "20.00 20.00"
sch_size = "10.0"
sch_string = "\t(text \"%s\"\n\t\t(exclude_from_sim no)\n\t\t(at %s 0)\n\t\t(effects\n\t\t\t(font\n\t\t\t\t(size %s %s)\n\t\t\t\t(color 255 0 0 1)\n\t\t\t)\n\t\t\t(justify left top)\n\t\t)\n\t)\n" % (sch_string, sch_coord, sch_size, sch_size)
sch_stringList = sch_string.splitlines(True)
sch_numLines = len(sch_string.splitlines())

################################
#
# Resources for expansion
#
# https://github.com/psychogenic/kicad-skip/tree/main
# https://github.com/jd-boyd/sexpdata/tree/main
#
################################


def loadBoard(boardPath):
	brd = pcbnew.LoadBoard(boardPath)
	numlayers = pcbnew.PCB_LAYER_ID_COUNT
	layertable = {}

	for i in range(numlayers):
		layertable[brd.GetLayerName(i)] = i

	print(brd)
	print(layertable)


def schAdd(schPath, schLines):

	for idx, line in enumerate(schLines[sch_numHeaderLines:]):  # Skip the header of the schematic file (no tab or just 1 tab)
		if line.startswith("\t\t"):
			continue
		else:
			break  # Find the line with the last parenthesis closing out "lib_symbols"

	insertAfter = idx + sch_numHeaderLines + 1

	newLines = schLines[0:insertAfter] + [sch_string] + schLines[insertAfter:]  # Insert the string into the list

	with open(schPath, 'w') as f:
		for line in newLines:
			f.write(f"{line}")

	print("Schematic: Added Error Text")


def schRemove(schPath, schLines):

	scanLastLine = 5

	for idx, line in enumerate(schLines):
		if line == sch_stringList[0]:  # Find the line where the error string object starts
			break

	for scan in range(scanLastLine):  # Kicad adds UUID, need to scan a little bit forward to find the closing parenthesis of object
		if schLines[idx + sch_numLines - 1 + scan] == sch_stringList[-1]:
			break

	if scan == (scanLastLine - 1):  # A catch if something breaks
		print("Unable to find the last line of the error text, something broke")
		return

	for x in range(sch_numLines + scan):  # Remove lines related to the text object
		schLines.pop(idx + sch_numLines - 1 + scan - x)

	with open(schPath, 'w') as f:
		for line in schLines:
			f.write(f"{line}")

	print("Schematic: Removed Error Text")


def schematicAddRemoveText(schPath, error):

	foundErrorText = False

	with open(schPath) as file:
		lines = [line for line in file]

		for idx, line in enumerate(lines):
			if line == sch_stringList[0]:
				foundErrorText = True
				break

		if error == 1 and foundErrorText:
			return

		elif error == 1 and not foundErrorText:
			schAdd(schPath, lines)
			return

		elif error == 0 and foundErrorText:
			schRemove(schPath, lines)
			return

		elif error == 0 and not foundErrorText:
			return
		else:
			print("=====================================Something really weird is afoot")
			return

#print(schematicString)

brdPath = "D:\\Users\\Ryzen\\Projects\\Kicad_Export_Hooks\\testCircuit\\testCircuit.kicad_pcb"
schPath = "D:\\Users\\Ryzen\\Projects\\Kicad_Export_Hooks\\testCircuit\\testCircuit.kicad_sch"
#loadBoard(brdPath)
schematicAddRemoveText(schPath, 1)
