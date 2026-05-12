<!--
Thanks for the driver! Filling in this template helps maintainers
land your PR faster. Delete sections that don't apply.
-->

## Device

- **Vendor**:
- **Model(s) tested**:
- **Firmware version**:
- **Protocol**: Modbus TCP / Modbus RTU / MQTT / HTTP

## What this driver does

<!-- One paragraph. Which capabilities (meter / pv / battery / ev),
which registers, anything quirky about this vendor. -->

## How I verified it

<!-- Pick one (or both):

- [ ] Drafted + tested via the [Hugin workbench](https://hugin.sourceful-labs.net/workbench.html)
      against my own hardware. Live emissions look right.
- [ ] Hand-written. Tested locally with `forty-two-watts` (or
      another EMS) on `<which device, how long>`.

If neither applies and this is a paper-only / vendor-manual-only
draft, please mark `verification_status = "experimental"` in the
DRIVER table and say so here. We'll still consider it, but it
won't be community-verified until someone runs it on real hardware. -->

## Sign convention check

- [ ] Grid import is positive
- [ ] PV generation is negative
- [ ] Battery charging is positive, discharging is negative
- [ ] EV charging is positive
- [ ] If the vendor's register documents the opposite, the driver flips it before emitting

(The [authoring guide](https://hugin.sourceful-labs.net/docs/authoring.html#sign-convention)
has the full table.)

## Manifest regenerated

- [ ] `go run ./cmd/driverrepo -write-manifest` was run after adding
      the driver. CI rejects out-of-date `manifest.json`.

## Extras

<!-- Anything maintainers should know: register-map source, vendor
manual PDF link, related drivers this depends on or extends, etc. -->
