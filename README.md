# crDroid 12.11 (Android 16) — Motorola Edge 50 Pro (eqe) · UNOFFICIAL

Self-compiled, **up-to-date** crDroid build for the Motorola Edge 50 Pro (**eqe**), **Vanilla (no GApps)**.

| | |
|---|---|
| **ROM** | crDroid 12.11 |
| **Android** | 16 |
| **Variant** | Vanilla (no GApps) |
| **Security patch** | **2026-07-01** |
| **Build date** | 2026-07-08 |
| **Status** | Unofficial · community build |

---

## ⚠️ Disclaimer

This is an **unofficial** build compiled by a **regular user — not the device maintainer and not a developer**. It is provided **as-is, with no warranty**. Flash it **at your own risk**. If something breaks, you are responsible for your own device. Always keep a backup.

The reason this build exists: the available eqe builds were stuck on the **November 2025** security patch, so I learned the build process and compiled a current one (**July 2026** patch) from source. This repo exists to **share it transparently** and to document exactly **how it was done**, so anyone can verify or reproduce it.

---

## 🙏 Credits (all the real work is theirs)

- **[crDroid team](https://github.com/crdroidandroid)** — the ROM itself.
- **[moto-sm7550-dev](https://github.com/moto-sm7550-dev)** — device tree, vendor blobs and kernel for the eqe. **All device-support credit goes to them.** I only compiled with their public sources.
- **LineageOS** — the base crDroid builds upon.
- The **eqe community** for testing and reports.

I did **not** write the device support. I compiled a build using publicly available sources.

---

## 📥 Download

See the [**Releases**](../../releases) section.

- File: `crDroidAndroid-16.0-20260708-eqe-v12.11.zip`
- Variant: **Vanilla** (no Google apps)

---

  ## 🔒 Verify the download (SHA256)

Before flashing, verify the downloaded file matches this hash. This confirms the file wasn't corrupted or tampered with during transfer.

**File:** `crDroidAndroid-16.0-20260708-eqe-v12.11.zip`
**SHA256:** `A02A31E2C2A05C46503DA2647AE5D619CCCE4F855E6DF0CF1CC2DD8E422DE05A`

To check it:
- **Windows (PowerShell):** `Get-FileHash .\crDroidAndroid-16.0-20260708-eqe-v12.11.zip -Algorithm SHA256`
- **Linux/macOS:** `sha256sum crDroidAndroid-16.0-20260708-eqe-v12.11.zip`

If the hash doesn't match, **do not flash** — re-download the file or open an issue.

---

## 🔧 Installation

**Requirements:** unlocked bootloader, `adb`/`fastboot` ([platform-tools](https://developer.android.com/tools/releases/platform-tools)).

**Updating from a previous crDroid (dirty flash — keeps your data):**
1. `adb reboot recovery`
2. In recovery: **Apply Update → Apply from ADB**
3. `adb sideload crDroidAndroid-16.0-20260708-eqe-v12.11.zip`
4. **Do NOT format data.** Reboot system.

**Clean install (first time):** follow the standard crDroid/LineageOS flashing process for the eqe (flash `recovery`/`vendor_boot`/`init_boot`, copy-partitions, format data, sideload). See the device maintainer's instructions.

> Note: this build is signed with **test-keys** (standard for personal/unofficial builds).

---

## 🛠️ How it was built (fully reproducible)

Everything below can be repeated by anyone. Nothing hidden.

**Environment:** Ubuntu 22.04 · 16 vCPU · **64 GB RAM** (32 GB caused OOM in soong) · ~500 GB SSD · a cloud server billed by the hour.

```bash
# Dependencies + repo tool + git (see LineageOS "Building" docs for the full package list)
mkdir -p ~/bin
curl https://storage.googleapis.com/git-repo-downloads/repo > ~/bin/repo && chmod a+x ~/bin/repo
export PATH=~/bin:$PATH
git config --global user.name  "youruser"
git config --global user.email "you@example.com"

# crDroid 16 source (run inside tmux!)
repo init -u https://github.com/crdroidandroid/android.git -b 16.0 --git-lfs --no-clone-bundle
until repo sync -c -j4 --no-clone-bundle --no-tags; do echo "429, retrying..."; sleep 30; done

# eqe device sources (local manifest) — see manifest below
until repo sync -c -j4 --no-clone-bundle --no-tags; do echo "429, retrying..."; sleep 30; done

# Build
source build/envsetup.sh
export USE_CCACHE=1 ; export CCACHE_EXEC=$(which ccache) ; ccache -M 50G
brunch eqe
```

**Local manifest** (`.repo/local_manifests/eqe.xml`) — based on the maintainer's official manifest, over HTTPS:

```xml
<manifest>
  <remote name="moto-sm7550-dev" fetch="https://github.com/moto-sm7550-dev/" revision="sixteen" />
  <project path="device/motorola/eqe" name="android_device_motorola_eqe" remote="moto-sm7550-dev" />
  <project path="device/qcom/wfd" name="android_device_qcom_wfd" remote="moto-sm7550-dev" />
  <project path="hardware/motorola" name="android_hardware_motorola" remote="moto-sm7550-dev" />
  <project path="hardware/dolby" name="android_hardware_dolby" remote="moto-sm7550-dev" />
  <project path="vendor/motorola/eqe" name="proprietary_vendor_motorola_eqe" remote="moto-sm7550-dev" />
  <project path="vendor/qcom/wfd" name="proprietary_vendor_qcom_wfd" remote="moto-sm7550-dev" />
  <project path="kernel/motorola/sm7550" name="android_kernel_motorola_sm7550" remote="moto-sm7550-dev" />
  <project path="kernel/motorola/sm7550-devicetrees" name="android_kernel_motorola_sm7550-devicetrees" remote="moto-sm7550-dev" />
  <project path="kernel/motorola/sm7550-modules" name="android_kernel_motorola_sm7550-modules" remote="moto-sm7550-dev" />
</manifest>
```

**Notes / gotchas encountered:**
- `repo sync` hits Google's `429` rate-limit at high `-j`; use `-j4` (or `-j1`) with retries.
- soong OOM-kills at 32 GB RAM (swap is NOT used inside the build sandbox) → use **64 GB RAM**.
- Always build inside **tmux** so a dropped SSH session doesn't kill the build.

---

## 📚 Sources

- **crDroid:** https://github.com/crdroidandroid/android (branch `16.0`)
- **eqe device/vendor/kernel:** https://github.com/moto-sm7550-dev (branch `sixteen`)

---

## 🐞 Known issues (inherited from the device tree)

- Low-brightness flicker at high refresh rate
- e-SIM
- USB tethering
- Powershare (reverse charging)

Report device-specific issues to the **device maintainer**, not here — I only compiled the build.

---

## 📄 License / attribution

crDroid, LineageOS and AOSP components are under their respective licenses (Apache-2.0 and others). Device trees, vendor and kernel belong to their authors ([moto-sm7550-dev](https://github.com/moto-sm7550-dev)). This repo only redistributes a compiled build and documents the process, respecting all original authors and licenses.
