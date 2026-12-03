# LilyGO T-HaLow P4 / Taixin HaLow bring-up

This repository records the buildable starting point and results of testing the
LilyGO T-HaLow P4 with its Taixin HaLow radio and a Morse Micro MM8108 access
point. It pins the upstream LilyGO project as a Git submodule instead of
redistributing a copy of upstream or vendor driver source.

## Result

The ESP32-P4 v1.0 boots the LilyGO `halow_netif` example, initializes the
Taixin radio over SPI, and receives its firmware information. Radio firmware
v2.4.1.5-47054 scans and finds the MM8108 AP when configured on the same
frequency and bandwidth. Association was **not** successful: the station
reported association response status 1 and stayed at AID 0. No IP traffic was
verified. The cause has not been established.

The test AP was left configured with open, unencrypted security. Check its
current configuration and restore appropriate security before using it for
anything beyond isolated testing.

## Hardware and firmware

- LilyGO T-HaLow P4; tested ESP32-P4 silicon revision v1.0.
- Separate Taixin TXW8301-based HaLow radio. The ESP32-C6 coprocessor and
  `esp_wifi` are not the HaLow interface used by this example.
- ESP-IDF 5.5.6 was used for the verified build.
- Taixin radio firmware: v2.4.1.5-47054.
- The Morse Micro MM8108 AP was tested at 905.5 MHz / 1 MHz in regular AP
  mode. Those settings are test observations, not universal or region-legal
  defaults; check local regulations and your board variant.

## Build

Install ESP-IDF 5.4.1 or later for ESP32-P4 and activate its environment.
For example:

```sh
source ~/esp/esp-idf/export.sh
```

Clone this project with its pinned upstream dependency, then run:

```sh
git clone --recurse-submodules https://github.com/shawn-rosti/esp32-p4-taizin-halow-hackathon.git
cd esp32-p4-taizin-halow-hackathon
./scripts/build.sh
```

The script applies the local P4 v1.0 revision configuration to the pinned
LilyGO example, selects the ESP32-P4 target, and builds
`vendor/T-Halow-P4/examples/halow_netif`. The upstream revision is
`2bb0d61a91ef288ac237afa481d6dabf11087031`.

The original starter generated during early setup was not a working HaLow
project; this submodule-based source is the project that was built and
flashed.

## Flash and inspect

Connect the board over USB and close any other serial monitor. Put it in
download mode by holding BOOT, tapping RST, releasing RST, then releasing
BOOT. From the example directory, flash it with your serial port:

```sh
cd vendor/T-Halow-P4/examples/halow_netif
idf.py -p /dev/cu.usbmodemYOUR_PORT flash
```

Tap RST after flashing to boot the application. Automatic RTS reset was
unreliable on the tested board. The console is 115200 baud. Check startup for
SPI initialization, radio firmware information, link events, and AID; a
successful build or scan alone does not demonstrate association.

## Radio settings and networking

The Taixin radio is a separate firmware target from the ESP32-P4 application.
The example's SSID, security, channel, and bandwidth are configured on the
radio, not through `esp_wifi`. Firmware v2.4.1.5-47054 did not respond to the
older network-setting AT commands used previously, so the tested temporary
configuration was sent through the vendor SPI command interface. The
temporary provisioning utility is not part of this repository and its
site-specific settings are deliberately not hard-coded here.

The example defaults to station mode and a static address of
`10.99.0.2/24` with gateway `10.99.0.1`. Configure addressing for the actual
network in `idf.py menuconfig`; even a successful radio association does not
prove that IP routing or DHCP works.

Do not copy the upstream example's 866 MHz sample channel to a 915 MHz board.
Use a channel and power level permitted for the exact board variant and
regulatory region.

## Investigation notes

- The station initially found no AP at 905 MHz / 2 MHz. At 905.5 MHz / 1 MHz
  it later found the SSID and attempted association.
- Switching both ends to open security did not resolve association.
- The radio logged `assoc_resp status_code=1`; the AP logged authentication
  responses that were not acknowledged. These observations do not identify
  the root cause.
- Taixin's Wi-Fi Alliance certificate WFA130865 lists TXW8301 station
  firmware v2.4. The certificate does not identify the testbed AP or establish
  that this exact firmware build/configuration is the certified setup.
- A scan is not an over-the-air capture. To inspect association frames, use a
  separate HaLow radio in monitor mode while leaving the MM8108 in AP mode.
  Morse Micro documents capture procedures; Kismet documents MM8108 USB
  capture on macOS. Kismet notes its source does not report NDP frames.
- The Taixin radio upgrade required a factory reset. A matching older vendor
  firmware image exists, but it was not read back from the radio and rollback
  was not tested. Treat radio firmware changes as disruptive and plan recovery
  first.

## Sources and licensing

- [LilyGO T-HaLow P4 upstream](https://github.com/Xinyuan-LilyGO/T-Halow-P4)
  (pinned submodule; upstream and component license terms apply).
- [Wi-Fi Alliance certificate WFA130865](https://api.cert.wi-fi.org/api/certificate/download/public?variantId=132495).
- [Morse Micro sniffer guide](https://www.morsemicro.com/resources/appnotes/MM_APPNOTE-36_How_to_do_a_Sniffer_Capture.pdf).
- [Kismet MM8108 capture documentation](https://www.kismetwireless.net/docs/readme/datasources/wifi-halow-mm8108/).
- [Taixin MM8108 interoperability discussion](https://dev.taixin-semi.com/topic/62/ip-allocation-issues-with-morse-micro-and-taixin-products.).

No firmware binaries, serial logs, credentials, or local network addresses
from the test setup are included.
