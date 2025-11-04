import pcbnew

sch_numHeaderLines = 7
sch_string = "Failed ERC"
sch_coord = "20.00 20.00"
sch_size = "10.0"
sch_string = "\t(text \"%s\"\n\t\t(exclude_from_sim no)\n\t\t(at %s 0)\n\t\t(effects\n\t\t\t(font\n\t\t\t\t(size %s %s)\n\t\t\t\t(color 255 0 0 1)\n\t\t\t)\n\t\t\t(justify left top)\n\t\t)\n\t)" % (sch_string, sch_coord, sch_size, sch_size)
sch_firstLine = sch_string.splitlines(True)[0]
sch_numLines = len(sch_string.splitlines())


def loadBoard(boardPath):
	brd = pcbnew.LoadBoard(boardPath)
	numlayers = pcbnew.PCB_LAYER_ID_COUNT
	layertable = {}

	for i in range(numlayers):
		layertable[brd.GetLayerName(i)] = i

	print(brd)
	print(layertable)


def loadSchematicAdd(schPath):

	with open(schPath) as file:
		lines = [line for line in file]

		for idx, line in enumerate(lines[sch_numHeaderLines:]):
			if line.startswith("\t\t"):
				continue
			else:
				break

		insertAfter = idx + sch_numHeaderLines + 1

		newLines = lines[0:insertAfter] + [sch_string] + lines[insertAfter:]

	with open(schPath, 'w') as f:
		for line in newLines:
			f.write(f"{line}")

	print("Added Error Text")


def loadSchematicRemove(schPath):

	with open(schPath) as file:
		lines = [line for line in file]

		for idx, line in enumerate(lines):
			if line == sch_firstLine:
				break

		for x in range(sch_numLines):
			lines.pop(idx + sch_numLines - 1 - x)

	with open(schPath, 'w') as f:
		for line in lines:
			f.write(f"{line}")

	print("Removed Error Text")


def schematicAddRemoveText(schPath):
	continue

#print(schematicString)

brdPath = "D:\\Users\\Ryzen\\Projects\\Kicad_Export_Hooks\\testCircuit\\testCircuit.kicad_pcb"
schPath = "D:\\Users\\Ryzen\\Projects\\Kicad_Export_Hooks\\testCircuit\\testCircuit.kicad_sch"
#loadBoard(brdPath)
loadSchematicAdd(schPath)
#loadSchematicRemove(schPath)
