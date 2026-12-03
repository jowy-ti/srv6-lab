# SRv6 Lab - Quick Start Guide

## Steps to Execute

1. **Bootstrap the environment** (installs packages, sets up the venv, configures sudoers)
   ```bash
   make setup
   ```

2. **Run preflight checks** (verify deps, FRR, kernel seg6, topology parsing)
   ```bash
   make doctor
   ```

3. **Validate a topology** (optional, no root required)
   ```bash
   make check ARGS=topologies/srv6_lab1.yaml
   ```

4. **Start the lab**
   ```bash
   make run ARGS=topologies/srv6_lab1.yaml
   ```
   - At the `mininet>` prompt, run your tests.
   - Type `exit` to tear down the lab.

5. **Clean up after crashes/Ctrl-C**
   ```bash
   make clean
   ```

> **Note:** `make run` and `make check` receive the topology file with
> `ARGS`.  The entrypoint's built-in default is `topologies/srv6.yaml`; the
> session uses `topologies/srv6_lab1.yaml` (initial topology) and
> `topologies/srv6_lab2.yaml` (traffic engineering).  The generated sudoers
> rule whitelists `topologies/srv6_lab1.yaml`, so any other file asks for your
> password once.

## Topology YAML Schema

The authoritative description is the module docstring of
`src/net_topology_yaml.py`.  A topology file has four sections; `policies` is
optional.

```yaml
hosts:
  - name: h1                       # use_v4 (default false), use_v6 (default true)
  - name: h2

routers:
  - name: sr1
    loopback: 2001:db8:1::1/64     # locator; required when the router has sids
    sids:                          # optional local SIDs
      - address: 2001:db8:1::10    # /128, must fall inside the loopback locator
        behavior: end.dx6          # end | end.x | end.dx6 (default: end.dx6)
        to: h1                     # required for end.x/end.dx6, not allowed for end

  - name: sr2
    loopback: 2001:db8:2::1/64                     
    sids:                          
      - address: 2001:db8:2::10    
        behavior: end.dx6          
        to: h2

links:
  - [h1, sr1]                                    # simple link
  - [sr1, sr2]
  - [sr2, h2]

policies:                          # optional SRv6 encapsulation policies
  - node: sr1                      # ingress router
    to: h2                         # destination node
    via: [2001:db8:2::10]                     # waypoints: router names or SID literals
```

**Fields**

| Section      | Keys                                                        |
| ------------ | ----------------------------------------------------------- |
| `hosts[]`    | `name`, `use_v4`, `use_v6`                                  |
| `routers[]`  | `name`, `use_v4`, `use_v6`, `loopback`, `ospf6`, `sids`      |
| `sids[]`     | `address`, `behavior`, `to`                                 |
| `links[]`    | `[a, b]` or `{nodes: [a, b], options: {…}}`                  |
| `policies[]` | `node`, `to`, `via`, `mode`                                 |

**Key rules:**

- Node names must be unique, and the file must define at least one router.
- The lab is IPv6-only by default: `use_v4` defaults to `false`, so no IPv4
  addresses and no OSPFv2 are configured.  Every node still needs at least one
  address family enabled.
- A router with `sids` must define a `loopback`, and every SID must be a /128
  inside that locator.
- `end` is a transit waypoint and takes no `to`; `end.x` and `end.dx6` need a
  `to` naming an existing node with IPv6 enabled.
- A `via` entry is either a router name (that router must own exactly one
  `end` SID) or an IPv6 SID literal defined in the same file.  Hosts cannot be
  waypoints.
- Topology policies accept `via` only; an explicit segment list is not
  accepted in the topology file.
- The segment list installed for a policy is the `via` SIDs followed by the
  destination's terminal SID (the SID that delivers the packet to it).
- Links are bidirectional; both endpoints must exist and must differ.
