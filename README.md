> [!WARNING]
> **This project is AI-assisted and has had only limited human review.** It packages software
> that handles logins. Read the files before using it, and keep password login working.

# biopass-pkgbuild

An Arch Linux package for [Biopass](https://github.com/phucvinh57/biopass) (face and
fingerprint login) with two small fixes, kept up to date automatically. This is not a fork:
it holds only the build recipe and the patches, and the source comes from upstream.

## What the patches do

### IR camera format

Some IR cameras offer both MJPEG and YUYV video. Biopass prefers YUYV for IR, but on the
Chicony `04f2:b615` camera (ThinkPad X1 Carbon 6th) it ends up in a 400x480 YUYV mode whose
frames are scrambled, so no face is ever found. The patch makes it try MJPEG first.

### Keyring Unlock with "Lock to Secure Boot settings"

Biopass works out the PCR 7 policy for the sealed password in a TPM trial session. The
STMicro ST33 TPM in the same laptop (firmware 73.20.17568.6684) leaves the PCR value out of
`PolicyPCR` in trial sessions, so the policy can never be met and saving fails with "The TPM
could not seal the password". The patch uses a real policy session instead, which gives the
right value on this TPM and the same value on correct ones.

## What is in here

| File | Purpose |
|---|---|
| `biopass/PKGBUILD` | Build recipe, based on the AUR `biopass` package by SelfRef |
| `biopass/ir-prefer-mjpeg.patch` | The camera fix |
| `biopass/tpm-pcr7-policy-session.patch` | The TPM fix |
| `bump.sh` | Finds the newest eligible release and updates the recipe |
| `ci-build.sh` | Builds and checks the package in a clean Arch container |
| `.github/workflows/update.yml` | Runs both every day |

## Install with paru

Add to the end of `/etc/paru.conf`:

```ini
[biopass-pkgbuild]
Url = https://github.com/IcySakura/biopass-pkgbuild
```

Then run `paru -Sy biopass`. Later updates arrive with `paru -Syu`, and this package takes
priority over the AUR one. Installing it does not turn on face login: that needs PAM changes,
see the [Biopass PAM guide](https://github.com/phucvinh57/biopass/blob/main/docs/PAM.md).

## How updates work

Every day the workflow looks for a newer stable Biopass release that is at least 3 days old,
applies the patches and builds it. The new version is committed only if the build works. If it
fails, for example because upstream changed the patched lines, nothing changes here.

- For an urgent security fix, run the workflow by hand with `cooldown_days` set to 0.
- CI checks that the package builds, not that it recognises a face.
- GitHub pauses scheduled workflows in public repos after 60 days without commits. Each daily
  run re-enables the workflow to prevent that. If updates stop, check the Actions tab.
- Changes to the recipe pushed to `main` are built too.
- Once upstream has equivalent fixes, this repo is no longer needed.
