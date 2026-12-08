# OpenVPN

**In one line:** the one that can use TCP, and the one that can carry Ethernet.

The letters in brackets lead to the sentence each claim rests on, in [sources.md](sources.md).

## What it is

“OpenVPN is an open source VPN daemon by James Yonan.” [[O1]](sources.md#o1) It is a program with a protocol of its own, built on TLS, the encryption of the web: “TLS mode works by establishing control and data channels which are multiplexed over a single TCP/UDP port.” [[O1]](sources.md#o1)

It has more switches than the other two, and two of them nobody else has:

- **It can run over TCP.** UDP is the default (“The default protocol is udp when --proto is not specified.”), on port 1194, “the official IANA port number assignment for OpenVPN” [[O1]](sources.md#o1). But one line moves it to TCP and to any port, 443 included.
- **It can carry Ethernet.** “tun devices encapsulate IPv4 or IPv6 (OSI Layer 3)”, “tap devices encapsulate Ethernet 802.3 (OSI Layer 2).” [[O1]](sources.md#o1)

## What the lab saw

| | |
|:--|:--|
| **Settings to write** | 18, nine in each office |
| **Packets until the first answer** | 11. Nine set the tunnel up, two are the ping and its answer |
| **An 84-byte ping on the wire** | 136 bytes, the smallest of the three |
| **What the internet saw** | `192.0.2.1.1194 > 198.51.100.1.1194: UDP, length 108` |

- **No certificate authority.** Each office made its own certificate with one `openssl` command and was given the other one's fingerprint. The manual: “Specify a SHA256 fingerprint or list of SHA256 fingerprints to verify the peer certificate against.” [[O1]](sources.md#o1)
- **The handshake was TLS 1.3.** The log of one run: `Control Channel: TLSv1.3, cipher TLSv1.3 TLS_AES_256_GCM_SHA384`.
- **The traffic was encrypted with AES-256-GCM,** the first of the defaults: “AES-256-GCM:AES-128-GCM:CHACHA20-POLY1305” since 2.6 [[O1]](sources.md#o1).
- **The encryption ran in the program, not in the kernel.** The log says `Kernel support for ovpn-dco missing, disabling data channel offload.` See *Think twice* below.

## The settings, line by line

[`lab/site-to-site/openvpn/office-a.conf`](../lab/site-to-site/openvpn/office-a.conf), the office that waits:

| Line | What it says |
|:--|:--|
| `dev tun` | A routed tunnel, layer 3 |
| `tls-server` | For the TLS handshake this office is the server. The other office has `tls-client` and a `remote` line that says where to dial |
| `dh none` | No classic Diffie-Hellman parameters: elliptic curves only |
| `cert`, `key` | This office's own certificate and key |
| `peer-fingerprint ...` | The SHA-256 fingerprint of the other office's certificate. This line stands in for the certificate authority |
| `ifconfig 10.9.0.1 10.9.0.2` | The two ends of the tunnel itself: ours, theirs |
| `route 10.2.0.0 255.255.255.0` | The other office's network goes into the tunnel |
| `keepalive 10 60` | Ping after 10 seconds of silence, start over after 60 |

This is the smallest form, two fixed ends. For many clients OpenVPN has a server mode that gives each one an address and sends it routes and DNS (“Push a config file option back to the client for remote execution.”), and it can ask for a login (“Authenticate with server using username/password.”) [[O1]](sources.md#o1). The lab did not run that.

## Pick it when

- **The network you connect from only lets web traffic out.** Microsoft's reason for offering OpenVPN in Azure: “A TLS VPN solution can penetrate firewalls, since most firewalls open TCP port 443 outbound, which TLS uses.” [[C4]](sources.md#c4) Neither of the other two can use TCP [[W3]](sources.md#w3) [[S5]](sources.md#s5).
- **Two networks must look like one Ethernet.** Only the `tap` device does that [[O1]](sources.md#o1).
- **Clients need addresses, routes, DNS and a login, and you want it in one program** [[O1]](sources.md#o1).
- **You want to bend it.** “OpenVPN can be extended by loading external plug-in modules at runtime.” [[O1]](sources.md#o1)
- **The other end offers it.** Azure's point-to-site connection is a “VPN over OpenVPN, IKEv2, or SSTP.” [[C3]](sources.md#c3)

## Think twice when

- **Speed matters and you would run it over TCP.** “OpenVPN is designed to operate optimally over UDP”, and “TCP will usually be somewhat less efficient and less robust when used over unreliable or congested networks” [[O1]](sources.md#o1).
- **Speed matters and your kernel has no `ovpn` module.** Without it every packet goes through the `openvpn` program. With it “the data packets are directly processed and forwarded in kernel space” and the program “acts purely as a control plane application”. That needs Linux 6.16 or a backport (“merged upstream as of linux-6.16”), OpenVPN 2.7 (“compatible only with OpenVPN 2.7 and greater”), and it has limits: “Layer 3 (dev tun) only”, and only AEAD ciphers [[O2]](sources.md#o2).
- **You want little code to trust.** 126,278 lines of C in `src/openvpn`, and a TLS library under it [[M3]](sources.md#measured).
- **You count on port 443 to hide it.** A port is not a disguise. The manual's own words for what its `tls-crypt` option adds are modest: it “makes it harder to identify OpenVPN traffic as such” [[O1]](sources.md#o1).
- **The key exchange must hold against quantum computers.** The manual offers a shared key around the handshake, `tls-crypt`, as “"poor-man's" post-quantum security”, and names the price: “no forward secrecy” [[O1]](sources.md#o1).
