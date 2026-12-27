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

## Risk 3: Network driver from a third party
- Risk: the network driver on my Windows client is not from Microsoft, I downloaded it from the internet (virtio-win). If the file was changed by someone, I would run their code with full rights.
- Likelihood: 1, because I took it from the official Fedora page and the driver is signed by Red Hat
- Impact: 3, because a driver runs inside the system kernel and can do anything
- Score: 1 × 3 = 3 (medium)
- Treatment: Reduce. Download drivers only from the official source, check that the driver is signed, and keep a clean snapshot to go back to.
