# Awesome Time & Watchdog One-Liners [![Awesome](https://awesome.re/badge.svg)](https://awesome.re)

> Keep time exact. Keep the box alive. PTP sync on NVIDIA networking and watchdog timers on AMD silicon, one command at a time. Curated by RoZel-RoSle (K2 King) of NEXT Nexus.

Interface names, devices, and timeouts are examples. Swap in yours.

## Contents

- [PTP: Check the Hardware](#ptp-check-the-hardware)
- [PTP: Sync with linuxptp](#ptp-sync-with-linuxptp)
- [PTP: Monitor and Debug](#ptp-monitor-and-debug)
- [PTP: chrony and PHC Refclocks](#ptp-chrony-and-phc-refclocks)
- [PTP: NVIDIA ConnectX and Spectrum](#ptp-nvidia-connectx-and-spectrum)
- [Watchdog: AMD x86 (sp5100_tco)](#watchdog-amd-x86-sp5100_tco)
- [Watchdog: systemd](#watchdog-systemd)
- [Watchdog: Low-Latency Tuning](#watchdog-low-latency-tuning)
- [Watchdog: Zynq and Versal Linux](#watchdog-zynq-and-versal-linux)
- [Watchdog: Windows BSOD Triage](#watchdog-windows-bsod-triage)
- [Resources](#resources)

## PTP: Check the Hardware

- Hardware timestamping support - `ethtool -T eth0`
- Which PHC the NIC owns - `ethtool -T eth0 | grep 'PTP Hardware Clock'`
- List PTP clocks - `ls -l /dev/ptp*`
- Read the NIC clock - `sudo phc_ctl eth0 get`
- NIC clock vs system clock - `sudo phc_ctl eth0 cmp`

## PTP: Sync with linuxptp

- Run PTP and let BMCA pick roles - `sudo ptp4l -i eth0 -m`
- Force follower (slave) only - `sudo ptp4l -i eth0 -s -m`
- Layer 2 transport - `sudo ptp4l -i eth0 -2 -m`
- System clock follows the NIC - `sudo phc2sys -s eth0 -c CLOCK_REALTIME -w -m`

## PTP: Monitor and Debug

- Offset from master - `sudo pmc -u -b 0 'GET CURRENT_DATA_SET'`
- Who the grandmaster is - `sudo pmc -u -b 0 'GET PARENT_DATA_SET'`
- Sync status - `sudo pmc -u -b 0 'GET TIME_STATUS_NP'`
- Sniff PTP over UDP - `sudo tcpdump -ni eth0 udp port 319 or udp port 320`
- Sniff PTP over L2 - `sudo tcpdump -ni eth0 ether proto 0x88f7`
- Port state and delay mechanism - `sudo pmc -u -b 0 'GET PORT_DATA_SET'`
- Local clock class and accuracy - `sudo pmc -u -b 0 'GET DEFAULT_DATA_SET'`
- Discipline a PHC from a 1PPS pin (pin set up in ts2phc.cfg) - `sudo ts2phc -c eth0 -s generic -m`

## PTP: chrony and PHC Refclocks

- Offset, skew, and stratum - `chronyc tracking`
- Sources and refclocks, explained - `chronyc sources -v`
- Hardware vs kernel timestamps per source - `sudo chronyc ntpdata`
- Use the NIC clock as a refclock (reconfigures chrony) - `echo 'refclock PHC /dev/ptp0 poll 3 dpoll -2 offset 0' | sudo tee -a /etc/chrony/chrony.conf && sudo systemctl restart chrony`

## PTP: NVIDIA ConnectX and Spectrum

- Start Mellanox tools - `sudo mst start && sudo mst status`
- Real-time clock setting on ConnectX - `sudo mlxconfig -d /dev/mst/mt4125_pciconf0 q | grep -i REAL_TIME`
- Enable PTP on Cumulus (NVUE) - `nv set service ptp 1 enable on && nv set interface swp1 ptp enable on && nv config apply`
- PTP status on Cumulus - `nv show service ptp 1`

## Watchdog: AMD x86 (sp5100_tco)

- Is the driver loaded - `lsmod | grep sp5100_tco`
- Load it - `sudo modprobe sp5100_tco`
- Why it failed - `sudo dmesg | grep -i sp5100`
- Find a blacklist line - `grep -rn sp5100_tco /lib/modprobe.d /etc/modprobe.d`
- Watchdog devices - `ls -l /dev/watchdog*`
- Timeout and status - `sudo wdctl`
- Set a 15 s hardware timeout (reconfigures the watchdog) - `sudo wdctl -s 15 /dev/watchdog0`

## Watchdog: systemd

- Let systemd pet the watchdog - `sudo sed -i 's/^#\?RuntimeWatchdogSec=.*/RuntimeWatchdogSec=30s/' /etc/systemd/system.conf && sudo systemctl daemon-reexec`
- Confirm it took - `systemctl show -p RuntimeWatchdogUSec`
- Trip test (LAB ONLY, reboots the box) - `sudo sh -c 'echo 1 > /dev/watchdog'`

## Watchdog: Low-Latency Tuning

- NMI watchdog state - `cat /proc/sys/kernel/nmi_watchdog`
- Turn off NMI watchdog - `sudo sysctl -w kernel.nmi_watchdog=0`
- Turn off soft-lockup watchdog - `sudo sysctl -w kernel.watchdog=0`
- Make it permanent at boot - `sudo sed -i 's/GRUB_CMDLINE_LINUX_DEFAULT="/&nowatchdog nmi_watchdog=0 /' /etc/default/grub && sudo update-grub`

## Watchdog: Zynq and Versal Linux

- Which watchdog block this is - `cat /sys/class/watchdog/watchdog0/identity`
- Current timeout in seconds - `cat /sys/class/watchdog/watchdog0/timeout`
- Boot reason after a reset - `cat /sys/class/watchdog/watchdog0/bootstatus`
- Seconds left before it bites - `cat /sys/class/watchdog/watchdog0/timeleft`

## Watchdog: Windows BSOD Triage

- Last unexpected shutdowns (PowerShell) - `Get-WinEvent -FilterHashtable @{LogName='System';Id=41} -MaxEvents 5`
- Recent bug checks - `Get-WinEvent -FilterHashtable @{LogName='System';Id=1001} -MaxEvents 5 | fl TimeCreated,Message`
- Check system files - `sfc /scannow`

## Resources

- [linuxptp](https://linuxptp.nwtime.org/) - ptp4l, phc2sys, pmc.
- [NVIDIA PTP on Spectrum](https://developer.nvidia.com/blog/calculating-and-synchronizing-time-with-the-precision-timing-protocol-on-the-nvidia-spectrum-switch/) - How Spectrum hits ~10 ns.
- [Cumulus Linux PTP](https://docs.nvidia.com/networking-ethernet-software/cumulus-linux-518/System-Configuration/Date-and-Time/Precision-Time-Protocol-PTP) - NVUE config guide.
- [DOCA Time-Stamping](https://networking-docs.nvidia.com/doca/archive/3-6-0/time-stamping) - ConnectX and BlueField clocks.
- [sp5100_tco driver](https://github.com/torvalds/linux/blob/master/drivers/watchdog/sp5100_tco.c) - AMD FCH watchdog source.
- [Zynq 7000 SWDT](https://docs.amd.com/r/en-US/ug585-zynq-7000-SoC-TRM/System-Watchdog-Timer-SWDT) - System watchdog reference.
- [AXI Timebase WDT](https://www.amd.com/en/products/adaptive-socs-and-fpgas/intellectual-property/axi_timebase_wdt.html) - Soft watchdog IP for PL.

## Contributing

One line per entry: a short description, a dash, then the command in backticks. Anything that reboots or reconfigures gets a warning.

## License

[![CC0](https://licensebuttons.net/p/zero/1.0/88x31.png)](https://creativecommons.org/publicdomain/zero/1.0/)
