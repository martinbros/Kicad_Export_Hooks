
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


# https://www.geeksforgeeks.org/python/how-to-iterate-through-a-nested-list-in-python/
# Look at recursion example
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


schPath = "D:\\Users\\Ryzen\\Projects\\Kicad_Export_Hooks\\testCircuit\\testCircuit.kicad_sch"

with open(schPath, 'r') as file:
	index, listedFile = read_tabbed_string(file.read())


print("####################################")
print(listedFile)
print("####################################")

open('your_file.txt', 'w').close()
write_nested_list(listedFile, 0)
