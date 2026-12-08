<p align="center">
  <img src="docs/media/hero.webp" width="100%" alt="VPN // Comparison: the Ringmast4r top hat turns in the middle of three tunnels, one for each VPN, while packets run through all three">
</p>

<p align="center"><b>RINGMAST4R</b>&nbsp;&nbsp;·&nbsp;&nbsp;3 VPNS, 1 LAB&nbsp;&nbsp;·&nbsp;&nbsp;29 SOURCE PAGES, 87 QUOTES CHECKED&nbsp;&nbsp;·&nbsp;&nbsp;READ AND RUN ON DECEMBER 8, 2026</p>

<p align="center">
<a href="./VERSION"><img src="https://img.shields.io/badge/Version-0.1.0-52B1E0?style=for-the-badge&labelColor=000000" alt="Version 0.1.0"></a>
<a href="#-the_lab"><img src="https://img.shields.io/badge/Lab-3_of_3_tunnels_pass-52B1E0?style=for-the-badge&labelColor=000000" alt="In the lab, 3 of 3 tunnels pass"></a>
<a href="docs/sources.md"><img src="https://img.shields.io/badge/Sources-29_pages%2C_87_quotes-000000?style=for-the-badge&labelColor=000000" alt="29 source pages, 87 quotes"></a>
<a href="#-the_lab"><img src="https://img.shields.io/badge/Lab_runs_on-Linux-000000?style=for-the-badge&labelColor=000000" alt="The lab runs on Linux"></a>
<a href="#-good_to_know"><img src="https://img.shields.io/badge/Code-MIT-000000?style=for-the-badge&labelColor=000000" alt="The code is under the MIT licence"></a>
</p>

<br>

## `> what_is_this`

```text
you@lab:~$ cat vpn-comparison.txt

  NAME:      VPN // Comparison
  COMPARES:  strongSwan (IPsec, IKEv2), WireGuard and OpenVPN
  ANSWERS:   which one to use for which job, and why
  PROVES:    a lab joins two made-up offices all three ways on one Linux machine
  CITES:     every claim links to the page it comes from, and a script checks the quotes
  STATUS:    [ 0.1.0 ] read and run on December 8, 2026
```

Three free programs build an encrypted tunnel between two places: strongSwan, which speaks IPsec, the standard that firewalls and clouds speak; WireGuard; and OpenVPN. Most comparisons of them repeat each other. This one says which to use for which job, puts each claim next to the sentence it rests on, and comes with a lab that builds the same tunnel all three ways so you can look for yourself.

`Linux` [`strongSwan`](https://strongswan.org/) [`WireGuard`](https://www.wireguard.com/) [`OpenVPN`](https://openvpn.net/community/) `IPsec` `IKEv2` `Network namespaces` `Bash` `VPN` `Comparison` - three ways to build a tunnel, side by side, with a lab that runs them.

<br>

## `> screens`

<p align="center"><img src="docs/media/demo.webp" width="100%" alt="The lab in a terminal: with no tunnel the ping fails and the internet reads it, then WireGuard, strongSwan and OpenVPN each carry the pings while the internet reads nothing, and a table sets the three side by side"></p>

The lab, as it ran on December 8, 2026: what the script printed, played back at the speed it came (14 seconds). [The same lines as text](docs/lab-run.txt). Every address in it is from the ranges kept for examples, and the keys were made for that run and deleted with it.

<br>

## `> what_it_does`

<p align="center"><img src="docs/media/tile-short-answer.webp" width="100%" alt="Which one, and when: a list of jobs and the VPN to use for each"></p>
<p align="center"><img src="docs/media/tile-wireguard.webp" width="100%" alt="WireGuard: ten settings and two key pairs. The lab's own lines for it, with wg show"></p>
<p align="center"><img src="docs/media/tile-strongswan.webp" width="100%" alt="strongSwan: the one the other end already speaks. The lab's own lines for it, with swanctl --list-sas"></p>
<p align="center"><img src="docs/media/tile-openvpn.webp" width="100%" alt="OpenVPN: the one that can use TCP. The lab's own lines for it, with its log"></p>
<p align="center"><img src="docs/media/tile-on-the-wire.webp" width="100%" alt="What an outsider sees: with no tunnel the addresses inside the offices, with a tunnel only the two public addresses and a port or a protocol"></p>
<p align="center"><img src="docs/media/tile-side-by-side.webp" width="100%" alt="Measured, not repeated: settings, packets until the first answer and bytes on the wire for all three"></p>
<p align="center"><img src="docs/media/tile-sources.webp" width="100%" alt="Every claim has its source: the script reads 29 pages again and finds all 87 quoted sentences"></p>

<br>

## `> the_short_answer`

Pick by the job, not by the name. The letters in brackets lead to the sentence each claim rests on, in [docs/sources.md](docs/sources.md).

| The job | Use | Why |
|:--|:--|:--|
| **Join two networks, and both ends are yours** | **WireGuard** | The least to write and the least to get wrong: 10 settings in the lab, against 18 and 26 [[M1]](docs/sources.md#measured). Each side has one key pair and the other side's public key, and that is the whole sign-in [[W1]](docs/sources.md#w1). It has been in the Linux kernel since 5.6: the install page still names a separate module for “Users of kernels < 5.6” [[W6]](docs/sources.md#w6) |
| **Join your network to AWS, Azure or Google Cloud, or to a firewall someone else runs** | **strongSwan** | The other end has already chosen. AWS “supports Internet Protocol security (IPsec) VPN connections” [[C1]](docs/sources.md#c1). Azure's site-to-site connection is an “IPsec/IKE VPN tunnel” [[C3]](docs/sources.md#c3). Google's Cloud VPN works “through an IPsec VPN connection” [[C5]](docs/sources.md#c5) |
| **Let people connect with the VPN client their laptop or phone already has** | **strongSwan** | IKEv2 is in Windows' “Built-in VPN client” [[C6]](docs/sources.md#c6) and in “the built-in IKEv2 VPN client” of Apple's systems [[C7]](docs/sources.md#c7), so there is nothing to install. strongSwan can pass the password check on to a RADIUS server and keep keys on smart cards [[S2]](docs/sources.md#s2) |
| **Connect from a network that only lets web traffic out** | **OpenVPN** | It is the only one of the three that can run over TCP [[O1]](docs/sources.md#o1), so it can use port 443 as a website does [[C4]](docs/sources.md#c4). WireGuard “explicitly does not support tunneling over TCP” [[W3]](docs/sources.md#w3), and strongSwan lists the standard for it as not supported [[S5]](docs/sources.md#s5). This gets you past a port filter. Hiding that it is a VPN is another matter: the manual says only that its `tls-crypt` option “makes it harder to identify OpenVPN traffic as such” [[O1]](docs/sources.md#o1) |
| **Hand each person an address and a DNS server, and ask for a user name and password** | **OpenVPN** or **strongSwan** | Both have it built in [[O1]](docs/sources.md#o1) [[S4]](docs/sources.md#s4) [[S6]](docs/sources.md#s6). For WireGuard, “key distribution and pushed configurations are out of scope” [[W1]](docs/sources.md#w1): you add a tool on top of it or write each peer by hand |
| **Carry a whole Ethernet network, not only IP** | **OpenVPN** | Its `tap` devices “encapsulate Ethernet 802.3 (OSI Layer 2)” [[O1]](docs/sources.md#o1). WireGuard “encapsulates IP packets” [[W1]](docs/sources.md#w1), and a strongSwan tunnel is described by the IP networks at its two ends |
| **A rulebook names the algorithms, or names IPsec** | **strongSwan** | NIST has a guide to IPsec VPNs [[C8]](docs/sources.md#c8), and you list the algorithms you allow [[S11]](docs/sources.md#s11). OpenVPN's ciphers can be chosen as well [[O1]](docs/sources.md#o1). WireGuard has one set, named on its protocol page, with no AES in it [[W2]](docs/sources.md#w2) |
| **A key exchange made to hold against quantum computers** | **strongSwan** | ML-KEM since version 6.0.0 [[S10]](docs/sources.md#s10) [[S1]](docs/sources.md#s1). WireGuard “is not, by default, post-quantum secure” and offers its optional pre-shared key as an extra layer [[W3]](docs/sources.md#w3). OpenVPN's manual offers a shared key around the handshake as “"poor-man's" post-quantum security”, with no forward secrecy [[O1]](docs/sources.md#o1) |
| **Phones and laptops that hop between Wi-Fi and mobile data** | **WireGuard** or **strongSwan** | WireGuard: “full IP roaming on both ends” [[W1]](docs/sources.md#w1), with nothing to set. strongSwan: “Dynamic IP address and interface update with MOBIKE” [[S1]](docs/sources.md#s1). OpenVPN has an option for it, `float`: “Allow remote peer to change its IP address and/or port number” [[O1]](docs/sources.md#o1) |
| **A private front door for a server at home** | **WireGuard** | One outgoing UDP connection and ten settings. We run a game server this way: [dragonwilds-home-server](https://github.com/Ringmast4r/dragonwilds-home-server) |

<br>

## `> side_by_side`

| | strongSwan | WireGuard | OpenVPN |
|:--|:--|:--|:--|
| **What it is** | The program that sets up IPsec. It does the key exchange (IKE) and leaves the traffic to the operating system [[S1]](docs/sources.md#s1) [[S2]](docs/sources.md#s2) | A VPN protocol with its own programs. “Initially released for the Linux kernel”, today on every common system [[W1]](docs/sources.md#w1) | A VPN program of its own design, built on TLS [[O1]](docs/sources.md#o1) |
| **Newest release** [[M2]](docs/sources.md#measured) | 6.2.0, December 7, 2026 | wireguard-tools v1.0.20260223. The Linux part comes with the kernel | 2.7.10, December 2, 2026 |
| **Licence** [[M4]](docs/sources.md#measured) | GPL 2 or later | GPL 2 for the tools, MIT for the Go and Windows versions | GPL 2 |
| **Travels as** | UDP 500 and UDP 4500 for the key exchange. Then ESP, which is an IP protocol of its own (number 50) without ports, or ESP inside UDP 4500 when a NAT is in the way [[S3]](docs/sources.md#s3) [[S4]](docs/sources.md#s4) | UDP only [[W2]](docs/sources.md#w2), on a port you choose. The project's examples use 51820 [[W5]](docs/sources.md#w5) | UDP or TCP, port 1194 unless you choose another [[O1]](docs/sources.md#o1) |
| **Can use TCP** | No [[S5]](docs/sources.md#s5) | No [[W3]](docs/sources.md#w3) | Yes, though it “is designed to operate optimally over UDP” [[O1]](docs/sources.md#o1) |
| **Each side proves itself with** | A pre-shared key, a certificate, or a login through EAP, with RADIUS behind it if you like; keys can sit on a smart card [[S2]](docs/sources.md#s2) [[S6]](docs/sources.md#s6) | A public key. An optional pre-shared key can be mixed in [[W2]](docs/sources.md#w2) | A certificate, checked against an authority or against a fingerprint; a user name and password; plug-ins [[O1]](docs/sources.md#o1) |
| **Algorithms** | Negotiated. You list what you allow [[S11]](docs/sources.md#s11) | One set: ChaCha20, Poly1305, Curve25519, BLAKE2s [[W2]](docs/sources.md#w2) | Negotiated. AES-256-GCM, AES-128-GCM and ChaCha20-Poly1305 by default since 2.6 [[O1]](docs/sources.md#o1) |
| **Where the encryption runs** | In the kernel: the traffic is “relegated to the network and IPsec stack of the operating system kernel” [[S2]](docs/sources.md#s2) | In the kernel on Linux [[W1]](docs/sources.md#w1) | In the `openvpn` program. With the kernel module `ovpn` (in Linux since 6.16, for OpenVPN 2.7 and newer, layer 3 and AEAD ciphers only) the data moves into the kernel and the program “acts purely as a control plane” [[O2]](docs/sources.md#o2) |
| **Carries** | IP packets | IP packets [[W1]](docs/sources.md#w1) | IP packets (`tun`) or Ethernet frames (`tap`) [[O1]](docs/sources.md#o1) |
| **Hands out addresses and DNS servers** | Built in [[S4]](docs/sources.md#s4) | Not its job [[W1]](docs/sources.md#w1) | Built in [[O1]](docs/sources.md#o1) |
| **Already in the system** | Windows and Apple's systems bring their own IKEv2 client, which strongSwan serves [[C6]](docs/sources.md#c6) [[C7]](docs/sources.md#c7) [[S6]](docs/sources.md#s6) [[S7]](docs/sources.md#s7). For Android it has its own app [[S8]](docs/sources.md#s8) | In the Linux kernel [[W6]](docs/sources.md#w6). An app or a program everywhere else | A program or an app you install |
| **Runs on** | Linux, and “ported to Android, FreeBSD, macOS, iOS and Windows” [[S1]](docs/sources.md#s1) | Linux, and “Windows, macOS, BSD, iOS, Android” [[W1]](docs/sources.md#w1) | Tested for every change on Windows, Linux, FreeBSD and macOS [[O4]](docs/sources.md#o4) |
| **Its own code, in lines of C** [[M3]](docs/sources.md#measured) | 383,213 in its two libraries with every plugin, and the kernel's IPsec code on top (`net/xfrm`: 24,046) | 6,174 for the Linux module | 126,278, and 7,547 more for the kernel module if you use it |
| **In the lab: settings to write** [[M1]](docs/sources.md#measured) | 26 | 10 | 18 |
| **In the lab: packets until the first answer** | 6 | 4 | 11 |
| **In the lab: an 84-byte ping on the wire** | 140 bytes | 156 bytes | 136 bytes |

More on each, with the lab's settings explained line by line: [strongSwan](docs/strongswan.md), [WireGuard](docs/wireguard.md), [OpenVPN](docs/openvpn.md).

<br>

## `> the_lab`

The lab builds two offices and a made-up internet out of Linux network namespaces, on one machine. It joins the offices with each VPN in turn, from the settings in [`lab/site-to-site/`](lab/site-to-site), has a PC in office A ping a PC in office B, and listens on the internet in between.

```bash
git clone https://github.com/Ringmast4r/vpn-comparison.git
cd vpn-comparison
sudo apt install --no-install-recommends iproute2 iputils-ping openssl tcpdump iperf3 \
                 wireguard-tools openvpn charon-systemd strongswan-swanctl libstrongswan-standard-plugins
sudo ./lab/lab.sh
```

That is the package list it was run with, on Ubuntu 24.04.

| Command | What it does |
|:--|:--|
| `sudo ./lab/lab.sh` | All three, one after the other. About 15 seconds |
| `sudo ./lab/lab.sh wireguard` | Only one: `wireguard`, `strongswan` or `openvpn` |
| `sudo ./lab/lab.sh --speed` | Also 5 seconds of `iperf3` through each tunnel, and once with no encryption |
| `sudo ./lab/lab.sh --keep openvpn` | Leaves that tunnel standing and tells you how to look around in it |
| `sudo ./lab/lab.sh down` | Removes what `--keep` or a stopped run left behind |

It ends with status 0 only if every tunnel carried the pings and the internet could read none of them, so it works as a test as well.

**What the numbers mean**

| Line | How it is counted | WireGuard | strongSwan | OpenVPN |
|:--|:--|:--|:--|:--|
| **settings you write** | Lines that set something, in both offices' files. Comments, section names and brackets are not counted | 10 | 26 | 18 |
| **packets until the first answer** | Every packet between the offices from the start of the tunnel until pc-a has its first answer from pc-b. Two of them are that ping and its answer | 4 | 6 | 11 |
| **an 84-byte ping on the wire** | The size of the IP packet the internet sees when the offices send an 84-byte ping through the tunnel | 156 bytes | 140 bytes | 136 bytes |

- The six strongSwan packets are two on UDP 500, two on UDP 4500 and two ESP. Nothing in the lab does address translation: strongSwan moves to port 4500 anyway, and its documentation says this “happens even if no NAT situation exists” [[S3]](docs/sources.md#s3).
- WireGuard's packet is the largest. Part of that is padding: it fills each packet up to a multiple of 16 bytes [[W2]](docs/sources.md#w2), which makes 96 out of 84 before anything is added.
- Each was left at what it chooses by itself. That gave ChaCha20-Poly1305 for WireGuard, AES-GCM with 128-bit keys for strongSwan's traffic and AES-256-GCM for OpenVPN's.

**What the lab is not**

- **Not the newest versions.** It runs what Ubuntu 24.04 installs: strongSwan 5.9.13, OpenVPN 2.6.19 and wireguard-tools 1.0.20210914, on Linux 6.18 inside WSL 2. The tables above describe the newest releases. So the lab's strongSwan has no ML-KEM yet, and its OpenVPN ran without the kernel module: the log says `Kernel support for ovpn-dco missing`.
- **Only one job.** It joins two networks. Remote access for single users was not run, and the lab has no address translation and no IPv6.
- **Only one place.** It ran in WSL 2, where AppArmor is off. A normal Ubuntu has it on, with rules for strongSwan's programs and for tcpdump. We read those rules and found nothing that should stop the lab, but it has not been run there. If a tunnel fails on such a machine, look for `apparmor="DENIED"` in `sudo dmesg` first.
- **Not a speed test you can carry over.** See below.

**Speed**

`--speed` pushes TCP through each tunnel for 5 seconds with `iperf3`. On our PC, with everything in one virtual machine and no network card involved:

| | No encryption | WireGuard | strongSwan | OpenVPN |
|:--|--:|--:|--:|--:|
| First run | 7,835 Mbit/s | 260 Mbit/s | 405 Mbit/s | 206 Mbit/s |
| Second run, 15 minutes later | 14,104 Mbit/s | 333 Mbit/s | 747 Mbit/s | 333 Mbit/s |

Do not rank the three by this. The two runs differ by up to 1.8 times, so on this PC the test says more about the PC than about the VPNs: it was busy with other work, everything ran in one virtual machine, each run lasted 5 seconds, and OpenVPN had no kernel module. We did not look into why the order came out as it did. Run it on the machine you care about. WireGuard's own page calls its published figures “old, crusty, and not super well conducted” [[W4]](docs/sources.md#w4), and the pages we read from the other two projects give no figures.

<br>

## `> architecture`

```mermaid
%%{init: {"theme": "dark", "themeVariables": {"primaryColor": "#101820", "primaryBorderColor": "#52B1E0", "lineColor": "#52B1E0", "clusterBkg": "#0b0f14", "clusterBorder": "#3a4a58"}}}%%
flowchart LR
    subgraph OA["Office A"]
        PA["pc-a<br/>10.1.0.10"] --- GA["office-a<br/>10.1.0.1 and 192.0.2.1"]
    end
    subgraph NET["Made-up internet"]
        R["internet<br/>knows the two public networks,<br/>nothing inside the offices.<br/>tcpdump listens here"]
    end
    subgraph OB["Office B"]
        GB["office-b<br/>198.51.100.1 and 10.2.0.1"] --- PB["pc-b<br/>10.2.0.10"]
    end
    GA == "WireGuard: UDP 51820<br/>strongSwan: UDP 500, UDP 4500, ESP<br/>OpenVPN: UDP 1194" ==> R
    R ==> GB
```

1. Five network namespaces stand for five machines: a PC and a gateway in each office, and one router that plays the internet. Pairs of virtual Ethernet devices are the cables.
2. The internet router knows `192.0.2.0/24` and `198.51.100.0/24` and nothing else. A packet for `10.2.0.10` that reaches it has nowhere to go. That is the first thing the lab shows: with no tunnel the ping fails, and the internet can read who wanted to talk to whom.
3. For each VPN the lab copies the two settings files into a folder under `/tmp`, fills in keys it has just made, and starts the VPN in both gateways. WireGuard is two kernel devices. strongSwan is one daemon in each gateway, each with its own `/etc/swanctl` and its own control socket. OpenVPN is one process in each gateway.
4. `tcpdump` writes down every packet on the internet's side of office A's line. The lab reads that file to count the packets, to measure their size, and to check that none of them shows an address from inside an office.
5. Then it stops the VPN and goes on to the next. At the end the namespaces, the processes and the folder are removed. Nothing is kept.

<br>

## `> tech_stack --full`

| Layer | What | Version here | What it does |
|:--|:--|:--|:--|
| The three | [WireGuard](https://www.wireguard.com/) | wireguard-tools 1.0.20210914, module of Linux 6.18 | Tunnel 1. `wg-quick` reads the settings, the kernel encrypts |
| | [strongSwan](https://strongswan.org/) | 5.9.13 (`charon-systemd`, `swanctl`) | Tunnel 2. The daemon does IKEv2, the kernel does ESP |
| | [OpenVPN](https://openvpn.net/community/) | 2.6.19 with OpenSSL 3.0.13 | Tunnel 3. One process for each office, a `tun` device |
| The world | Linux network namespaces, `veth` pairs | Linux 6.18.58 (WSL 2), iproute2 6.1.0 | Five machines and four cables on one machine |
| The script | Bash | 5.2.21 | [`lab/lab.sh`](lab/lab.sh): builds the world, runs each tunnel, measures, cleans up |
| Listening | tcpdump, libpcap | 4.99.4, 1.10.4 | Writes down what the internet sees |
| Keys | `wg genkey`, `openssl rand`, `openssl req -x509` | OpenSSL 3.0.13 | New keys, a new shared secret and new certificates on every run |
| Speed, if asked | iperf3 | 3.16 | 5 seconds of TCP from pc-a to pc-b |
| Sources | Python, standard library only | 3.8 or newer | [`tools/check_sources.py`](tools/check_sources.py) reads every page in `docs/sources.md` and looks for each quoted sentence |
| Pictures | [three.js](https://threejs.org/) r180, [Playwright](https://playwright.dev/python/) 1.60, Pillow 13, NumPy 2.4 | Python 3.13 | [`tools/readme/`](tools/readme): the moving picture, the tiles and the film of the lab, all drawn offline from files in this repository |

**Files worth opening**

| File | What is in it |
|:--|:--|
| [`lab/lab.sh`](lab/lab.sh) | The whole lab, in one script with comments |
| [`lab/site-to-site/`](lab/site-to-site) | Two settings files for each VPN, one for each office, with a comment on every line that needs one |
| [`docs/lab-run.txt`](docs/lab-run.txt) | What a run prints |
| [`docs/sources.md`](docs/sources.md) | Every page we lean on, with the sentences in their own words, and how the numbers were measured |
| [`tools/readme/record_lab.sh`](tools/readme/record_lab.sh) | Records a run, with the time of every line, for the pictures |

**How it is checked.** There is no build. `sudo ./lab/lab.sh` is the test for the lab: status 0 means three tunnels, every ping answered and no readable packet. `python3 tools/check_sources.py` is the test for the text: on December 8, 2026 it found all 87 quoted sentences on their 29 pages. The pictures are made with `record_lab.sh`, then `capture_demo.py`, `capture_tiles.py` and `render_hero.py` in `tools/readme/`. Nothing is stored anywhere: the lab keeps its files in a folder under `/tmp` and deletes it.

<br>

## `> good_to_know`

- **This is a guide, not a ruling.** It was read and run on December 8, 2026. The projects move: run `tools/check_sources.py` to see what has changed since.
- **Where we did not look, we say so.** No remote-access setup was run, no address translation, no IPv6, nothing on Windows or on a phone. What the tables say about those comes from the linked pages, not from the lab.
- **Installing the packages also switches on two services,** `strongswan` and `openvpn`, with nothing configured in them. The lab needs neither and touches neither: `sudo systemctl disable --now strongswan openvpn` turns them off.
- **Licences.** The scripts and settings are under the [MIT licence](LICENSE). The pictures are not: see [`docs/media/LICENSE.txt`](docs/media/LICENSE.txt). The sentences in quotation marks belong to their authors and are quoted to say where a claim comes from.
- **Names.** “WireGuard” and the “WireGuard” logo are registered trademarks of Jason A. Donenfeld. “OpenVPN” is a trademark of OpenVPN Inc. This guide is not from any of the three projects and none of them has looked at it.

<br>

## `> related_projects`

| | |
|:--|:--|
| [**Dragonwilds // Home Server**](https://github.com/Ringmast4r/dragonwilds-home-server) | A game server at home behind a front door somewhere else: WireGuard doing one of the jobs from the table above, for real |

<p align="center"><img src="docs/media/foot.webp" width="100%" alt="VPN // Comparison · Ringmast4r · read the source, run the lab"></p>
