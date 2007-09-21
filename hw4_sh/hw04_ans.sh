#!/bin/sh

#file to create passwd entries in, current directory
passwd_file="passwd"
#list of users that can run this script
valid_users="mgr5211 jmm0468 mark"

################################################################################
#check if current user may run this script, exit if not
me=`whoami`
ok=0
for user in $valid_users ; do
	if [ "$me" = "$user" ] ; then
		ok=1
		break
	fi
done

if [ $ok -ne 1 ] ; then
	echo "Your username is incorrect, you are not allowed to run this script."
	exit 1
fi

################################################################################

#message to print when signal is trapped
trapper(){
	echo "Sorry, you can't turn back now!"
}

#creates a .profile file in $home/$uname/
create_profile(){
	local home=$1
	local uname=$2
	echo "if [ \"\$TERM\" = \"\" ] ; then
\tif /bin/i386
\tthen
\t\tTERM=sun-color
\telse
\t\tTERM=sun
\tfi
\texport TERM
fi" > ${home}/${uname}/.profile
}

#prompts user for roster file, class, section
prompt(){
	roster_file=""
	course_id=""
	section=""
	clear
	while [ ! -f "$roster_file" ] ; do
		echo -n "Roster file: "
		read roster_file
		#if roster file is not a regular file then ask the
		#user again after giving a warning
		if [ ! -f "$roster_file" ] ; then
			echo "Error, roster file $roster_file does not exist."
		fi
	done

	while [ ! -n "$course_id" ] ; do
		echo -n "Course: "
		read course_id
		#rather not have a blank course_id
		if [ ! -n "$course_id" ] ; then
			echo "Error, you must specify a course."
		fi
	done

	while [ ! -n "$section" ] ; do
		echo -n "Section: "
		read section
		#rather not have a blank section
		if [ ! -n "$section" ] ; then
			echo "Error, you must specify a section."
		fi
	done
}

#reads from the roster file and creates a passwd file as well as
#class directory and user directories within, each with a .profile
#checks that a uname is not repeated
process_file(){
	local roster_file=$1
	local passwd_file=$2
	local passwd="" #default passwd
	local uid=1000  #starting uid
	local gid=1000  #common gid
	local home=$3   #parent dirname to create
	local shell=/bin/sh #shell location
	local uname_list="" #list of unames already used

	#open roster file for reading, passwd file for writing
	exec 3<"$roster_file"
	exec 4>"$passwd_file"

	#make class directory
	mkdir -p $home

	#begin reading roster file
	while read uname rname 0<&3 ; do
		ok=1
		for thisuname in $uname_list ; do
			if [ "$thisuname" = "$uname" ] ; then
				ok=0
				break
			fi
		done
		if [ $ok -eq 1 ] ; then
			#add this uname to uname_list
			uname_list="$uname_list $uname"
     		#create passwd entry
			echo "${uname}:${passwd}:${uid}:${gid}:${rname}:`pwd`/${home}/${uname}:${shell}" 1>&4
			#create user home directory
			mkdir -p ${home}/${uname}
			#create default .profile for user
			create_profile ${home} ${uname}
			#increment uid value
			uid=`echo "$uid + 1" | bc`
		else
			echo "$uname already exists, skipping."
		fi
	done

	#close files
	exec 3<&-
	exec 4>&-
}

#prompt user for information, ask if everything is correct
#before proceeding to directory creation
choice=n
while [ "$choice" != "y" ] ; do
	prompt
	clear
	#remove leading zeroes from section
	section=`echo "$section + 0" | bc`
	echo "Roster:  $roster_file"
	echo "Course:  $course_id"
	echo "Section: $section"
	echo -n "\nIs the above information correct? (y/n) "
	read choice
done

#trap SIGHUP SIGINT SIGQUIT SIGSTOP SIGKILL SIGTERM SIGSTP
trap trapper 1 2 3 9 15 18
#begin processing of roster file and dir creation
process_file $roster_file $passwd_file ${course_id}${section}

echo "done."
exit 0
