#William Zhang
#wxz1067
#November 12, 2007
#CMPS 499 001
#Fall 2007
#ass6.py

#Developed on Ubuntu Linux 7.10 Gutsy Gibbon with
#python 2.5.1 using the vim-gnome editor

#Users Manual:
#To show a list of classes, simply double click a teacher, 
#or alternatively, select a teacher and press the "Show Classes" button
#To Delete a Teacher, select the teacher and press the "Delete Teacher" button
#To Add a Teacher, enter the teacher's name in the text box labeled
#"Teacher Name" and click Add Teacher
#To Delete a Class, select the class and press the "Delete Class" button
#To Add a Class, first select the teacher for whom you wish to add the class
#and enter a class name in the texbox labeled "Class Name" then click the
#"Add Class" button

from Tkinter import *

###### Functions to make this program a little more like SQL ######
def select(key, myDict):
	if myDict.has_key(key):
		result = myDict[key]
	else:
		result = False 
	return result

def invselect(value, myDict):
	result = []
	for DictValue in myDict.keys():
		if myDict[DictValue] == value:
			result.append(DictValue)
	if len(result) == 0:
		result = False
	return result

def update(key, value, myDict):
	myDict[key] = value

def delete(key, myDict):
	del myDict[key]
######################## End SQL Functions ########################

###########  Begin Classes Class to Manipulate Classes ############
class Classes:
	def __init__(self):
		self.classindex = 0
		self.numClasses = 0
		self.classesTaughtBy = {}
		self.classNames = {}
	def addClass(self, className, teacherId):
		self.classindex = self.classindex + 1
		self.numClasses = self.numClasses + 1
		update(self.classindex, teacherId, self.classesTaughtBy)
		update(self.classindex, className, self.classNames)
		return self.classindex
	def getClassName(self, classid):
		return select(classid, self.classNames)
	def getTeacherId(self, classid):
		return select(classid, self.classesTaughtBy)
	def getClassIdsByTeacher(self, teacherid):
		return invselect(teacherid, self.classesTaughtBy)
	def delClass(self, classId):
		delete(classId, self.classesTaughtBy)
		delete(classId, self.classNames)
		self.numClasses = self.numClasses - 1
####################### End Class Class ###########################

###########  Begin Teacher Class to Manipulate Teachers ###########
class Teachers:
	def __init__(self):
		self.teacherindex = 0
		self.numTeachers = 0
		self.TeacherNames = {}
	def addTeacher(self, TeacherName):
		self.teacherindex = self.teacherindex + 1
		update(self.teacherindex, TeacherName, self.TeacherNames)
		return self.teacherindex
	def getTeacherName(self, TeacherId):
		return select(TeacherId, self.TeacherNames)
	def getTeacherIdByName(self, TeacherName):
		return invselect(TeacherName, self.TeacherNames)
	def delTeacher(self, TeacherId):
		delete(TeacherId, self.TeacherNames)
		self.numTeachers = self.numTeachers - 1
	def getAllTeacherIds(self):
		return self.TeacherNames.keys()
###################### End Teacher Class ##########################

###################### Begin Data Importing #######################

teachers = Teachers()
classes = Classes()


myid = teachers.addTeacher('Mark Radle')
classes.addClass('CMPS 499', myid)
classes.addClass('CMPS 450', myid)
classes.addClass('CMPS 261', myid)

myid = teachers.addTeacher('Nona Etheredge')
classes.addClass('CMPS 150', myid)

myid = teachers.addTeacher('Jim Etheredge')
classes.addClass('CMPS 427', myid)
classes.addClass('CMPS 327', myid)
classes.addClass('CMPS 260', myid)

myid = teachers.addTeacher('Ashok Kumar')
classes.addClass('CMPS 499', myid)
classes.addClass('CMPS 430', myid)

myid = teachers.addTeacher('Andrew Lee')
classes.addClass('CMPS 499', myid)
classes.addClass('CMPS 455', myid)
classes.addClass('CMPS 352', myid)
classes.addClass('CMPS 260', myid)


myid = teachers.addTeacher('Frank Ducrest')
classes.addClass('CMPS 260', myid)
classes.addClass('CMPS 250', myid)
classes.addClass('CMPS 360', myid)
classes.addClass('CMPS 499', myid)


myid = teachers.addTeacher('Parvin Hashemian')
classes.addClass('CMPS 351', myid)
classes.addClass('CMPS 341', myid)


myid = teachers.addTeacher('Magdy Bayoumi')
classes.addClass('CMPS 310', myid)
classes.addClass('CMPS 499', myid)

teacherclasses = []
for aclass in classes.getClassIdsByTeacher(1):
	teacherclasses.append(classes.getClassName(aclass))
####################### End Data Importing ########################

###########################Begin Tk Windowing######################

#These are the declarations of the widgets and global variables
currClassDict = {}
lastselection = 1

root = Tk()
scrollbar1 = Scrollbar(root, orient=VERTICAL)
scrollbar2 = Scrollbar(root, orient=VERTICAL)
teacherlistbox = Listbox(root,yscrollcommand=scrollbar1.set)
classeslistbox = Listbox(root,yscrollcommand=scrollbar2.set)
txtTeacher = Entry(root)
txtClass = Entry(root)

teacherlistbox.insert(0, 'ALL')
#Function to refresh the class list based on teacher selection
def refreshClassList():
	global lastselection
	allclasses = []
	classeslistbox.delete(0,END)
	myIndex = 0
	currentselection = teachers.getTeacherIdByName(teacherlistbox.get(teacherlistbox.curselection()[0]))
	if currentselection == False:
		for item in teachers.getAllTeacherIds():
			for myclass in classes.getClassIdsByTeacher(item):
				classeslistbox.insert(myclass, teachers.getTeacherName(item) + " - " + classes.getClassName(item))
				update(myIndex, myclass, currClassDict)
				myIndex = myIndex+1
	else:
		currentselection = currentselection[0]
		for item in classes.getClassIdsByTeacher(currentselection):
			classeslistbox.insert(item, classes.getClassName(item))
			update(myIndex, item, currClassDict)
			myIndex = myIndex+1
	lastselection = currentselection

#Function to add a teacher 
def addTeacher():
	newTeacher = txtTeacher.get()
	teachers.addTeacher(newTeacher)
	teacherlistbox.delete(0,END)
	teacherlistbox.insert(0, 'ALL')
	for item in teachers.getAllTeacherIds():
		teacherlistbox.insert(item, teachers.getTeacherName(item))

#Function to delete a teacher
def delTeacher():
	currentselection = teachers.getTeacherIdByName(teacherlistbox.get(teacherlistbox.curselection()[0]))[0]
	teachers.delTeacher(currentselection)
	teacherlistbox.delete(0,END)
	teacherlistbox.insert(0, 'ALL')
	for item in teachers.getAllTeacherIds():
		teacherlistbox.insert(item, teachers.getTeacherName(item))

#Function to add a class
def addClass():
	newClass = txtClass.get()
	currentselection = teachers.getTeacherIdByName(teacherlistbox.get(teacherlistbox.curselection()[0]))[0]
	classes.addClass(newClass, currentselection)
	refreshClassList()

#Function to delete a class
def delClass():
	classes.delClass(select(int(classeslistbox.curselection()[0]), currClassDict))
	currentselection = lastselection
	classeslistbox.delete(0,END)
	myIndex = 0
	for item in classes.getClassIdsByTeacher(currentselection):
		classeslistbox.insert(item, classes.getClassName(item))
		update(myIndex, item, currClassDict)
		myIndex = myIndex+1

#Allows for Double Click, accepts the event argument and ignores it and refreshes the class list
def doRefresh(somearg): 
	refreshClassList()

#Declaration of Buttons, need to be after the callback functions
b = Button(root, text="Show Classes", command=refreshClassList)
btnAddTeacher = Button(root, text="Add Teacher", command=addTeacher)
btnAddClass = Button(root, text="Add Class", command=addClass)
btnDelTeacher = Button(root, text="Delete Teacher", command=delTeacher)
btnDelClass = Button(root, text="Delete Class", command=delClass)

#Display teacher list
for item in teachers.getAllTeacherIds():
	teacherlistbox.insert(item, teachers.getTeacherName(item))

#Display initial Classes by first teacher
myIndex = 0
for item in classes.getClassIdsByTeacher(1):
	classeslistbox.insert(item, classes.getClassName(item))
	update(myIndex, item, currClassDict)
	myIndex = myIndex+1

teacherlistbox.bind("<Double-Button-1>", doRefresh) #Allow for doubleclicks



####################### Begin Displaying Elements #####################
#Using a grid instead of pack
scrollbar1.grid(row=0, column=0)
teacherlistbox.grid(row=0, column=0)
scrollbar2.grid(row=0, column=2)
classeslistbox.grid(row=0, column=2, columnspan=3)
b.grid(row=1,column=1)
btnDelTeacher.grid(row=1, column=0, pady=5)
btnDelClass.grid(row=1, column=2)
label = Label(root, text=" ", justify=CENTER)
label.grid(row=2, column=1, columnspan=3, pady=6)

label = Label(root, text="Teacher Name:")
label.grid(row=3,column=0)
txtTeacher.grid(row=3,column=1)
btnAddTeacher.grid(row=3,column=2)

label = Label(root, text="Class Name:")
label.grid(row=4,column=0)
txtClass.grid(row=4,column=1)
btnAddClass.grid(row=4,column=2)
######################## End Displaying Elements ######################

root.mainloop()
