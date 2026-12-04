# Awesome One-Liners [![Awesome](https://awesome.re/badge.svg)](https://awesome.re)

> One command, one job. Battle-tested shell one-liners for Linux sysadmins, edge boxes, and bare metal. Curated by RoZel-RoSle (K2 King), NextNexus-Cyber maintainer and the producer behind The Mafia Kiss.

## Contents

- [Networking and DHCP](#networking-and-dhcp)
- [PXE and Netboot](#pxe-and-netboot)
- [Clustering](#clustering)
- [Time Sync (PTP)](#time-sync-ptp)
- [CAN Bus](#can-bus)
- [Disks and Files](#disks-and-files)
- [Processes and Logs](#processes-and-logs)
- [Android and Andronix](#android-and-andronix)

## Networking and DHCP

- Show active DHCP leases (ISC) - `grep -E 'lease|hardware|client-hostname' /var/lib/dhcp/dhcpd.leases`
- Test dhcpd.conf before restart - `dhcpd -t -cf /etc/dhcp/dhcpd.conf`
- Watch DHCP traffic live - `sudo tcpdump -ni eth0 port 67 or port 68 -vv`
- List listening ports with process - `ss -tulpn`
- Quick LAN host sweep - `nmap -sn 192.168.1.0/24`

## PXE and Netboot

- Confirm TFTP is serving - `tftp 127.0.0.1 -c get pxelinux.0 && ls -l pxelinux.0`
- Watch netboot requests - `sudo journalctl -fu tftpd-hpa`
- One-shot DHCP+TFTP with dnsmasq - `sudo dnsmasq -d --port=0 --enable-tftp --tftp-root=/srv/tftp --dhcp-range=192.168.1.100,192.168.1.200 --dhcp-boot=pxelinux.0`
- Write a minimal PXELINUX menu (overwrites default) - `printf 'DEFAULT linux\nLABEL linux\n  KERNEL vmlinuz\n  APPEND initrd=initrd ip=dhcp\n' | sudo tee /srv/tftp/pxelinux.cfg/default`
- Pull kernel and initrd out of a live ISO - `7z e -o/srv/tftp ubuntu.iso casper/vmlinuz casper/initrd`
- Watch raw TFTP requests - `sudo tcpdump -ni eth0 udp port 69 -vv`

## Clustering

- Pacemaker cluster status - `sudo pcs status --full`
- Run a command on every node - `for h in node1 node2 node3; do ssh "$h" uptime; done`
- Check corosync rings - `sudo corosync-cfgtool -s`
- Single-node k3s server - `curl -sfL https://get.k3s.io | sh -`
- Node join token on the server - `sudo cat /var/lib/rancher/k3s/server/node-token`
- Join an edge worker - `curl -sfL https://get.k3s.io | K3S_URL=https://10.0.0.1:6443 K3S_TOKEN=<node-token> sh -`
- Node readiness and load - `sudo k3s kubectl get nodes -o wide && sudo k3s kubectl top nodes`

## Time Sync (PTP)

- Check NIC hardware timestamping - `ethtool -T eth0`
- Run PTP slave on an interface - `sudo ptp4l -i eth0 -s -m`
- Sync system clock to PHC - `sudo phc2sys -s eth0 -w -m`

## CAN Bus

- Bring up a CAN interface at 500k - `sudo ip link set can0 up type can bitrate 500000`
- Dump all frames - `candump -tz can0`
- Send a test frame - `cansend can0 123#DEADBEEF`
- Spin up a virtual CAN for testing - `sudo modprobe vcan && sudo ip link add vcan0 type vcan && sudo ip link set vcan0 up`

## Disks and Files

- Top 10 biggest dirs here - `du -xh --max-depth=1 . | sort -rh | head -10`
- Find files over 1 GB - `find / -xdev -type f -size +1G 2>/dev/null`
- Disk usage at a glance - `df -hT -x tmpfs -x devtmpfs`

## Processes and Logs

- Top 5 memory hogs - `ps aux --sort=-%mem | head -6`
- Errors since boot - `journalctl -b -p err --no-pager`
- Follow a service log - `journalctl -fu nginx`

## Android and Andronix

- Update everything in Termux - `pkg update -y && pkg upgrade -y`
- Phone's IP inside Termux - `ip -4 addr show wlan0 | grep inet`
- Serve the current folder over Wi-Fi - `python3 -m http.server 8080`
- Distros you can install without root - `proot-distro list`
- Install and enter Ubuntu - `proot-distro install ubuntu && proot-distro login ubuntu`
- Phone storage inside the distro - `proot-distro login ubuntu --shared-tmp --bind /sdcard:/mnt/sdcard`
- Keep servers alive when the screen sleeps - `termux-wake-lock`

## More Lists

- [OSINT & Forensics](osint-forensics.md) - Domains, usernames, metadata, memory and mobile forensics.
- [CAN Bus](canbus.md) - SocketCAN, DBC decoding, ISO-TP/UDS, ICSim.
- [Embedded](embedded.md) - Serial, AVR, ESP32, STM32, OpenOCD, Rust, embedded Linux, Altera and open-source FPGA, sigrok.
- [Time & Watchdog](time-and-watchdog.md) - linuxptp, chrony PHC refclocks, NVIDIA PTP, and AMD watchdog timers.
- [NASA & Space](nasa-space.md) - NASA/JPL APIs, F Prime, cFS, Open MCT.
- [Stack Check](stack-check.sh) - Parallel status check for the Mobile Dev + OSINT stack. `sh stack-check.sh` shows failures only; `-v` lists everything with a count per status.

## Contributing

One line per entry: a short description, a dash, then the command in backticks. Test it before you PR it. Nothing destructive without a warning.

## License

[![CC0](https://licensebuttons.net/p/zero/1.0/88x31.png)](https://creativecommons.org/publicdomain/zero/1.0/)
