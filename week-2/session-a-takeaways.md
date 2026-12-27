# Week 2, Session A – Frameworks, rules, AI risk and how security work gets done

## Frameworks
A framework is a list made from the experience of companies that were already attacked, so you don't start from zero. We talked about three:
- NIST CSF 2.0: a map of all security work. It answers "did we think about everything?"
- ISO 27001: a management system with 93 controls. It answers "can we prove it to others?" and it is the only one where you get a certificate after an audit.
- CIS Controls v8: 18 controls in priority order. It answers "what do we do first?"

What I liked: they don't compete. Companies use CSF to talk, CIS to act and ISO to prove. Also a framework is not a guarantee, Equifax had policies for everything and still got hacked.

Framework vs CIS Benchmark: the framework says WHAT to do ("have a firewall on servers"), the benchmark says HOW to do it on a specific system (which setting, which value).

## NIST CSF functions
Govern, Identify, Protect, Detect, Respond, Recover. They are not steps that you finish one by one, all six run at the same time all the time.

## Three kinds of controls
- Preventive: stops it from happening (firewall, MFA, disk encryption)
- Detective: tells you that it happened (alert on many failed logins)
- Corrective: fixes it after (restore from backup, apply the patch)

You need all three. Every lock gets picked at some point, and if you have only prevention you find out about the attack from your customers. At Equifax nobody knew for 76 days.

## MITRE ATT&CK
A free catalogue of what real attackers do. Tactics are WHY (what the attacker wants at that moment), techniques are HOW. Every technique has a number, for example T1078 Valid Accounts (Colonial Pipeline) or T1190 Exploit Public-Facing Application (Equifax). Our 6 attack stages from week 1 become 14 tactics there.

## Policy, standard, procedure
- Policy: what must be true and why (signed by the owner, changes rarely)
- Standard: exactly how much, for example "at least 14 characters"
- Procedure: step by step how to do it

A policy without a standard can't be checked, and a standard without a procedure doesn't get done. And a policy has to be written so that people actually follow it, not in scary legal language.

## Data protection (GDPR)
Personal data is anything about a living person. A breach must be reported in 72 hours, and the fine can be up to 20 million euro or 4% of yearly turnover. Data is sorted by what happens if it leaks: Public, Internal, Confidential, Restricted. Medical notes are Restricted and should never go into an AI tool.

## Suppliers and AI
You can give the work to a supplier but not the responsibility (Target 2013 was hacked through the login of an air-conditioning company). Same with AI tools: make a list of what AI is used, whose data it sees and who is responsible for it (ISO 42001).

AI systems are hardened in layers: identities (users and agents), data, infrastructure and the LLM itself.

## Five processes of a security team
Fixing vulnerabilities, managing change, reviewing access, handling incidents, backups. This is most of the real job, done on time by a named person. Equifax is the example: the fix existed for two months but nobody applied it, because the system owners were not on the mailing list.

## Homework
I'm in the Red team (Mac users), so I wrote scripts that check CIS controls and print PASS or FAIL: [red-team](red-team/)

## Links
- CIS Benchmarks: https://www.cisecurity.org/cis-benchmarks
- BSI SiSyPHuS Win10: https://www.bsi.bund.de/EN/Service-Navi/Publikationen/Studien/SiSyPHuS_Win10/AP11/SiSyPHuS_AP11_node.html
