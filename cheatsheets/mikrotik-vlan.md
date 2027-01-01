# MikroTik VLAN network cheatsheet

Router: MikroTik hEX PoE, RouterOS 7.

## Target subnets & ports

| VLAN | Name | Subnet | Gateway | Addressing |
|---|---|---|---|---|
| — | base | 192.168.0.0/24 | — | reserved/unused |
| 10 | management | 192.168.10.0/24 | 192.168.10.1 | static .2–.99; DHCP .100–.200; .201–.254 free |
| 20 | servers | 192.168.20.0/24 | 192.168.20.1 | static only, no DHCP (server = .2) |
| 30 | users | 192.168.30.0/24 | 192.168.30.1 | DHCP .2–.250; .251–.254 free |
| 40 | guests | 192.168.40.0/24 | 192.168.40.1 | DHCP .10–.250, 1–2h lease |

| Port | Role | Config |
|---|---|---|
| ether1 | WAN → ISP router (`192.168.0.2/29`, gw `.0.1`) | not in bridge |
| ether2 | server (server) | pvid=20, untagged-only |
| ether3 | trunk → managed switch | pvid=1, tagged-only, tagged in VLAN 10/20/30/40 |
| ether4 | AP (PoE) | pvid=20, admit-all (untagged mgmt VLAN20 + tagged 30/40) |
| ether5 | desktop/test | pvid=10, untagged-only |

DNS: clients get **router VLAN IP only**; RouterOS forwards to the server's Unbound (`.20.2`) first, public fallback second.

## Core concepts

- **PVID** = VLAN for incoming *untagged* frames on a port. One per port, default 1.
- **Access port:** pvid=X + listed `untagged` in VLAN X + `frame-types=admit-only-untagged-and-priority-tagged`.
- **Trunk port:** `frame-types=admit-only-vlan-tagged`, listed `tagged` in every VLAN that crosses it.
- **Hybrid (AP):** `admit-all`, pvid=mgmt VLAN, `untagged` for mgmt + `tagged` for SSID VLANs.
- **`tagged=bridge`** is required in every VLAN row so the router's own `vlanX` interface/CPU sees that VLAN.
- **Independent learning (IVL):** switch FDB keyed by MAC+VLAN; keep enabled (`independent-learning=yes` / `svl=no`). SVL = MAC only, shared across VLANs.

## Build VLANs (order matters)

```rsc
# 1. VLAN interfaces (L3 gateways live on these, NOT on bridge)
/interface vlan add name=vlan10 vlan-id=10 interface=bridge
/interface vlan add name=vlan20 vlan-id=20 interface=bridge
/interface vlan add name=vlan30 vlan-id=30 interface=bridge
/interface vlan add name=vlan40 vlan-id=40 interface=bridge

# 2. Port roles
/interface bridge port set [find interface=ether2] pvid=20 frame-types=admit-only-untagged-and-priority-tagged
/interface bridge port set [find interface=ether3] pvid=1  frame-types=admit-only-vlan-tagged
/interface bridge port set [find interface=ether4] pvid=20 frame-types=admit-all
/interface bridge port set [find interface=ether5] pvid=10 frame-types=admit-only-untagged-and-priority-tagged

# 3. Bridge VLAN table
/interface bridge vlan set [find vlan-ids=10] tagged=bridge,ether3 untagged=ether5
/interface bridge vlan set [find vlan-ids=20] tagged=bridge,ether3 untagged=ether2,ether4
/interface bridge vlan set [find vlan-ids=30] tagged=bridge,ether3,ether4
/interface bridge vlan set [find vlan-ids=40] tagged=bridge,ether3,ether4

# 4. Gateway IPs (always include /24!)
/ip address add address=192.168.10.1/24 interface=vlan10
/ip address add address=192.168.20.1/24 interface=vlan20
/ip address add address=192.168.30.1/24 interface=vlan30
/ip address add address=192.168.40.1/24 interface=vlan40
```

If bridge VLAN rows already exist, check first: `/interface bridge vlan print detail`
(rows with no tagged/untagged members do nothing — use `set`, not `add`).

### Enable VLAN filtering (lockout-sensitive)

1. Plug PC into matching access port (e.g. desktop → `ether5`), set static `192.168.10.10/24`, no gateway.
2. `/interface bridge set bridge vlan-filtering=yes`
3. Reconnect at `http://192.168.10.1`.
4. Only after verifying: remove old flat addresses from bridge:
   ```rsc
   /ip address remove [find address="192.168.0.1/16"]
   /ip address remove [find address="192.168.88.1/24"]
   ```

## DHCP / DNS on router

```rsc
# VLAN10 (repeat pattern for vlan30/vlan40; NO DHCP on vlan20)
/ip pool add name=pool10 ranges=192.168.10.100-192.168.10.200
/ip dhcp-server add name=dhcp10 interface=vlan10 address-pool=pool10 lease-time=1d disabled=no
/ip dhcp-server network add address=192.168.10.0/24 gateway=192.168.10.1 dns-server=192.168.10.1 domain=internal.lan

# vlan30: pool .2-.250, lease 12h-1d
# vlan40: pool .10-.250, lease 1-2h
# delete old defconf DHCP server/network afterwards

/ip dns set allow-remote-requests=yes servers=192.168.20.2,9.9.9.9
```

- Advertise **only the router IP** as DNS in DHCP (clients bypass on multiple DNS servers; RouterOS failover is ordered queue, try-one-by-one).
- Server Unbound `access-control` must allow all 4 VLAN subnets; it will see queries as from router IP only.
- Disable Kea on server (`sys.services.dhcp.enable = false`) before testing router DHCP — never two DHCP servers on one L2.
- Firewall: allow UDP/TCP 53 to router from LANs; WAN input drop stays.
- Default NAT rule is correct: `chain=srcnat action=masquerade out-interface-list=WAN` (`WAN=ether1`, `LAN=bridge`).

## Verify

```rsc
/interface vlan print
/interface bridge print
/interface bridge port print
/interface bridge vlan print detail
/ip address print
/ip route print
/ip dhcp-server print
/ip dhcp-server lease print
/ip firewall filter print
/ping 192.168.0.1        # ISP router WAN link
/ping 1.1.1.1            # internet through WAN
```

## Lockout recovery

**Overlapping subnets** (happened 2026-12-18): old `192.168.0.1/16` on bridge + new `192.168.10.1/24` on vlan10 → replies to `192.168.10.x` sources routed into vlan10 instead of bridge; ARP works, ping/SSH/HTTP die. Fix: remove old `/16` bridge address; add new addresses only after old overlapping one is verified/removed.

- If hit: try accessing via another address on same L2 (e.g. set PC static `192.168.88.10/24`, connect to `192.168.88.1` while old bridge net still exists), or WinBox Neighbors via the router's MAC (same L2 only, mac-winbox must be allowed on LAN).
- RouterOS prefix matters: `192.168.0.1` without `/16` can become `/32` → ARP answers but ping/TCP dead. Always check `/ip address print`.
- Add new management address alongside old, test, then remove old — never replace the only management path before verifying.
- Reset button: unplug power → hold Reset → apply power → keep holding until LED starts flashing (~5 s) → release. Holding past first flash enters netinstall (link up, no DHCP/IP/no WebFig).
- Newer MikroTik units ship with unique factory admin password printed on sticker (blank fails).
- SSH/WebFig ports: 22 / 80; WinBox 8291; API 8728 (legacy MD5 challenge on older ROS).

## Gotchas

- ISP router's LAN was `192.168.0.1/16` → overlaps future VLAN subnets. During parallel/double-NAT phase set it to `192.168.0.1/29`, DHCP off, NAT on; MikroTik ether1 `192.168.0.2/29` gw `192.168.0.1`. Bridge mode last.
- Managed switch: uplink to ether3 must be 802.1Q trunk tagged 10/20/30/40; device ports access/untagged per VLAN.
- Standalone AP: per-SSID VLAN under Wireless settings (`home`→30, `home-guest`→40); management VLAN off = untagged on pvid 20 (hybrid port), or enable Management VLAN=20 and make ether4 tagged-only trunk. Known old firmware report of no tags in standalone — verify lease/subnet from clients.
- Router PoE on ports 2–5 is **passive**. Keep `poe-out=auto-on` on 2/3/5; only `forced-on` on ether4 (AP) with 48 V PSU — forced-on can fry non-PoE devices.
- desktop wired NIC = `enp42s0`; `enp2s0f0u1i1` is a phone USB tether. Static IP via `nmcli connection modify "Wired connection 1" ipv4.method manual ipv4.addresses ...`; reapply renews old lease only — disconnect/reconnect for fresh DHCP.
- RouterOS CLI help: `?` in any menu; `command ?` for args; Tab completes.
