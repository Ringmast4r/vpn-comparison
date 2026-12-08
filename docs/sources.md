# Sources

What this repository says about the three projects comes from the projects' own pages, and what it says about who uses which comes from the pages of the companies named. Each row below is one page, with the sentences we lean on in their own words. All of them were read on December 8, 2026.

`python3 tools/check_sources.py` reads every page again and tells you whether each quoted sentence is still on it. Run it before you trust an old copy of this guide.

Numbers that are not quotes (settings, packets, bytes, lines of code) were measured, not copied. The [lab](../lab/lab.sh) measures the first three on every run, and [the last table](#measured) says how the code was counted.

## WireGuard

| | Page | Their words |
|:--|:--|:--|
| <a name="w1"></a>**W1** | [WireGuard, home page](https://www.wireguard.com/) | “WireGuard securely encapsulates IP packets over UDP.” · “Initially released for the Linux kernel” · “it is now cross-platform (Windows, macOS, BSD, iOS, Android)” · “It intends to be considerably more performant than OpenVPN.” · “Thus, there is full IP roaming on both ends.” · “All issues of key distribution and pushed configurations are out of scope of WireGuard” · “WireGuard aims to be as easy to configure and deploy as SSH.” · “"WireGuard" and the "WireGuard" logo are registered trademarks of Jason A. Donenfeld.” · “The server configuration doesn't have any initial endpoints of its peers (the clients).” |
| <a name="w2"></a>**W2** | [WireGuard, Protocol & Cryptography](https://www.wireguard.com/protocol/) | “All packets are sent over UDP.” · “WireGuard uses the Noise_IK handshake from Noise” · “ChaCha20 for symmetric encryption, authenticated with Poly1305, using RFC7539's AEAD construction” · “Curve25519 for ECDH” · “WireGuard also supports an optional pre-shared key that is mixed into the public key cryptography.” · “Noise_IKpsk2_25519_ChaChaPoly_BLAKE2s” · “zero padding in order to make the length a multiple of 16” |
| <a name="w3"></a>**W3** | [WireGuard, Known Limitations](https://www.wireguard.com/known-limitations/) | “WireGuard explicitly does not support tunneling over TCP” · “WireGuard does not focus on obfuscation.” · “WireGuard is not, by default, post-quantum secure.” · “However, the pre-shared key parameter can be used to add a layer of post-quantum secrecy.” |
| <a name="w4"></a>**W4** | [WireGuard, Performance](https://www.wireguard.com/performance/) | “These benchmarks are old, crusty, and not super well conducted.” |
| <a name="w5"></a>**W5** | [WireGuard, Quick Start](https://www.wireguard.com/quickstart/) | “wg set wg0 listen-port 51820” · “If you don't need this feature, don't enable it.” (about `PersistentKeepalive`) |
| <a name="w6"></a>**W6** | [WireGuard, Installation](https://www.wireguard.com/install/) | “Users of kernels < 5.6 may also choose wireguard-lts or wireguard-dkms” |

## strongSwan

| | Page | Their words |
|:--|:--|:--|
| <a name="s1"></a>**S1** | [strongSwan, home page](https://strongswan.org/) | “strongSwan is a comprehensive implementation of the Internet Key Exchange (IKE) protocols” · “Implements the IKEv2 (RFC 7296) key exchange protocol (IKEv1 is also supported)” · “Has been ported to Android, FreeBSD, macOS, iOS and Windows” · “Support for multiple classic and post-quantum key exchanges (RFC 9370), including ML-KEM (FIPS 203)” · “Dynamic IP address and interface update with MOBIKE (RFC 4555)” |
| <a name="s2"></a>**S2** | [strongSwan docs, Introduction to strongSwan](https://docs.strongswan.org/docs/latest/howtos/introduction.html) | “relegated to the network and IPsec stack of the operating system kernel” · “this method is not recommended for large scale deployments” (about pre-shared keys) · “The actual authentication of users may be delegated to a RADIUS server” · “To securely store private keys, smartcards may be used via the pkcs11 plugin” · “strongSwan is configured via the powerful vici control interface and the swanctl command line tool” · “they are no longer built by default” (the older `ipsec.conf` and `ipsec` command) |
| <a name="s3"></a>**S3** | [strongSwan docs, NAT Traversal](https://docs.strongswan.org/docs/latest/features/natTraversal.html) | “the ESP protocol with IP protocol number 50 doesn't have any ports” · “The well-known NAT Traversal UDP port 4500 is shared with the IKE protocol when a NAT situation is detected” · “due to the MOBIKE protocol, which happens even if no NAT situation exists” (the move to UDP port 4500) |
| <a name="s4"></a>**S4** | [strongSwan docs, swanctl.conf](https://docs.strongswan.org/docs/latest/swanctl/swanctlConf.html) | “IKEv2 always floats to UDP port 4500 starting from the second exchange” · “provides connections, secrets and IP address pools” · “The attribute type may be one of dns, nbns, dhcp, netmask, server, subnet, p_cscf, split_include and split_exclude” (what a pool can hand out besides the address) |
| <a name="s5"></a>**S5** | [strongSwan docs, IETF standards](https://docs.strongswan.org/docs/latest/features/ietf.html) | “TCP Encapsulation of IKE and IPsec Packets” (RFC 9329, marked `x`) · “x = not supported” |
| <a name="s6"></a>**S6** | [strongSwan docs, Windows clients](https://docs.strongswan.org/docs/latest/interop/windowsClients.html) | “the Windows clients authenticate themselves using the EAP-MSCHAPv2 protocol” |
| <a name="s7"></a>**S7** | [strongSwan docs, iOS and macOS](https://docs.strongswan.org/docs/latest/interop/ios.html) | “IKEv2 is supported by three different methods” |
| <a name="s8"></a>**S8** | [strongSwan docs, Android VPN client](https://docs.strongswan.org/docs/latest/os/androidVpnClient.html) | “PSK authentication is not supported” |
| <a name="s9"></a>**S9** | [strongSwan docs, Quickstart](https://docs.strongswan.org/docs/latest/config/quickstart.html) | “start_action = trap” |
| <a name="s10"></a>**S10** | [strongSwan 6.2.0, NEWS](https://github.com/strongswan/strongswan/blob/6.2.0/NEWS) | “ML-KEM is provided by the botan, wolfssl, openssl (only via AWS-LC) and the” (under 6.0.0) · “IKEv1 is now disabled by default. Support will be removed in a future release.” (under 6.1.0) |
| <a name="s11"></a>**S11** | [strongSwan docs, Algorithm proposals](https://docs.strongswan.org/docs/latest/config/proposals.html) | “x25519-ke1_mlkem768 adds ML-KEM-768 as additional key exchange method” |

## OpenVPN

| | Page | Their words |
|:--|:--|:--|
| <a name="o1"></a>**O1** | [OpenVPN 2.7, reference manual](https://openvpn.net/community-docs/community-articles/openvpn-2-7-manual.html) | “The default protocol is udp when --proto is not specified.” · “The current default of 1194 represents the official IANA port number assignment for OpenVPN” · “OpenVPN is designed to operate optimally over UDP” · “TLS mode works by establishing control and data channels which are multiplexed over a single TCP/UDP port.” · “tun devices encapsulate IPv4 or IPv6 (OSI Layer 3)” · “tap devices encapsulate Ethernet 802.3 (OSI Layer 2).” · “In 2.6 and later the default is changed to AES-256-GCM:AES-128-GCM:CHACHA20-POLY1305 when Chacha20-Poly1305 is available.” · “Specify a SHA256 fingerprint or list of SHA256 fingerprints to verify the peer certificate against.” · “Encrypt and authenticate all control channel packets with the key from keyfile.” · “OpenVPN can be extended by loading external plug-in modules at runtime.” · “Push a config file option back to the client for remote execution.” · “Authenticate with server using username/password.” · “Allow remote peer to change its IP address and/or port number, such as due to DHCP” (about `float`) · “OpenVPN is an open source VPN daemon by James Yonan.” · “TCP will usually be somewhat less efficient and less robust when used over unreliable or congested networks” · “makes it harder to identify OpenVPN traffic as such” (about `tls-crypt`) · “provides "poor-man's" post-quantum security, against attackers who will never know the pre-shared key (i.e. no forward secrecy).” |
| <a name="o2"></a>**O2** | [OpenVPN 2.7.10, README.dco.md](https://github.com/OpenVPN/openvpn/blob/v2.7.10/README.dco.md) | “the data packets are directly processed and forwarded in kernel space” · “The userspace openvpn program acts purely as a control plane application.” · “The new DCO linux kernel module (namely `ovpn`) has been merged upstream as of linux-6.16.” · “NOTE: the new `ovpn` Linux kernel module is compatible only with OpenVPN 2.7 and greater.” · “Layer 3 (dev tun) only;” · “only the following AEAD ciphers are currently supported: Chacha20-Poly1305 and AES-GCM-128/192/256;” |
| <a name="o3"></a>**O3** | [OpenVPN 2.7.10, COPYING](https://github.com/OpenVPN/openvpn/blob/v2.7.10/COPYING) | “OpenVPN is distributed under the GPL license version 2.” |
| <a name="o4"></a>**O4** | [OpenVPN 2.7.10, PORTS](https://github.com/OpenVPN/openvpn/blob/v2.7.10/PORTS) | “Tier 1 platforms - actively tested for every source commit, across multiple operating system versions” (Windows, Linux, FreeBSD, macOS) |

## Who speaks what

| | Page | Their words |
|:--|:--|:--|
| <a name="c1"></a>**C1** | [AWS, What is AWS Site-to-Site VPN?](https://docs.aws.amazon.com/vpn/latest/s2svpn/VPC_VPN.html) | “Site-to-Site VPN supports Internet Protocol security (IPsec) VPN connections.” |
| <a name="c2"></a>**C2** | [AWS, Site-to-Site VPN tunnel authentication options](https://docs.aws.amazon.com/vpn/latest/s2svpn/vpn-tunnel-authentication-options.html) | “A pre-shared key (PSK) is the default authentication option for Site-to-Site VPN tunnels.” |
| <a name="c3"></a>**C3** | [Microsoft, What is Azure VPN Gateway?](https://learn.microsoft.com/en-us/azure/vpn-gateway/vpn-gateway-about-vpngateways) | “A cross-premises IPsec/IKE VPN tunnel connection between the VPN gateway and an on-premises VPN device.” · “VPN over OpenVPN, IKEv2, or SSTP.” (point-to-site) |
| <a name="c4"></a>**C4** | [Microsoft, About Azure point-to-site VPN](https://learn.microsoft.com/en-us/azure/vpn-gateway/point-to-site-about) | “A TLS VPN solution can penetrate firewalls, since most firewalls open TCP port 443 outbound, which TLS uses.” |
| <a name="c5"></a>**C5** | [Google Cloud, Cloud VPN overview](https://cloud.google.com/network-connectivity/docs/vpn/concepts/overview) | “through an IPsec VPN connection” · “to pass ESP (IPsec) protocol and IKE (UDP 500 and UDP 4500) traffic to it” |
| <a name="c6"></a>**C6** | [Microsoft, VPN connection types (Windows)](https://learn.microsoft.com/en-us/windows/security/operating-system-security/network-security/vpn/vpn-connection-type) | “Built-in VPN client” · “Internet Key Exchange version 2 (IKEv2)” |
| <a name="c7"></a>**C7** | [Apple, VPN overview for Apple device deployment](https://support.apple.com/guide/deployment/vpn-overview-depae3d361d0/web) | “support the following protocols and authentication methods” · “the built-in IKEv2 VPN client” |
| <a name="c8"></a>**C8** | [NIST SP 800-77 Rev. 1](https://csrc.nist.gov/pubs/sp/800/77/r1/final) | “Guide to IPsec VPNs” |

<a name="measured"></a>
## Measured, not quoted

| | What | How |
|:--|:--|:--|
| **M1** | Settings to write, packets until the first answer, bytes on the wire | [`lab/lab.sh`](../lab/lab.sh) counts them on every run. The run this guide shows is [`docs/lab-run.txt`](lab-run.txt) |
| **M2** | Newest releases: strongSwan 6.2.0 (December 7, 2026), OpenVPN 2.7.10 (December 2, 2026), wireguard-tools v1.0.20260223 | GitHub's list of releases and tags for [strongswan/strongswan](https://github.com/strongswan/strongswan/releases), [OpenVPN/openvpn](https://github.com/OpenVPN/openvpn/releases) and [WireGuard/wireguard-tools](https://github.com/WireGuard/wireguard-tools/tags), read on December 8, 2026 |
| **M3** | Lines of C | Every line, comments and blank lines too, of the `.c` and `.h` files, tests left out. Linux v7.3: `drivers/net/wireguard` 6,174, `drivers/net/ovpn` 7,547, `net/xfrm` 24,046. OpenVPN v2.7.10: `src/openvpn` 126,278. strongSwan 6.2.0: `src/libcharon` 201,472 and `src/libstrongswan` 181,741, with every plugin; all of `src` 546,458. Crypto libraries from outside, such as OpenSSL, are not counted, and neither is the kernel's own crypto code that WireGuard and IPsec use |
| **M4** | Licences | strongSwan: its [`LICENSE`](https://github.com/strongswan/strongswan/blob/6.2.0/LICENSE) file (GPL version 2 or later). OpenVPN: O3. WireGuard: the licence GitHub shows for [wireguard-tools](https://github.com/WireGuard/wireguard-tools) (GPL-2.0), and for [wireguard-go](https://github.com/WireGuard/wireguard-go) and [wireguard-windows](https://github.com/WireGuard/wireguard-windows) (MIT) |
