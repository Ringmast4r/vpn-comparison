# WireGuard

**In one line:** the smallest of the three. Two key pairs, ten settings, one UDP port.

The letters in brackets lead to the sentence each claim rests on, in [sources.md](sources.md).

## What it is

WireGuard is a VPN protocol and the programs that speak it. It “securely encapsulates IP packets over UDP” [[W1]](sources.md#w1). “Initially released for the Linux kernel” [[W1]](sources.md#w1), it is part of that kernel today [[W6]](sources.md#w6), so on Linux a WireGuard tunnel is a network device like any other.

There is nothing to choose in it. It has one set of algorithms, and the whole of it has one name: `Noise_IKpsk2_25519_ChaChaPoly_BLAKE2s` [[W2]](sources.md#w2). It has one way to prove who you are: each side has a key pair and is told the other side's public key. The project says it “aims to be as easy to configure and deploy as SSH” [[W1]](sources.md#w1).

What it leaves out, it leaves out on purpose: “All issues of key distribution and pushed configurations are out of scope of WireGuard” [[W1]](sources.md#w1).

## What the lab saw

| | |
|:--|:--|
| **Settings to write** | 10, five in each office |
| **Packets until the first answer** | 4. Two are the handshake (148 and 92 bytes of UDP in our capture), two are the ping and its answer |
| **An 84-byte ping on the wire** | 156 bytes |
| **What the internet saw** | `192.0.2.1.51820 > 198.51.100.1.51820: UDP, length 128` |

- **Bringing the tunnel up sent nothing.** The capture was already running when `wg-quick up` ran in both offices, and it stayed empty. The handshake went out when pc-a sent its first ping.
- **Its packets were the largest of the three.** Part of that is padding: WireGuard fills every packet with “zero padding in order to make the length a multiple of 16” [[W2]](sources.md#w2).
- **`wg show` never prints the private key.** It prints `(hidden)`.

## The settings, line by line

[`lab/site-to-site/wireguard/office-a.conf`](../lab/site-to-site/wireguard/office-a.conf), read by `wg-quick`:

| Line | What it says |
|:--|:--|
| `PrivateKey = ...` | This office's own key, made with `wg genkey`. It never leaves the machine |
| `ListenPort = 51820` | The UDP port this office listens on. The number is yours to choose; the project's examples use this one [[W5]](sources.md#w5) |
| `[Peer]` | Everything under it is about the other office |
| `PublicKey = ...` | The other office's public key, made from its private key with `wg pubkey`. This line is the whole sign-in |
| `Endpoint = 198.51.100.1:51820` | Where to find the other office. Only the side that dials needs it: “The server configuration doesn't have any initial endpoints of its peers (the clients).” [[W1]](sources.md#w1) |
| `AllowedIPs = 10.2.0.0/24` | Two things at once: what is sent into this tunnel, and all that is accepted out of it |

`wg-quick` adds a route for every network in `AllowedIPs`. The lab's files have no `Address` line because the tunnel only passes packets on between the two office networks.

## Pick it when

- Both ends are yours, and you want the least to write and the least to get wrong.
- The machines run Linux, where it is already in the kernel [[W6]](sources.md#w6).
- Devices move between networks: “there is full IP roaming on both ends” [[W1]](sources.md#w1).
- You need one outgoing connection from behind a home router. If one side sits behind address translation and must stay reachable, there is a setting for it, `PersistentKeepalive`, with the project's own advice: “If you don't need this feature, don't enable it.” [[W5]](sources.md#w5)

## Think twice when

- **The network you connect from blocks UDP.** “WireGuard explicitly does not support tunneling over TCP” [[W3]](sources.md#w3).
- **People should sign in with a name and a password, or get an address handed out.** That is “out of scope” [[W1]](sources.md#w1). Every peer is a key and a line in a file, unless you put a tool on top.
- **A rulebook asks for AES or wants the algorithms to be a choice.** There is one set, and AES is not in it [[W2]](sources.md#w2).
- **You must hide that you use a VPN.** “WireGuard does not focus on obfuscation.” [[W3]](sources.md#w3)
- **The key exchange must hold against quantum computers.** “WireGuard is not, by default, post-quantum secure.” Its optional pre-shared key “can be used to add a layer of post-quantum secrecy” [[W3]](sources.md#w3).

## Speed

The project says it “intends to be considerably more performant than OpenVPN” [[W1]](sources.md#w1). Its own page of figures calls them “old, crusty, and not super well conducted” [[W4]](sources.md#w4). Measure on your own machine: `sudo ./lab/lab.sh --speed`.
