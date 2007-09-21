#!/bin/sh

#file to create passwd entries in, current directory
passwd_file="passwd"
#list of users that can run this script
valid_users="mgr5211 jmm0468"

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

#function called when signal is trapped
trapper(){
	:
}

#creates a .profile file in $home/$uname/
create_profile(){
	echo "if [ \"\$TERM\" = \"\" ] ; then
\tif /bin/i386
\tthen
\t\tTERM=sun-color
\telse
\t\tTERM=sun
\tfi
\texport TERM
fi" > ${tmphome}/${tmpuname}/.profile
}

#prompts user for roster file, class, section
prompt(){
	roster_file=""
	course_id=""
	section=""
	clear
	while [ ! -f "$roster_file" ] ; do
		echo "Roster file: \c"
		read roster_file
		#if roster file is not a regular file then ask the
		#user again after giving a warning
		if [ ! -f "$roster_file" ] ; then
			echo "Error, roster file $roster_file does not exist."
		fi
	done

	while [ ! -n "$course_id" ] ; do
		echo "Course: \c"
		read course_id
		#rather not have a blank course_id
		if [ ! -n "$course_id" ] ; then
			echo "Error, you must specify a course."
		fi
	done

	while [ ! -n "$section" ] ; do
		echo "Section: \c"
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
	tmproster_file=$1
	tmppasswd_file=$2
	tmppasswd="" #default passwd
	tmpuid=1000  #starting uid
	tmpgid=1000  #common gid
	tmphome=$3   #parent dirname to create
	tmpshell=/bin/sh #shell location
	tmpuname_list="" #list of unames already used

	#open roster file for reading, passwd file for writing
	exec 3<"$tmproster_file"
	exec 4>"$tmppasswd_file"

	#make class directory
	mkdir -p $tmphome

	#begin reading roster file
	while read tmpuname tmprname 0<&3 ; do
		ok=1
		for thisuname in $tmpuname_list ; do
			if [ "$thisuname" = "$tmpuname" ] ; then
				ok=0
				break
			fi
		done
		if [ $ok -eq 1 ] ; then
			#add this uname to uname_list
			tmpuname_list="$tmpuname_list $tmpuname"
     		#create passwd entry
			echo "${tmpuname}:${tmppasswd}:${tmpuid}:${tmpgid}:${tmprname}:`pwd`/${tmphome}/${tmpuname}:${tmpshell}" 1>&4
			#create user home directory
			mkdir -p ${tmphome}/${tmpuname}
			#create default .profile for user
			create_profile ${tmphome} ${tmpuname}
			#increment uid value
			tmpuid=`echo "$tmpuid + 1" | bc`
		else
			echo "$tmpuname already exists, skipping."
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
	echo "\nIs the above information correct? (y/n) \c"
	read choice
done

#trap SIGHUP SIGINT SIGQUIT SIGSTOP SIGKILL SIGTERM SIGSTP
trap trapper 1 2 3 9 15 18
#begin processing of roster file and dir creation
process_file $roster_file $passwd_file ${course_id}${section}

echo "done."
exit 0
