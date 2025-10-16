# Quest: ZFS Boot Race Condition

This document details a critical, intermittent boot failure observed in NixOS machines managed by `mgk-fleet`, specifically related to ZFS filesystem mounting during the boot process.

## 1. The Problem: Intermittent Boot Failures and Kernel Panics

**Symptoms:**
*   Intermittent boot failures, often presenting as `systemd` dependency errors (e.g., `Failed to mount /persist`, `local-fs.target/start failed with result 'dependency'`).
*   The underlying error reported by ZFS is `zfs_mount_at() failed: mountpoint or dataset is busy`.
*   In rare, more severe cases, a kernel panic can occur, indicating a fundamental failure in the system's ability to access critical filesystems.
*   The issue is a classic race condition: a reboot often resolves the problem, only for it to reappear after several subsequent reboots.

**Root Cause (Initial Hypothesis):**
Initially, it was suspected to be a race condition within `systemd` itself, where it might attempt to mount child ZFS datasets before their parents, leading to the "dataset is busy" error.

**Root Cause (Revised Hypothesis - Current Understanding):**
The problem is a deeper race condition between the `initrd`'s ZFS operations (specifically, our `ephemeral-boot.sh` script) and the main `systemd` process that takes over after the `initrd` completes. The `initrd` script performs destructive and cloning ZFS operations (destroying `system/live`, cloning `system/root@blank` to `system/live`). If the ZFS pool is still in a transitional or busy state from these operations when `systemd` begins its own mounting procedures, `systemd` can encounter errors, leading to the observed boot failures.

## 2. What We've Discovered from Logs

Detailed `journalctl -b -1` logs from both failed and successful boots revealed key insights:

*   **Failed Boot Logs:** Clearly show `zfs_mount_at() failed: mountpoint or dataset is busy` errors for `/persist`, `/home/ld`, `/root`, `/var/db`, and other persistent datasets. This indicates that the ZFS pool was not in a stable state when `systemd` attempted to mount these. The `systemd` mount units for these filesystems then fail with `status=2/INVALIDARGUMENT` and `result 'exit-code'`, leading to dependency failures for `local-fs.target`.
*   **Successful Boot Logs:** Show a different sequence. The `initrd` (`stage-1-init`) explicitly mounts some persistent datasets (e.g., `/nix`, `/var/lib`, `/var/log`). Later, `systemd` reports "Condition check resulted in /persist being skipped." This indicates that the `initrd` is performing some mounting that `systemd` then detects and skips. This partial and inconsistent mounting by the `initrd` is a major source of instability.
*   **Kernel Panic Logs:** A true kernel panic would prevent the system from writing detailed `systemd` logs. The logs provided after a kernel panic were from the *subsequent successful boot*, not the panic itself. This confirms that the panic is a severe manifestation of the underlying ZFS instability.

**Conclusion:** The `initrd` is doing too much. It should only be responsible for setting up the ephemeral root (`/`). All other persistent datasets should be mounted explicitly and reliably by the main `systemd` process, *after* the ZFS pool has fully settled from the `initrd`'s cloning operations.

## 3. What We've Tried (and Why it Failed)

1.  **`boot.zfs.requestEncryptionCredentials = false;`:**
    *   **Purpose:** This NixOS option is known to fix certain ZFS race conditions by forcing `systemd` to mount ZFS datasets sequentially rather than in parallel.
    *   **Outcome:** It did not resolve the intermittent boot failures. The problem persisted, indicating that the race was not solely within `systemd`'s parallel mounting logic, but rather a timing issue between the `initrd` and `systemd` itself.
    *   **Action:** This option has been removed from `root-disk-profile.nix` and the `README.md` has been updated.

2.  **Adding `zfs list >/dev/null` to `ephemeralBootScript`:**
    *   **Purpose:** To act as an explicit synchronization barrier, forcing the `initrd` script to wait until the ZFS pool is in a stable, queryable state after the clone operations before exiting.
    *   **Outcome:** While a good idea in principle and likely adding some robustness, it was not sufficient on its own to completely eliminate the intermittent failures. This further reinforced the idea that the `initrd`'s overall behavior regarding ZFS mounts was the core issue.

## 4. What We Need to Try Next (Current Proposed Solution)

The next approach focuses on making the `initrd`'s role in ZFS management as minimal as possible, ensuring it only handles the ephemeral root, and delegating all other persistent mounts explicitly to `systemd` in a controlled manner.

**Proposed Changes to `modules/nixos/profiles/common/root-disk-profile.nix`:**

1.  **Modify `ephemeralBootScript`:** Ensure the script only handles the ephemeral root (`nix-cache/system/live`) and does not implicitly mount any other datasets. The `zfs list >/dev/null` synchronization barrier will be retained as a safeguard.
2.  **Update `disko` Dataset Definitions:** For all persistent ZFS datasets (e.g., `nix-cache/safe/persist`, `nix-cache/user/home/ld`), add the ZFS property `canmount = "noauto";`. This prevents `zpool import` from automatically mounting them, giving `systemd` explicit control.
3.  **Explicit `fileSystems` Entries:** For every persistent ZFS dataset that needs to be mounted, create a corresponding `fileSystems.<mountpoint>` entry in the NixOS configuration. These entries will define how `systemd` should mount them.
4.  **Enforce `systemd` Mount Ordering:** Add explicit `requires` and `after` dependencies to the `fileSystems` entries to ensure that parent datasets (e.g., `/persist`) are mounted *before* their children (e.g., `/persist/var/log`). This will prevent the "dataset is busy" error from `systemd`'s side.

## 5. Other Potential Solutions (If Current Fails)

If the current proposed solution does not fully resolve the issue, here are other avenues to explore:

1.  **`zfs.mount.enable = false;`:** Completely disable NixOS's automatic ZFS mount generation and manually define *all* ZFS mounts using `systemd.mount` units. This provides the most granular control but is also the most verbose.
2.  **Custom `systemd.mount` Units:** Instead of relying on `fileSystems` to generate `systemd` mount units, define custom `.mount` units directly. This allows for very precise control over dependencies and timing.
3.  **`zfs.autoImport = true;` with `zfs.managed = false;`:** Experiment with different combinations of ZFS options to see if the pool import behavior can be made more robust without interfering with `systemd`'s mounting. This is less likely to be the solution given our current understanding, but worth noting.
4.  **Kernel Parameters:** Investigate if any kernel parameters related to ZFS or `systemd` mount behavior could influence the race condition.
5.  **Delay `systemd` Mounts:** Introduce a small delay in `systemd` before it attempts to mount ZFS filesystems, giving the pool more time to settle. This is a less elegant solution but could be a last resort.

This document will be updated as we make further progress and discoveries.
