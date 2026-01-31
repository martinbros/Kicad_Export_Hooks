import os
import sys

gitCheck = True

def findBrdCenter(brdList, brd_text):

	xCords = []
	yCords = []

	for idx, section in enumerate(brdList[1]):
		if isinstance(section, str) and section.startswith("(footprint"):

			for entry in brdList[1][idx + 1]:
				if isinstance(entry, str) and entry.startswith("(at "):

					entry = entry.replace("(", "").replace(")", "")
					xCords.append(float(entry.split()[1]))
					yCords.append(float(entry.split()[2]))

	centerX = (max(xCords) - min(xCords)) / 2.0 + min(xCords)
	centerY = (max(yCords) - min(yCords)) / 2.0 + min(yCords)
	length = min([(max(xCords) - min(xCords)), (max(yCords) - min(yCords))])

	coordinate = "%s %s" % (round(centerX, 2), round(centerY, 2))

	return coordinate, str(round(length / len(brd_text), 2))


def createTextString(objList):

	if objList[0] == "(kicad_sch":
		sch_text = "Failed ERC"
		sch_coord = "20.00 20.00"
		sch_size = "10.0"
		text_string = "(text \"%s\"\n\t(exclude_from_sim no)\n\t(at %s 0)\n\t(effects\n\t\t(font\n\t\t\t(size %s %s)\n\t\t\t(color 255 0 0 1)\n\t\t)\n\t\t(justify left top)\n\t)\n)\n" % (sch_text, sch_coord, sch_size, sch_size)

	if objList[0] == "(kicad_pcb":
		brd_text = "Failed DRC"
		brd_coord, brd_size = findBrdCenter(objList, brd_text)
		text_string = "(gr_text \"%s\"\n\t(at %s 45)\n\t(layer \"F.SilkS\")\n\t(effects\n\t\t(font\n\t\t\t(size %s %s)\n\t\t\t(thickness 0.5)\n\t\t\t(bold yes)\n\t\t)\n\t)\n)\n" % (brd_text, brd_coord, brd_size, brd_size)

	return text_string


# https://www.geeksforgeeks.org/python/how-to-iterate-through-a-nested-list-in-python/
# Look at recursion example
def write_nested_list(nestedList, tabCount=0):

	sExpressionString = ""

	for e in nestedList:
		# Check if the element is a list
		if isinstance(e, list):
			# Recur for inner list
			sExpressionString += write_nested_list(e, tabCount + 1)
		else:
			line = ("\t" * tabCount) + e + "\n"
			sExpressionString += line

	return sExpressionString


def read_tabbed_string(data, currentTab=0, index=0):

	currentList = []
	dataList = data.splitlines()

	while index < len(dataList):

		tabCount = len(dataList[index]) - len(dataList[index].lstrip())
		line = dataList[index].strip()

		if tabCount == currentTab:
			currentList.append(line)
			index += 1
			currentTab = tabCount

		if tabCount > currentTab:
			index, subList = read_tabbed_string(data, tabCount, index)
			currentList.append(subList)

		if tabCount < currentTab:
			return (index, currentList)

	return index, currentList


def schRemove(schList, searchString):

	index, errorList = read_tabbed_string(searchString)
	errorLength = len(errorList) - 1

	for idx, section in enumerate(schList[1]):
		if section == errorList[0]:

			for errIdx, line in enumerate(errorList):
				schList[1].pop(idx + errorLength - errIdx)

			print("Remove Error Text")
			return schList

	print("Unable to find text to remove")
	return


def schAdd(schList, searchString):

	index, errorList = read_tabbed_string(searchString)

	for line in errorList:
		schList[1].append(line)

	print("Added Error Text")
	return schList


def addRemoveText(objPath, error):

	foundErrorText = False
	global gitCheck
	#index, errorList = read_tabbed_string(searchString)

	with open(objPath, 'r') as file:
		index, objList = read_tabbed_string(file.read())
		searchString = createTextString(objList)
		index, errorList = read_tabbed_string(searchString)

		for section in objList[1]:
			if section == errorList[0]:
				foundErrorText = True
				break

		if error == 1 and foundErrorText:
			return

		elif error == 1 and not foundErrorText:

			if gitCheck:
				print("Commiting before editing file")
				os.system("git commit -a -m 'Automated'")
				gitCheck = False

			objList = schAdd(objList, searchString)
			schString = write_nested_list(objList)

			with open(objPath, 'w') as f:
				f.write(f"{schString}")

			return

		elif error == 0 and foundErrorText:

			if gitCheck:
				print("Commiting before editing file")
				os.system("git commit -a -m 'Automated'")
				gitCheck = False

			objList = schRemove(objList, searchString)
			schString = write_nested_list(objList)

			with open(objPath, 'w') as f:
				f.write(f"{schString}")

			return

		elif error == 0 and not foundErrorText:
			return

		else:
			print("=====================================Something really weird is afoot")
			return


def checkImportExportFunctions(filePath):

	fileObj = open(filePath, "r")
	fileString = fileObj.read()

	index, fileList = read_tabbed_string(fileString)
	fileStringNew = write_nested_list(fileList)

	if fileString == fileStringNew:
		print("String match")
	else:
		print("no match")

	fileObj.close()


def verifyChange(oldString, newString):

	oldList = oldString.splitline()
	newList = newString.splitlines()


def ruleCheck(filePath):
	
	if filePath.split(".")[-1] == "kicad_sch":
		status = os.system("kicad-cli sch erc %s --exit-code-violations --severity-error" % filePath)
		print("Status is this: %s" % status)
		if status == 5:
			print("################ ERC has errors. Please correct: %s" % filePath)
			print("\n")
			return 1
		return 0
	
	if filePath.split(".")[-1] == "kicad_pcb":
		status = os.system("kicad-cli pcb drc %s --exit-code-violations --severity-error --schematic-parity" % filePath)
		print("Status is this: %s" % status)
		if status == 5:
			print("################ DRC has errors. Please correct: %s" % filePath)
			print("\n")
			return 1
		return 0


for path in sys.argv[1:]:
	print(path)
	
	addRemoveText(path, ruleCheck(path))
