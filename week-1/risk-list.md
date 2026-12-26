# Risk list

## Risk 1: SSH password can be guessed
- Risk: my Linux server accepts SSH login with a password, so someone could try to guess it
- Likelihood: 2, because SSH is open only from my own Mac, but password attacks are very common
- Impact: 3, because if someone gets in, they have full control of the server
- Score: 2 × 3 = 6 (high)
- Treatment: Reduce. Use SSH keys and turn off password login.

## Risk 2: Updates are not installed
- Risk: after installation Ubuntu showed that 59 updates were waiting, so there can be known security holes
- Likelihood: 2, because the lab is isolated, but old software is one of the most common ways in
- Impact: 2, because an attacker could use a known bug, but it's a test lab with no real data
- Score: 2 × 2 = 4 (medium)
- Treatment: Reduce. Run `sudo apt update && sudo apt upgrade` and turn on automatic updates.

## Risk 3: Windows VM is not stable
- Risk: Windows crashes on VirtualBox on my Mac, so I can't use it for the lab
- Likelihood: 3, because it already happened
- Impact: 1, because it's only my lab and no real business depends on it
- Score: 3 × 1 = 3 (medium)
