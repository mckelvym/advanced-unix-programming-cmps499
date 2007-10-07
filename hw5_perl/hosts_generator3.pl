#!/usr/bin/perl -w

# Mark McKelvy (jmm0468)
# CMPS499: Advanced Unix Programming
# October 7, 2007
# HW05

#Perl script that will generate the static host database file
# for a remote network. Accepts as arguments (or prompts for,
# if missing) the remote network's domain name and the name of
# the remote network's Domain Network Server. Then queries the
# server for a list of known systems and aliases and generates
# a host file from the server's responses.
#The output from the script is a text file that follows the
# standard host database file format and contains every host in
# the remote network listed in order by IP address. Each host
# includes a list of their aliases.
#Different servers may respond with different formats. Script
# accepts replies from DNS servers that use the format used by
# the CACS DNS server. It reports a "Format error" for any other
# type of server response, or if there or no hosts returned.

#remote domain name to connect to, ex: cacs.louisiana.edu
$remote_domain_name = "";

#remote domain name server with list of computers, ex: bayou.cacs.louisiana.edu
$remote_dns_server = "";

#host querying program, returns a list of computers known from a dns server
$host_prog = "/home/mgr5211/host";
#$host_prog = "host";

#check how many arguments were passed to program
$argc = @ARGV;

#flag for format error
$format_error = 1;

#if at least two arguments, assume first is domain name and second is dns server
if ($argc >= 2){
	#set domain name and dns servers from args
	$remote_domain_name = $ARGV[0];
	$remote_dns_server = $ARGV[1];
	#print their values to screen
	print "Remote domain name: $remote_domain_name \n";
	print "Remote dns server: $remote_dns_server \n";
}
#if one argument, assume first is domain name and prompt for dns server
elsif ($argc == 1){
	#set domain name server from arg
	$remote_domain_name = $ARGV[0];
	#print their values to screen
	print "Remote domain name: $remote_domain_name \n";
	print "Remote dns server: ";
	$remote_dns_server = <STDIN>;
	chop($remote_dns_server); #chop '\n' off of string
}
#if no arguments, prompt use for domain name and dns servers
else{
	print "Remote domain name: ";
	$remote_domain_name = <STDIN>;
	print "Remote dns server: ";
	$remote_dns_server = <STDIN>;
	chop($remote_domain_name); #chop '\n' off of string
	chop($remote_dns_server); #chop '\n' off of string
}
print "\n";

#uses 'host' to query a domain server, and a dns server for a list of known computers
#takes the output from the host program and prints it to a pipe
$file = "$host_prog -l ${remote_domain_name}. ${remote_dns_server}. | ";
#$file = "cat host_output.txt | ";

#setup to use $file as input to the program
open( INFILE, $file);

#setup to print information to be sorted then written to file 'hosts'
open( SORTED, "| sort -n | awk '{\$1+=0;\$2+=0;\$3+=0;\$4+=0;rest=\"\";for(i=5; i <= NF; i++){rest=rest \" \" \$i};print \$1 \".\" \$2 \".\" \$3 \".\" \$4 \"\\t\" rest}' | tee -a hosts");

#setup to overwrite "clobber" to file 'hosts'
open( SELF, "| tee hosts");

#takes input from the 'file' listed above, loops through searching for ip addresses and associated aliases
while(<INFILE>){ 
	#search for "'hostname' has address 'ip'" pattern and stuff it into associative array 'ips'
	if ($_ =~ m/(\w+(?:.|\w)*) has address (\d+.\d+.\d+.\d+)/){
		#if found at least one match, clear format error flag
		if($format_error == 1){
			$format_error = 0;
		}
		#check if current key has values already
		if(defined($ips{$2})){
			#prepend new alias to current key's value
			$ips{$2} = "$1 $ips{$2}";
		}
		#current key does not have value
		else{
			#set alias for current key
			$ips{$2} = "$1";
		}
	}
}

#check format error flag and report it if set to 1
if($format_error == 1){
	print "Format error or no hosts known.\n";
}
else{
	#progress message to user
	print "Writing output to 'hosts'\n";

	#write localhost to top of 'hosts' file
	print SELF "127.0.0.1\t localhost\n";
	close SELF; #close file for writing

	#get a list of all available keys in associative array 'ips'
	@thekeys = keys %ips;

	#loop over 'ips' using its keys and print ip address, aliases to the sorted output
	foreach (@thekeys){
		#if the ip doesn't match localhost, pipe to sort tool
		if ($_ !~ "127.0.0.1"){
			#save each digit
			if ($_ =~ m/(\d+).(\d+).(\d+).(\d+)/){
				$f[0] = $1;
				$f[1] = $2;
				$f[2] = $3;
				$f[3] = $4;
				#pad digits with zeroes to make sorting easier
				for ($index = 0; $index <= 3; $index++){
					if ($f[$index] < 10){
						$f[$index] = "00$f[$index]";
					}
					elsif ($f[$index] < 100){
						$f[$index] = "0$f[$index]";
					}
				}
				#print padded ip values and alias(es)
				print SORTED "$f[0] $f[1] $f[2] $f[3] $ips{$_}\n";
			}
		}
	}
	close SORTED; #close file for writing
}
#progress message to user
print "Done.\n";


