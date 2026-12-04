# Awesome Embedded One-Liners [![Awesome](https://awesome.re/badge.svg)](https://awesome.re)

> One command, one board. Embedded one-liners for microcontrollers, bare metal, embedded Linux, and FPGA. Curated by RoZel-RoSle (K2 King) of NEXT Nexus.

Ports, chips, and addresses are examples. Swap in yours.

## Contents

- [Serial Consoles](#serial-consoles)
- [AVR and Arduino](#avr-and-arduino)
- [ESP32 and ESP8266](#esp32-and-esp8266)
- [STM32 and ARM Cortex-M](#stm32-and-arm-cortex-m)
- [Rust Embedded](#rust-embedded)
- [Binary Inspection](#binary-inspection)
- [I2C and GPIO on Linux](#i2c-and-gpio-on-linux)
- [Embedded Linux](#embedded-linux)
- [FPGA (Intel/Altera)](#fpga-intelaltera)
- [RTL Lint and Open-Source FPGA](#rtl-lint-and-open-source-fpga)
- [Logic Analyzers (sigrok)](#logic-analyzers-sigrok)
- [Resources](#resources)

## Serial Consoles

- Find your board's port - `ls /dev/ttyUSB* /dev/ttyACM* 2>/dev/null`
- Watch it appear on plug-in - `sudo dmesg -w | grep -i tty`
- Open a console at 115200 - `picocom -b 115200 /dev/ttyUSB0`
- Same with screen - `screen /dev/ttyACM0 115200`
- Serial number for udev rules - `udevadm info -q property -n /dev/ttyUSB0 | grep SERIAL`

## AVR and Arduino

- Flash a hex to an Uno - `avrdude -c arduino -p m328p -P /dev/ttyACM0 -b 115200 -U flash:w:firmware.hex:i`
- Read the fuses - `avrdude -c usbasp -p m328p -U lfuse:r:-:h -U hfuse:r:-:h`
- Compile and upload from CLI - `arduino-cli compile -b arduino:avr:uno blink && arduino-cli upload -p /dev/ttyACM0 -b arduino:avr:uno blink`

## ESP32 and ESP8266

- Identify the chip - `esptool.py --port /dev/ttyUSB0 chip_id`
- Wipe flash - `esptool.py --port /dev/ttyUSB0 erase_flash`
- Write firmware fast - `esptool.py --port /dev/ttyUSB0 --baud 460800 write_flash 0x0 firmware.bin`
- ESP-IDF build, flash, monitor - `idf.py -p /dev/ttyUSB0 flash monitor`

## STM32 and ARM Cortex-M

- Probe an ST-Link - `st-info --probe`
- Flash a bin to STM32 - `st-flash write firmware.bin 0x08000000`
- Program, verify, reset with OpenOCD - `openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c "program firmware.elf verify reset exit"`
- Attach GDB to OpenOCD - `arm-none-eabi-gdb firmware.elf -ex 'target extended-remote :3333'`
- Flash a raw .bin to an RP2040 at XIP base (erases the sectors it writes) - `openocd -f interface/cmsis-dap.cfg -f target/rp2040.cfg -c "adapter speed 5000; init; reset halt; flash write_image erase firmware.bin 0x10000000; reset run; exit"`
- Dump 256 KB of STM32 flash to a file - `openocd -f interface/stlink.cfg -f target/stm32f4x.cfg -c "init; halt; dump_image dump.bin 0x08000000 0x40000; exit"`
- Autoprobe JTAG TAP IDCODEs, no target config - `openocd -f interface/ftdi/olimex-arm-usb-tiny-h.cfg -c "adapter speed 1000; init; scan_chain; exit"`
- List DFU devices - `dfu-util -l`
- Flash over USB DFU - `dfu-util -a 0 -s 0x08000000:leave -D firmware.bin`

## Rust Embedded

- List connected probes - `probe-rs list`
- Flash and run with RTT logs - `probe-rs run --chip STM32F411CEUx target/thumbv7em-none-eabihf/release/app`
- Add a Cortex-M4F target - `rustup target add thumbv7em-none-eabihf`

## Binary Inspection

- Flash and RAM usage - `arm-none-eabi-size firmware.elf`
- ELF to raw bin - `arm-none-eabi-objcopy -O binary firmware.elf firmware.bin`
- 20 biggest symbols - `arm-none-eabi-nm --size-sort -S firmware.elf | tail -20`
- Crash address to source line - `arm-none-eabi-addr2line -e firmware.elf 0x08001234`
- Disassemble - `arm-none-eabi-objdump -d firmware.elf | less`

## I2C and GPIO on Linux

- Scan an I2C bus - `i2cdetect -y 1`
- Read a register - `i2cget -y 1 0x48 0x00`
- List GPIO lines - `gpioinfo`
- Drive a pin high (libgpiod v1) - `gpioset gpiochip0 17=1`

## Embedded Linux

- Buildroot image for a Pi 4 - `make raspberrypi4_64_defconfig && make`
- Yocto minimal image - `bitbake core-image-minimal`
- Write an image to SD - `sudo dd if=sdcard.img of=/dev/sdX bs=4M status=progress conv=fsync`
- Device tree blob to source - `dtc -I dtb -O dts -o board.dts board.dtb`

## FPGA (Intel/Altera)

- See JTAG chain - `jtagconfig`
- Program a .sof over USB-Blaster - `quartus_pgm -c USB-Blaster -m JTAG -o "p;output_files/top.sof"`
- Full compile from CLI - `quartus_sh --flow compile top`

## RTL Lint and Open-Source FPGA

- Lint Verilog/SystemVerilog, all warnings - `verilator --lint-only -Wall top.sv`
- Analyze and elaborate VHDL - `ghdl -a top.vhd && ghdl -e top`
- Quick synthesis sanity check - `yosys -p "read_verilog top.v; synth -top top"`
- Flash an iCE40 over FTDI SPI - `iceprog top.bin`
- Load an ECP5 bitstream on a ULX3S - `openFPGALoader -b ulx3s top.bit`

## Logic Analyzers (sigrok)

- Find connected analyzers - `sigrok-cli --scan`
- 1M samples at 24 MHz on D0-D3 (fx2lafw) - `sigrok-cli -d fx2lafw --config samplerate=24m --channels D0,D1,D2,D3 --samples 1m -o capture.sr`
- Decode SPI from a capture - `sigrok-cli -i capture.sr -P spi:clk=D0:mosi=D1:miso=D2:cs=D3`
- Live-decode UART at 115200 - `sigrok-cli -d fx2lafw --config samplerate=1m --channels D0 --continuous -P uart:rx=D0:baudrate=115200`

## Resources

- [awesome-embedded](https://github.com/memfault/awesome-embedded) - Production firmware libraries.
- [awesome-embedded-systems](https://github.com/embedded-boston/awesome-embedded-systems) - RTOS and serialization picks.
- [Awesome-Embedded](https://github.com/nhivp/Awesome-Embedded) - Learning and reference hub.
- [awesome-embedded-rust](https://github.com/rust-embedded/awesome-embedded-rust) - no_std crates, HALs, Embassy.
- [awesome-embedded-linux](https://github.com/fkromer/awesome-embedded-linux) - Yocto, Buildroot, bootloaders.

## Contributing

One line per entry: a short description, a dash, then the command in backticks. Test it on real hardware first.

## License

[![CC0](https://licensebuttons.net/p/zero/1.0/88x31.png)](https://creativecommons.org/publicdomain/zero/1.0/)
