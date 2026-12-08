# strongSwan (IPsec, IKEv2)

**In one line:** the one the other end already speaks.

The letters in brackets lead to the sentence each claim rests on, in [sources.md](sources.md).

## What it is

IPsec is the internet's own standard for encrypting IP packets, and IKE is the protocol two sides use to agree on the keys for it. strongSwan is “a comprehensive implementation of the Internet Key Exchange (IKE) protocols” [[S1]](sources.md#s1). It does the key exchange and then steps aside: the traffic itself is “relegated to the network and IPsec stack of the operating system kernel” [[S2]](sources.md#s2).

That is why it matters. You rarely pick IPsec because you like it. You pick it because the cloud, the firewall or the phone on the other end speaks it.

Two things changed in the last years and old guides still get them wrong:

- **IKEv1 is on the way out.** “IKEv1 is now disabled by default. Support will be removed in a future release.” (6.1.0) [[S10]](sources.md#s10)
- **The settings moved.** strongSwan “is configured via the powerful vici control interface and the swanctl command line tool”, in `swanctl.conf`. The older `ipsec.conf` and `ipsec` command still exist, but “they are no longer built by default” [[S2]](sources.md#s2).

## What the lab saw

| | |
|:--|:--|
| **Settings to write** | 26, thirteen in each office |
| **Packets until the first answer** | 6. Two on UDP 500, two on UDP 4500, then the ping and its answer as ESP |
| **An 84-byte ping on the wire** | 140 bytes |
| **What the internet saw** | `192.0.2.1 > 198.51.100.1: ESP(spi=0xc655b203,seq=0x2), length 120` |

- **Four packets set the whole thing up.** `swanctl --initiate` printed them as it went: an `IKE_SA_INIT` request and its answer, then an `IKE_AUTH` request and its answer.
- **It moved from port 500 to port 4500 although nothing in the lab translates addresses.** The documentation explains it: this is “due to the MOBIKE protocol, which happens even if no NAT situation exists” [[S3]](sources.md#s3) [[S4]](sources.md#s4).
- **The traffic is not UDP and not TCP.** “the ESP protocol with IP protocol number 50 doesn't have any ports” [[S3]](sources.md#s3). A firewall in between has to let three things through, and Google's guide for its own gateway says the same: “ESP (IPsec) protocol and IKE (UDP 500 and UDP 4500)” [[C5]](sources.md#c5).
- **Left alone, version 5.9.13 chose** `AES_CBC-128/HMAC_SHA2_256_128/PRF_HMAC_SHA2_256/ECP_256` for the key exchange and `AES_GCM_16-128` for the traffic. The settings `proposals` and `esp_proposals` say what you allow instead [[S11]](sources.md#s11).
- **Two daemons on one machine** need their own `/etc/swanctl` and their own control socket. The lab gives each one a private view of both. The comment in [`lab.sh`](../lab/lab.sh) says how.

## The settings, line by line

[`lab/site-to-site/strongswan/office-a.swanctl.conf`](../lab/site-to-site/strongswan/office-a.swanctl.conf), which is `/etc/swanctl/swanctl.conf` on a real gateway:

| Line | What it says |
|:--|:--|
| `connections { office-b { ...` | One connection, named by you |
| `version = 2` | IKEv2 only |
| `local_addrs`, `remote_addrs` | The public addresses of this office and of the other one |
| `local { auth = psk`, `id = office-a.example }` | How this office proves itself, and the name it gives |
| `remote { auth = psk`, `id = office-b.example }` | How the other office must prove itself, and the name it must give |
| `children { lan-to-lan { ...` | One tunnel inside the connection |
| `local_ts`, `remote_ts` | The networks at the two ends. Only traffic between these two is encrypted |
| `start_action = trap` | Build the tunnel when the first packet needs it. The project's own quick start does the same [[S9]](sources.md#s9) |
| `secrets { ike-office-b { id-a, id-b, secret } }` | The shared secret, and the two names it belongs to |

The lab uses a pre-shared key because that is what a cloud gateway asks for: at AWS it “is the default authentication option” [[C2]](sources.md#c2). strongSwan's own advice is that for pre-shared keys “this method is not recommended for large scale deployments” [[S2]](sources.md#s2). Certificates are the other way, and the quick start shows it [[S9]](sources.md#s9).

## Pick it when

- **The other end is a cloud gateway or a firewall you do not run.** AWS [[C1]](sources.md#c1), Azure [[C3]](sources.md#c3) and Google Cloud [[C5]](sources.md#c5) all say IPsec.
- **People should connect with what their device already has.** Windows has IKEv2 in its “Built-in VPN client” [[C6]](sources.md#c6), Apple's systems have “the built-in IKEv2 VPN client” [[C7]](sources.md#c7), and strongSwan documents how to serve both [[S6]](sources.md#s6) [[S7]](sources.md#s7).
- **Sign-in must go through what the company already has.** “The actual authentication of users may be delegated to a RADIUS server”, and “To securely store private keys, smartcards may be used via the pkcs11 plugin” [[S2]](sources.md#s2).
- **A rulebook names IPsec or names the algorithms.** NIST's guide to VPNs of this kind is the “Guide to IPsec VPNs” [[C8]](sources.md#c8), and the algorithms are yours to list [[S11]](sources.md#s11).
- **The key exchange must hold against quantum computers.** “Support for multiple classic and post-quantum key exchanges (RFC 9370), including ML-KEM (FIPS 203)” [[S1]](sources.md#s1), since 6.0.0 [[S10]](sources.md#s10). In a proposal it looks like this: “x25519-ke1_mlkem768 adds ML-KEM-768 as additional key exchange method” [[S11]](sources.md#s11).

## Think twice when

- **Both ends are yours and nothing forces IPsec.** It was the most to write in the lab, 26 settings against 10 and 18, and the two files must agree on the names, the secret and both networks.
- **A firewall on the way only lets web traffic out.** It needs UDP 500, UDP 4500 and ESP, and it cannot fall back to TCP: the standard for that, “TCP Encapsulation of IKE and IPsec Packets”, is marked “not supported” [[S5]](sources.md#s5).
- **You planned on pre-shared keys for phones.** The Android app says “PSK authentication is not supported” [[S8]](sources.md#s8).
- **Your system's package is old.** Ubuntu 24.04 installs 5.9.13. ML-KEM and the IKEv1 change above are in the 6 series.
