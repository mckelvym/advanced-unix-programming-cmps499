#!/bin/sh

#William Zhang
#CMPS 499 001
#Fall 2007
#Assignment 4

#********************Prompt the User to Enter Information**************************
echo "Please Enter a File Name"
read filename
echo "Please Enter the Class Whis Is For"
read class
echo "What Section of" $class "is this for?"
read section 
#**********************************************************************************

#filename="fa07roster.txt"
#class="CMPS499"
#section="001"

trap 'echo "Signal Trapped"' 1 2 9 15 #Trap signals

#*******************Check To See That The File is Valid****************************
if test -f $filename
then
	echo "file ok"
else
	echo "file not ok"
fi
#**********************************************************************************


#***************************Create Class Directory*********************************
dir=`echo $class\`printf "%u" $section\` | tr [:upper:] [:lower:]` #make lowercase
mkdir $dir
cd $dir
#**********************************************************************************



#**************************Ensure Valid Roster Entries*****************************
grep "[a-z]\{3\}[0-9]\{4\} [A-Z][A-Z a-z]* [A-Z][A-Z a-z]*" ../$filename > validroster 
#**********************************************************************************



#**********************************Make Profile************************************
echo "if [ \"$TERM\" = \"\" ]
then
        if /bin/i386
        then
                TERM=sun-color
        else
                TERM=sun
        fi
        export TERM
fi
EDITOR=vi
EXPORT EDITOR" > .profile
#**********************************************************************************

wd=`pwd` #get current working directory

#********************Make User Directories and Password File***********************
 awk "BEGIN{ userid=1000;}  
{system(\"mkdir \"\$1);
 system(\"cp .profile \"\$1);	
 print \$1 \"::\" userid \":1000:\" \$3 \" \" \$2 \":\" \"$wd\" \"/\" \$1 \":/bin/bash\"; 
 userid = userid+1}" validroster > .passwd
#**********************************************************************************
 rm validroster #remove temporary roster
