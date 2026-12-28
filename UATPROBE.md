## UAT probe (memory-only reachability harness)

This fork embeds the `uatprobe` harness from the SPTM research tree (`lara/kexploit/harness/`,
plain C) to answer, on hardware, whether the 27.0.1 UAT state is reachable from a sandboxed app
and what the kernel data model looks like. Nothing it does writes to storage: it reads kernel
memory through this app's own libkrw (`kread_buf`/`kslide`) and streams one line per sample
over stdout or a TCP sink.

- **CLI:** launch with `-uatprobe` followed by harness arguments. The exploit runs first; the
  harness runs once the carrier reports ready, on a worker thread, then the app exits with the
  harness status. Example:
  `lara -uatprobe -m model --iters 20 --sink=tcp:192.168.1.20:9300`
- **UI:** the "UAT Probe" section on the main screen has one button per mode and a sink field
  (`tcp:<host>:<port>`, empty for stdout). Carrier-backed modes are enabled once "Run Exploit"
  succeeded.

| mode | args | needs carrier |
|---|---|---|
| A | `-m sanity --iters 50` | yes |
| B | `-m model --iters 20 --interval-ms 250` | yes |
| C | `-m cycle --no-krw` | no (still needs the IOGPU entitlement, which the app has) |
| D | `-m cycle` | yes |

Host capture, listening first: `python3 capture.py --listen 9300 --out runs/d.log`.

Files: `lara/kexploit/harness/carrier_lara.c` is the libkrw adapter; `lara/uatprobe_bridge.{h,m}`
and `lara/uatprobe.swift` are the CLI/UI glue. The harness is compiled as part of the normal
Xcode build (the `lara` target globs this folder). Not hardware-validated yet: the static offsets
and page-H field layout come from the 27.0.1/27.2.1 kernelcache study.
