# Advanced Unix Programming (CMPS 499) Class Projects

## About

Class projects and files for Advanced Unix Programming (CMPS 499) in the Fall of 2007.

Mostly my own work. Two files are by my friend William Zhang, included with credit: [hw4_sh/hw04_adduser.sh](hw4_sh/hw04_adduser.sh) (an alternate take on assignment 4) and [hw6_python/hw06.py](hw6_python/hw06.py) (assignment 6).

## Context

CMPS 499 was an advanced Unix course at the University of Louisiana at Lafayette.
Each assignment uses one Unix tool: grep, sed, awk, sh, perl or python.

The scripts ran on the university Unix systems (UCS) and on the Center for Advanced Computer Studies (CACS) systems.
Some UCS systems used Solaris.
Students used the `submit` command on the UCS systems to send their work to the instructor.

Some input files contain data from these systems in 2007, for example `last` output and a DNS host list.
The class roster in `hw4_sh` is fictitious.

| Folder | Tool | Task |
|---|---|---|
| [hw1_grep](hw1_grep) | grep | Select lines with regular expressions |
| [hw2_sed](hw2_sed) | sed | Edit text with sed scripts |
| [hw3_awk](hw3_awk) | awk | Report console and ftp usage from `last` output |
| [hw4_sh](hw4_sh) | sh | Make class accounts from a roster |
| [hw5_perl](hw5_perl) | perl | Make a hosts file from a DNS server |

## Assignment 1: grep

The assignment is in [hw01.pdf](hw1_grep/hw01.pdf).
My answers are in [hw01_ans.odt](hw1_grep/hw01_ans.odt).

The assignment has five parts:

1. Select the lines that start and end with one or more spaces.
2. Select the lines whose last non-blank character is `A`.
3. Select the lines that contain only an integer.
4. Write the five-character palindromes from a file to a new file.
5. Use grep in place of `cp`, `head`, `tail`, `cat`, `wc -l` and `cut`. If grep cannot do this, tell why.

## Assignment 2: sed

The assignment is in [hw02.pdf](hw2_sed/hw02.pdf).
Students must do problem 6 and four other problems.
I did problems 1, 2, 3, 6 and 7.

| Problem | Script | Task |
|---|---|---|
| 1 | [problem1.sed](hw2_sed/problem1.sed) | Delete the character before the last character of each line |
| 2 | [problem2.sed](hw2_sed/problem2.sed) | Put parentheses around each upper case letter |
| 3 | [problem3.sed](hw2_sed/problem3.sed) | Write the lines that contain a digit to a file for that digit |
| 6 | [problem6.sed](hw2_sed/problem6.sed) | Remove C and C++ comments |
| 7 | [problem7.sed](hw2_sed/problem7.sed) | Double-space a file |

Problem 6 uses [input.C](hw2_sed/input.C).
The other problems use [input.txt](hw2_sed/input.txt).
Each `.sedoutput` file shows the result of one script.
[hw02_ans.txt](hw2_sed/hw02_ans.txt) contains all scripts, inputs and outputs in one file.

To run a script, use `sed -f`:

```bash
$ echo 'Hello World, CMPS499' | sed -f problem2.sed
(H)ello (W)orld, (C)(M)(P)(S)499
```

Problem 3 writes its `.dat` files to the current directory.

Note: `problem6.sed` removes all of a line that contains a comment. This includes the code before the comment.

## Assignment 3: awk

The assignment is in [hw03.html](hw3_awk/hw03.html).
The script [hw03_ans.awk](hw3_awk/hw03_ans.awk) reads `last` output.
It adds the console and ftp session times for each user.
Then it shows the totals in hours and minutes.
It does not count sessions that are still logged in.

[hw03_input1.txt](hw3_awk/hw03_input1.txt) is the sample input from the assignment.
[hw03_input2.txt](hw3_awk/hw03_input2.txt) is `last` output from a UCS system.

```bash
$ awk -f hw03_ans.awk hw03_input1.txt
Usage Information

Console Usage:
mgr5211 had 15 minutes of console usage.

FTP Usage:
mgr5211 had 3 hours 9 minutes of ftp usage.
```

## Assignment 4: sh

The assignment is in [hw04.html](hw4_sh/hw04.html).
The script [hw04_ans.sh](hw4_sh/hw04_ans.sh) makes class accounts from a roster file.
It does these steps:

1. It asks for the roster file, the course and the section.
2. It writes a `passwd` file with one seven-field entry for each student. User IDs start at 1000. All students use group 1000.
3. It makes a class directory in the current directory. The name is the course and the section, for example `CMPS4992`.
4. It makes a home directory and a `.profile` file for each student.

The script skips a user name that occurs again.
It ignores interrupt signals while it processes the roster.
Only the users in `valid_users` can run the script.
Add your user name to this list before you run it.

[hw04_ans_solaris.sh](hw4_sh/hw04_ans_solaris.sh) is the same script for the Solaris `/bin/sh`.
That shell does not support `local` or `echo -n`.

[hw04_fa07roster.txt](hw4_sh/hw04_fa07roster.txt) is a sample roster.
The names and IDs are fictitious.
The first entry occurs two times, and the script skips the second one.

## Assignment 5: perl

The assignment is in [hw05.html](hw5_perl/hw05.html).
The scripts make a static host database file (see `man hosts`) for a remote network.
They get the list of hosts from the DNS server of the network with `host -l`.
The output file `hosts` shows each IP address with its host names, in IP address order.
If the server reply has a different format, the scripts show "Format error".

There are three versions:

- [hosts_generator.pl](hw5_perl/hosts_generator.pl) is an alternate solution. An awk program parses the `host` output.
- [hosts_generator2.pl](hw5_perl/hosts_generator2.pl) parses the `host` output in Perl and does the format check.
- [hosts_generator3.pl](hw5_perl/hosts_generator3.pl) is the final version. It also sorts by IP address and shows the output on the screen.

[host_output.txt](hw5_perl/host_output.txt) is the output of `host -l` from the CACS DNS server in 2007.
[hosts](hw5_perl/hosts) is the result.

```bash
$ ./hosts_generator3.pl cacs.louisiana.edu bayou.cacs.louisiana.edu
```

If you do not give the two arguments, the script asks for them.
The script uses `/home/mgr5211/host` as the host command.
On other systems, change `$host_prog` to `host`.
Most DNS servers do not permit zone transfers (`host -l`) today.
To test without a DNS server, use the commented line that reads `host_output.txt`.
