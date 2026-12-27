# Week 1, Session A – What security is, and how risk works

## Defense in depth
The idea is that you never rely on just one protection. You put several layers, so if one of them fails the next one still stops the attacker. For example, a company can have a firewall, strong passwords and backups at the same time. Even if someone gets past the firewall, they still need the password, and if everything goes wrong there are backups.

## Attack stages
Recon → Initial Access → Persistence → Privilege Escalation → Lateral Movement → Exfiltration/Destroy

For me the most interesting one was lateral movement. I didn't think about it before. I thought that if a hacker gets into one computer, that's the whole attack. But actually the first computer is just the start, and from there they try to reach the more important machines in the network.

## Threat actors
- Cybercriminals: they want money (ransomware, selling data)
- Nation-state groups: spying on other countries
- Hacktivists: they attack because of their ideas or to make a statement
- Insiders: people inside the company, sometimes on purpose and sometimes just by mistake

## Asset, Threat, Vulnerability, Risk
- Asset: something that has value, like a server, data or an account
- Threat: something that can cause harm, like a hacker or malware
- Vulnerability: a weak point, like a weak password or a system without updates
- Risk: how likely it is that a threat uses a vulnerability, and how bad it would be

## CIA
- C (Confidentiality): only the right people can see the data
- I (Integrity): nobody changes the data without permission
- A (Availability): the system works when people need it

## How risk is calculated
Risk = Likelihood × Impact

Likelihood is 1 (unlikely), 2 (possible) or 3 (likely). Impact is also scored from low to high, for example by how long a server is down: up to 1 hour is low, 1–4 hours is medium, more than that is high. When you multiply the two numbers, you see which risks you need to fix first.

## Risk treatment
- Reduce: add something that makes the risk smaller (updates, MFA, backups)
- Avoid: stop doing the risky thing completely
- Transfer: let someone else carry the risk, for example insurance
- Accept: if the risk is small and fixing it costs more, you just live with it

Also an important rule from the lesson: never change anything on a system without the owner's permission.

## Links
- Risk game (homework): https://first-line-web.vercel.app/
