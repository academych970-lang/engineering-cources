# Week 2, Session B – Choose, write, sort and decide

## From risks to technology
In week 1 we only wrote down risks. Now we take each finding and decide which real control (setting, tool, rule) closes it. For example "SSH password can be guessed" becomes "use SSH keys and disable password login".

## Vulnerability assessment
A vulnerability goes through a path: it is discovered (scanner, vendor, someone reports it), recorded, scored, assigned to an owner, fixed and then checked again. The score is not just a feeling, it is calculated. CVSS looks at things like:
- how the attacker reaches it (from the network or only locally)
- how hard the attack is
- if the attacker needs a login or help from the user
- what is hit: confidentiality, integrity, availability

The same bug can be critical on one system and low on another, so priority depends on the company too, not only on the number.

## SSH keys and git from the terminal
Instead of a password or token, GitHub can use an SSH key. The private key stays on my computer, GitHub only gets the public key. The daily flow is:
`git pull` → change files → `git add` → `git commit -m "..."` → `git push`

From now on all homework goes to GitHub only from the terminal, not from the website.

## AI systems
AI brings new weak points. An AI router decides which model gets the request, so it becomes a single point of failure. Shadow AI is when people use AI tools that nobody approved, and company data leaves without anyone knowing. Firewalls don't always see this traffic, so you need rules, an approved tool list and logging.

## Full hardening of DC, Linux and Windows
Hardening goes in layers: start from the framework (CIS), then the OS (userspace and kernel settings), then the commands (cmdlets) that apply the settings, and execution restrictions so that random scripts can't run.

## Red team vs Blue team
In class the Red team ran their check scripts on the Blue team machines. Red only reads and reports PASS/FAIL, Blue fixes and runs again. Small details matter a lot (micromanagement): one profile of the firewall left on "Allow" is already a FAIL.

## Control checking architecture
Every control has two sides: a check (is it in place?) and a hardening step (put it in place). Together with the risk register this makes a loop: check → risk → fix → check again.

## Homework
My scripts now also write a risk register in CSV: [red-team](red-team/)
- False positive: the script says FAIL but everything is fine. False negative: the script says PASS but there is a problem. The second one is more dangerous.
