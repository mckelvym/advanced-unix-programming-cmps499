#!/usr/bin/perl -w

# Mark McKelvy (jmm0468)
# CMPS499: Advanced Unix Programming
# October 7, 2007
# HW05

#Alternate solution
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
}
#if no arguments, prompt use for domain name and dns servers
else{
	print "Remote domain name: ";
	$remote_domain_name = <STDIN>;
	print "Remote dns server: ";
	$remote_dns_server = <STDIN>;
}
print "\n";

#uses 'host' to query a domain server, and a dns server for a list of known computers
#takes the output from the host program and pipes it to a simple awk script to do some work
#the awk script uses keys & values for ip address and associated aliases, then prints that information to a pipe
$file = "$host_prog -l ${remote_domain_name}. ${remote_dns_server}. | awk 'BEGIN{OFS=\"\\t\"} /has address/{if(\$4 != \"127.0.0.1\") ips[\$4]=\$1 \" \" ips[\$4]} END{for(each in ips){print each, ips[each]}}' |";
#setup to use $file as input to the program
open( INFILE, $file);

#setup to use $_ to print information to be sorted then written to file 'hosts'
open( SORTED, "| sort >> hosts");

#setup to overwrite "clobber" to file 'hosts'
open( SELF, "> hosts");

#progress message to user
print "Writing output to 'hosts'\n";

#ensures that at least the localhost is known about in the 'hosts' file
print SELF "127.0.0.1\tlocalhost\n";
close SELF; #close file for writing

#takes input from the 'file' listed above (ip addresses and associated aliases) and loops through
while(<INFILE>){ 
	#search for familiar format of digit.digit.digit.digit words|spaces
	#if this pattern is found then it is printed to 'hosts', sorted
	if ($_ =~ m/\d+.\d+.\d+.\d+ \w+|\s+/){
		print SORTED;
	}
	#if the pattern was not matched, the output from the host program was probably wrong, print error
	else{
		print "Format error\n";
		last; #exit while loop
	}
}
close SORTED; #close file for writing

#progress message to user
print "Done.\n";
