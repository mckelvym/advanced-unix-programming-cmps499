BEGIN{ print "Usage Information" }
$2 == "ftp" {
	if($10 != "in")
	{
		timestring=substr($10, 2, index($10,")")-2)
		split(timestring,tmptime1,":")
		split(ftp_usage[$1],tmptime2,":")
		tmptime2[1]+=tmptime1[1]
		tmptime2[2]+=tmptime1[2]
		if(tmptime2[2] >= 60){
			tmptime2[2]-=60
			tmptime2[1]+=1
		}
		if(tmptime2[2] < 10){
			tmptime2[2]=sprintf("0%d",tmptime2[2])
		}
		ftp_usage[$1]=sprintf("%d:%s",tmptime2[1],tmptime2[2])
	}
}
$2 == "console" {
	if($10 != "in")
	{
		timestring=substr($10, 2, index($10,")")-2)
		split(timestring,tmptime1,":")
		split(console_usage[$1],tmptime2,":")
		tmptime2[1]+=tmptime1[1]
		tmptime2[2]+=tmptime1[2]
		if(tmptime2[2] >= 60){
			tmptime2[2]-=60
			tmptime2[1]+=1
		}
		if(tmptime2[2] < 10){
			tmptime2[2]=sprintf("0%d",tmptime2[2])
		}
		console_usage[$1]=sprintf("%d:%s",tmptime2[1],tmptime2[2])
	}
}
END{
	printf("\nConsole Usage:\n")
	for(user in console_usage){
		printf("%s had ",user)
		split(console_usage[user],tmptime,":")
		if(tmptime[1] == 0){
			if(tmptime[2] == 0){
				printf("less than a minute")
			}
			else{
				if(tmptime[2] == 1){
	 				printf("%d minute",tmptime[2])
				}
				else{
	 				printf("%d minutes",tmptime[2])
				}
			}
		}
		else{
			if(tmptime[1] == 1){
				printf("%d hour ",tmptime[1])
			}
			else{
				printf("%d hours ",tmptime[1])
			}
			if(tmptime[2] == 1){
				printf("%d minute",tmptime[2])
			}
			else{
				printf("%d minutes",tmptime[2])
			}

		}
		printf(" of console usage.\n")
	}
	printf("\nFTP Usage:\n")
	for(user in ftp_usage){
		printf("%s had ",user)
		split(ftp_usage[user],tmptime,":")
		if(tmptime[1] == 0){
			if(tmptime[2] == 0){
				printf("less than a minute")
			}
			else{
				if(tmptime[2] == 1){
	 				printf("%d minute",tmptime[2])
				}
				else{
	 				printf("%d minutes",tmptime[2])
				}
			}
		}
		else{
			if(tmptime[1] == 1){
				printf("%d hour ",tmptime[1])
			}
			else{
				printf("%d hours ",tmptime[1])
			}
			if(tmptime[2] == 1){
				printf("%d minute",tmptime[2])
			}
			else{
				printf("%d minutes",tmptime[2])
			}
		}
		printf(" of ftp usage.\n")
	}
}
