🌐 [English](README.md) | [Spanish](README.es.md)

# FOXDD

**Forensic Disk Acquisition and Hash Verification Tool**

FOXDD is a Bash-based digital forensics tool designed to automate forensic disk acquisition and image integrity verification using `dd` and cryptographic hash algorithms.

It provides a terminal-based interface with a tactical military-inspired aesthetic, taking inspiration from FOXHOUND in Metal Gear Solid.

## Features

- **Disk Acquisition:** Creates forensic disk images using `dd`.
- **Source Write Protection:** Applies software write protection to the source disk and its partitions using `blockdev --setro`.
- **Destination Management:** Identifies destination disks, lists their partitions and mounts the selected destination filesystem.
- **Hash Verification:** Supports MD5, SHA-1 and SHA-256 (default).
- **Image Compression:** Optional GZIP compression (`.dd.gz`).
- **Error Handling:** Uses `conv=noerror,sync` to continue reading when encountering errors.
- **Progress Monitoring:** Displays acquisition progress through `dd`.
- **Acquisition Reports:** Generates a `.hash.txt` report containing acquisition metadata and verification results.
- **Image Integrity Check:** Compares an existing forensic image against its original disk.
- **Tactical Interface:** FOXDD features a custom FOXHOUND-inspired terminal interface with military olive, tactical green, steel gray and alert red colors.

## Requirements

FOXDD requires:

- A Linux environment.
- Bash.
- Root privileges.

The following commands must be available:

- `dd`
- `blockdev`
- `lsblk`
- `mount` / `umount`
- `findmnt`
- `md5sum`
- `sha1sum`
- `sha256sum`
- `gzip`
- `awk`

Standard system utilities such as `mkdir`, `date`, `sync` and `xargs` are also used.

## Installation

Clone the repository or download the script:

```bash
git clone <repository-url>
cd digital-forensics/tools/FOXDD
```

Give execution permissions:

```bash
chmod +x foxdd.sh
```

## Usage

Run FOXDD with root privileges:

```bash
sudo ./foxdd.sh
```

### Main Menu

FOXDD provides two main operations:

```text
============================================================
   FOXDD
============================================================
                 FORENSIC DIVISION
               DISK ACQUISITION SYSTEM
------------------------------------------------------------

  [1] New acquisition
  [2] Verify image against disk
  [3] Exit

------------------------------------------------------------
  FOXDD >>
```

## 1. New Acquisition

Creates a forensic image of a source disk and stores it on a selected destination filesystem.

The tool will request:

1. Destination disk where the forensic image will be stored.
2. Destination partition to mount, if available.
3. Mount point for the destination.
4. Source disk to acquire.
5. Hash algorithm (MD5, SHA-1 or SHA-256).
6. Whether to enable GZIP compression.
7. Name for the forensic image.
8. Block size for `dd` (default: 512 bytes).

### Acquisition Process

During acquisition, FOXDD:

1. Identifies and validates the destination disk.
2. Applies read/write software access to the destination device using `blockdev --setrw`.
3. Mounts the selected destination filesystem.
4. Identifies and validates the source disk.
5. Applies software write protection to the source disk and its partitions using `blockdev --setro`.
6. Calculates the source disk hash before acquisition.
7. Creates the forensic image using `dd`.
8. Optionally compresses the image using GZIP.
9. Calculates the resulting image hash.
10. Compares both hashes to verify image integrity.
11. Generates an acquisition report.

### Generated Files

Without compression:

```text
evidence.dd
evidence.hash.txt
```

With compression enabled:

```text
evidence.dd.gz
evidence.hash.txt
```

## 2. Verify Image Against Disk

This option verifies an existing forensic image against its original source disk.

FOXDD requests:

1. Path to the forensic image.
2. Original disk to compare against.
3. Hash algorithm.

The tool calculates the hash of the forensic image and the source disk, then compares both values.

Supported image formats:

- `.dd`
- `.dd.gz`

The result indicates whether both hashes match.

## Acquisition Report

Each acquisition generates a `.hash.txt` report containing:

- Acquisition date and time.
- Examiner username.
- Source device.
- Device model and size.
- Image location.
- Compression status.
- `dd` block size.
- Hash algorithm.
- Original disk hash.
- Generated image hash.
- Verification result.
- Acquisition completion status.

## Technical Details

### Disk Imaging

FOXDD uses `dd` to create bit-by-bit disk images.

The acquisition command uses:

```bash
dd if="$ORIG_DEV" bs="$BS" conv=noerror,sync status=progress
```

When compression is enabled, the output is piped through GZIP.

### Write Protection

The source disk and its partitions are configured as read-only using:

```bash
blockdev --setro
```

This provides software-based write protection and helps prevent accidental modifications during acquisition.

### Hash Verification

FOXDD supports three hash algorithms:

| Algorithm | Usage                          |
| --------- | ------------------------------ |
| MD5       | Basic integrity comparison     |
| SHA-1     | Integrity comparison           |
| SHA-256   | Default and recommended option |

For compressed images, FOXDD calculates the hash of the decompressed image content before comparing it with the original disk hash.

## Important Notes

- **Run as root:** FOXDD requires administrative privileges to access block devices and manage mounts.
- **Source protection:** `blockdev --setro` provides software-based write protection. It is not a substitute for a dedicated hardware write blocker.
- **Destination selection:** Ensure that the destination filesystem has sufficient available space for the forensic image.
- **Device identification:** Carefully identify the source and destination disks before starting an acquisition.
- **Hash verification:** Matching hashes confirm that the acquired image content matches the source content read during acquisition. They do not independently establish evidence authenticity or chain of custody.
- **Acquisition errors:** `conv=noerror,sync` allows `dd` to continue after read errors. However, the acquisition report and command output should be reviewed carefully if errors occur.
- **Block size:** The default block size is 512 bytes. Changing it may affect how read errors are handled and how the resulting image compares with the source.

## Disclaimer

FOXDD is intended for educational, research and authorized professional digital forensic investigations.

Always ensure that you have the necessary authorization before acquiring or analyzing storage devices.

The author assumes no responsibility for data loss or unauthorized use resulting from improper operation of the tool.

## Author

**martinmorente-dev alias XOF**
