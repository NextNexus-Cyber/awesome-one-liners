# Awesome CAN Bus One-Liners [![Awesome](https://awesome.re/badge.svg)](https://awesome.re)

> One command, one frame. Controller Area Network one-liners for Linux SocketCAN, Python, and open hardware. Curated by RoZel-RoSel (K2 King) of NEXT Nexus.

**Safety first.** Practice on a virtual bus or your own bench. Never inject frames into a moving vehicle or a car you don't own.

## Contents

- [Bus Setup](#bus-setup)
- [Sniffing and Logging](#sniffing-and-logging)
- [Sending and Replay](#sending-and-replay)
- [DBC Decoding](#dbc-decoding)
- [ISO-TP and UDS Diagnostics](#iso-tp-and-uds-diagnostics)
- [Simulation and Security](#simulation-and-security)
- [CAN over Ethernet](#can-over-ethernet)
- [Resources](#resources)

## Bus Setup

- Virtual CAN sandbox - `sudo modprobe vcan && sudo ip link add dev vcan0 type vcan && sudo ip link set vcan0 up`
- Real interface at 500 kbit/s - `sudo ip link set can0 up type can bitrate 500000`
- CAN FD at 500k / 2M data - `sudo ip link set can0 up type can bitrate 500000 dbitrate 2000000 fd on`
- USB serial adapter (slcan) at 500k - `sudo slcand -o -c -s6 /dev/ttyUSB0 can0 && sudo ip link set can0 up`
- Interface stats and errors - `ip -details -statistics link show can0`

## Sniffing and Logging

- Dump every frame with timestamps - `candump -tz can0`
- Only one ID - `candump can0,123:7FF`
- Log to file for later - `candump -l can0`
- Spot changing bytes live - `cansniffer -c can0`
- Bus load percentage - `canbusload can0@500000 -r -t -b`
- Python logger to ASC - `python3 -m can.logger -i socketcan -c can0 -f capture.asc`
- Python live viewer - `python3 -m can.viewer -i socketcan -c can0`

## Sending and Replay

- Send one standard frame - `cansend can0 123#DEADBEEF`
- Send an extended-ID frame - `cansend can0 18FF50E5#0102030405060708`
- Random traffic for testing - `cangen vcan0 -g 10 -I r -L 8`
- Replay a log onto vcan - `canplayer -I candump-*.log vcan0=can0`
- Fixed-ID periodic generator every 50 ms - `cangen can0 -g 50 -I 123 -L 8 -D DEADBEEFCAFED00D`
- Kernel cyclic (BCM) frame every 100 ms - `python3 -c 'import can, time; b = can.Bus("can0", interface="socketcan"); b.send_periodic(can.Message(arbitration_id=0x123, data=[0x11,0x22,0x33,0x44,0x55,0x66,0x77,0x88]), 0.1); time.sleep(60)'`

## DBC Decoding

- List messages and signals in a DBC - `cantools dump vehicle.dbc`
- Decode live traffic - `candump can0 | python3 -m cantools decode vehicle.dbc`
- Plot signals from a log - `cat candump.log | python3 -m cantools plot vehicle.dbc`
- Convert DBC to KCD - `canconvert vehicle.dbc vehicle.kcd`
- Live decoded-signal monitor (TUI) - `cantools monitor -c can0 vehicle.dbc`
- Generate C pack/unpack source from a DBC - `cantools generate_c_source vehicle.dbc`
- Encode a named message and send it - `python3 -c 'import cantools, can; db = cantools.database.load_file("vehicle.dbc"); m = db.get_message_by_name("EngineData"); can.Bus("vcan0", interface="socketcan").send(can.Message(arbitration_id=m.frame_id, data=m.encode({"EngineSpeed": 2500, "EngineTemp": 90})))'`

## ISO-TP and UDS Diagnostics

- Watch ISO-TP traffic - `isotpdump -s 7E0 -d 7E8 -c can0`
- Send a UDS session request - `echo 10 03 | isotpsend -s 7E0 -d 7E8 can0`
- Read the response - `isotprecv -s 7E0 -d 7E8 -l can0`
- OBD-II engine RPM request - `cansend can0 7DF#02010C0000000000`
- Read the ECU VIN (UDS 0x22 F190) - `echo 22 F1 90 | isotpsend -s 7E0 -d 7E8 can0`
- Hard-reset an ECU (UDS 0x11 01) - `echo 11 01 | isotpsend -s 7E0 -d 7E8 can0`
- Hold a session open with TesterPresent - `while sleep 2; do cansend can0 7E0#023E800000000000; done`

## Simulation and Security

- Run the ICSim dashboard - `./icsim vcan0 & ./controls vcan0`
- Caring Caribou listener - `caringcaribou -i vcan0 listener`
- Find UDS ECUs on your bench - `caringcaribou -i vcan0 uds discovery`
- Enumerate supported UDS services - `caringcaribou -i vcan0 uds services 0x7e0 0x7e8`

## CAN over Ethernet

- Bridge a bus to another host - `cannelloni -I vcan0 -R 192.168.1.20 -r 20000 -l 20000`

## Resources

- [awesome-canbus](https://github.com/iDoka/awesome-canbus) - The flagship CAN tool directory.
- [awesome-automotive-can-id](https://github.com/iDoka/awesome-automotive-can-id) - Reverse-engineered CAN IDs and DBCs.
- [canbus-tools](https://github.com/dzid26/canbus-tools) - Firmware, SBC guides, and adapters.
- [can-utils](https://github.com/linux-can/can-utils) - The SocketCAN command-line toolkit.
- [cantools](https://github.com/cantools/cantools) - DBC/KCD parsing and decoding in Python.
- [SavvyCAN](https://github.com/collin80/SavvyCAN) - Cross-platform GUI analyzer.

## Contributing

One line per entry: a short description, a dash, then the command in backticks. Test it on vcan first.

## License

[![CC0](https://licensebuttons.net/p/zero/1.0/88x31.png)](https://creativecommons.org/publicdomain/zero/1.0/)
