# My lab

## What I set up
- Linux server (Ubuntu Server): IP 10.10.10.30, two adapters, Internal Network for the lab and NAT for internet
- Windows 11 client: I created the VM (Internal Network, planned IP 10.10.10.20), but I couldn't get Windows to run (see problems below)
- I didn't set up the DC, because I couldn't find a Windows Server version that works on my Mac

## Problems I had and how I fixed them
1. My Mac has an Apple chip (ARM), so normal ISO files didn't work. I had to download the ARM64 versions of Ubuntu and Windows.
2. I couldn't find the second network adapter in VirtualBox. It turned out the settings were in Basic mode, and after switching to Expert mode it showed up.
3. Copy-paste didn't work inside the Linux VM, so I connected to it with SSH from my Mac terminal. For that I had to add port forwarding in VirtualBox.
4. The Windows installer didn't see the disk. The reason was that Windows ARM doesn't have a driver for the SATA controller, so I moved the disk to an NVMe controller. After that the installer could see the disk and Windows installed.
5. But on the first boot Windows crashed with a blue screen: INACCESSIBLE_BOOT_DEVICE (0x7B). I deleted the disk and tried a clean install, but this time the installer got stuck at 10%. It looks like Windows on ARM doesn't work well yet in VirtualBox on Mac, so I'm going to ask for advice on what to do.

Also, the interface names in the instructions were enp0s3 and enp0s8, but on my machine they were enp0s8 and enp0s9, so I had to check them first with `ip -brief address`.
