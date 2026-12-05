# Lab 8 — Bandit 0–12, and your first bash script

Pair:                     Driver first half:
Machine: VM Workstation PRO 
Date: 05.12.2026

## What I did
Steps, with commands in code blocks. Not prose about the steps.

### Level 0 -> 1
cat readme
Read the readme file to get the password.

Level 1 -> 2
```
cat ./-
```
Using ./- forces cat to read the file named - instead of standard input.

Level 2 -> 3
```
cat "--spaces in this filename--"
```
Quotes handle the spaces and leading dashes in the filename.

Level 3 -> 4
```
ls -a && cat ...Hiding-From-You
```
ls -a reveals hidden files starting with a dot.

Level 4 -> 5
```
file ./-* && cat ./-file07
```
file checks the type to find the human-readable ASCII text file.

Level 5 -> 6
```
find . -type f -size 1033c ! -executable
cat ./maybehere07/.file2
```
find locates the file using size and permission attributes.

Level 6 -> 7
```
find / -user bandit7 -group bandit6 -size 33c 2>/dev/null
cat /var/lib/dpkg/info/bandit7.password
```
Searches the whole system; 2>/dev/null hides permission errors.

Level 7 -> 8
```
grep "millionth" data.txt
```
Searches for the keyword "millionth".

Level 8 -> 9
```
sort data.txt | uniq -u
```
uniq -u filters out duplicates to find the unique line.

Level 9 -> 10
```
strings data.txt | grep "==="
```
strings extracts readable text from the binary file.

Level 10 -> 11
```
base64 -d data.txt
```
Decodes the Base64 file.

Level 11 -> 12
```
cat data.txt | tr 'A-Za-z' 'N-ZA-Mn-za-m'
```
tr translates the ROT13 cipher back to plain text.

Level 12 -> 13
```
mkdir /tmp/mytemp && cd /tmp/mytemp
cp ~/data.txt . && xxd -r data.txt > data.bin
cat data8
```
Converted hex dump to binary, then repeatedly decompressed layers.


## Result
Successfully found all passwords and created the bash script.

## What did not work the first time
I had input bugs in the Ubuntu VM terminal, so I completed all the SSH connections using Windows PowerShell instead.

## Evidence

- [evidence/](script-run-level-5.txt/) — Successful script execution
- [evidence/](script-run-no-argument.txt/) -Error handling evidence
- [evidence/](shellcheck-clean.txt/) - ShellCheck passing
