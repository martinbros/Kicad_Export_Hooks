
# https://stackoverflow.com/questions/31551395/tab-formatted-nested-string-to-nested-list-python
def parse(data):

	currentTab = 0
	currentList = []
	result = [currentList]

	i = 0
	tabCount = 0

	for line in data.splitlines()[:20]:
		print(line)

		tabCount = len(line) - len(line.lstrip())

		line = line.strip()

		if tabCount == currentTab:
			currentList.append(line)

		elif tabCount > currentTab:
			newList = [line]
			currentList.append(newList)
			currentList = newList

		elif tabCount == 0:
			currentList = [line]
			result.append(currentList)

		elif tabCount == 1:
			currentList = [line]
			result[-1].append(currentList)

		currentTab = tabCount

		tabCount = tabCount + 1
		i = i + 1

	return result


# https://www.geeksforgeeks.org/python/how-to-iterate-through-a-nested-list-in-python/
# Look at recursion example
def write_nested_list(a, tabCount):
	for e in a:
		# Check if the element is a list
		if isinstance(e, list):
			# Recur for inner list
			write_nested_list(e, tabCount + 1)
		else:
			line = ("\t" * tabCount) + e + "\n"

			with open('your_file.txt', 'a') as the_file:
				the_file.write(line)
				print(line)


def read_tabbed_string(data, currentTab=0, index=0):

	currentList = []
	dataList = data.splitlines()

	while index < len(dataList):

		tabCount = len(dataList[index]) - len(dataList[index].lstrip())
		line = dataList[index].strip()

		if tabCount == currentTab:
			print("append")
			currentList.append(line)

		if tabCount > currentTab:
			print("recursing")
			index, subList = read_tabbed_string(data, tabCount, index)
			currentList.append(subList)
			currentList.append(dataList[index].strip())  # This works but isnt quite right


		if tabCount < currentTab:
			print("----->returning")
			return (index, currentList)

		print("%s : %s : %s : %s : %s" % (index, tabCount, currentTab, line, currentList))
		index += 1

		currentTab = tabCount

	return index, currentList



schPath = "D:\\Users\\Ryzen\\Projects\\Kicad_Export_Hooks\\testCircuit\\testCircuit.kicad_sch"
"""
with open(schPath, 'r') as file:
	listedFile = parse(file.read())
	#[:20]
"""
with open(schPath, 'r') as file:
	index, listedFile = read_tabbed_string(file.read())


print("####################################")
print(listedFile)
print("####################################")

write_nested_list(listedFile, 0)
