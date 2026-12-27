# My lab

## What I set up
- Linux server (Ubuntu Server): IP 10.10.10.30, two adapters, Internal Network for the lab and NAT for internet
- Windows 11 client (ARM): IP 10.10.10.20, Internal Network for the lab and NAT for internet. Ping to the Linux server works.
- I didn't set up the DC, because I couldn't find a Windows Server version that works on my Mac

## Problems I had and how I fixed them
1. My Mac has an Apple chip (ARM), so normal ISO files didn't work. I had to download the ARM64 versions of Ubuntu and Windows.
2. I couldn't find the second network adapter in VirtualBox. It turned out the settings were in Basic mode, and after switching to Expert mode it showed up.
3. Copy-paste didn't work inside the Linux VM, so I connected to it with SSH from my Mac terminal. For that I had to add port forwarding in VirtualBox.
4. The Windows installer didn't see the disk, and I thought the SATA controller was the problem, so I moved the disk to NVMe. That was a mistake: on the first boot Windows crashed with a blue screen (INACCESSIBLE_BOOT_DEVICE, 0x7B), and a clean install on NVMe got stuck at 10%. In the end I deleted the VM, made a new one with the default VirtualBox settings (SATA disk, TPM 2.0, Secure Boot) and this time Windows installed fine.
5. At the network screen of the setup Windows wanted internet and a Microsoft account. I pressed Shift+F10 and ran `OOBE\BYPASSNRO`, after that I could choose "I don't have internet" and create a local account.
6. After installing Guest Additions the screen went black. I fixed it by setting the resolution from my Mac with `VBoxManage controlvm "Windows-Client" setvideomodehint 1280 800 32`.
7. The biggest problem was the network. Windows ARM had no driver for the default VirtualBox network cards (one gave error code 10, the other had no driver at all). I changed the adapter type to virtio, downloaded the virtio-win ISO from the Fedora project and installed the NetKVM driver with `pnputil /add-driver D:\NetKVM\w11\ARM64\netkvm.inf /install`. After that the adapter came up and I set the static IP with PowerShell.
8. Windows Update showed "Error encountered". The lab adapter has DNS 10.10.10.10 (the DC that I don't have), so Windows was asking a DNS server that doesn't exist. I gave the lab adapter a higher interface metric, so the NAT adapter is used for internet, and the update worked.

Also, the interface names in the instructions were enp0s3 and enp0s8, but on my machine they were enp0s8 and enp0s9, so I had to check them first with `ip -brief address`.
