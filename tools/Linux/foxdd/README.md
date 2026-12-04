# FOXDD

**Forensic disk acquisition and hash verification tool built with Bash and `dd`.**

FOXDD automates forensic disk acquisition by creating disk images, protecting the source device against writes and verifying image integrity through cryptographic hash comparison.

## Features

- **Disk Acquisition:** Creates forensic disk images using `dd`.
- **Write Protection:** Applies software write protection to the source disk and its partitions using `blockdev --setro`.
- **Hash Verification:** Supports MD5, SHA-1 and SHA-256 (default).
- **Image Compression:** Optional GZIP compression (`.dd.gz`).
- **Error Handling:** Uses `conv=noerror,sync` to continue reading when encountering errors.
- **Progress Monitoring:** Displays acquisition progress through `dd`.
- **Acquisition Reports:** Generates a `.hash.txt` report containing acquisition metadata and verification results.
- **Image Integrity Check:** Compares an existing forensic image against its original disk.

## Requirements

FOXDD requires a Linux environment and root privileges.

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

```text
==========================================
              FOXDD
==========================================
  1) New acquisition
  2) Check hash
  3) Exit
==========================================
```

### 1. New Acquisition

Creates a new forensic disk image.

The tool will request:

1. Destination disk where the image will be stored.
2. Destination partition to mount.
3. Mount point for the destination.
4. Source disk to acquire.
5. Hash algorithm (MD5, SHA-1 or SHA-256).
6. Whether to enable GZIP compression.
7. Name for the forensic image.
8. Block size for `dd`.

Before acquisition, FOXDD applies software write protection to the source disk and its partitions.

After the acquisition, it calculates the image hash and compares it with the original disk hash.

The generated files are:

```text
evidence.dd
evidence.hash.txt
```

With compression enabled:

```text
evidence.dd.gz
evidence.hash.txt
```

### 2. Check Hash

Verifies an existing forensic image against a disk.

The tool requests:

1. Path to the forensic image.
2. Original disk to compare against.
3. Hash algorithm.

FOXDD calculates both hashes and reports whether they match.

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

## Important Notes

- **Run as root:** FOXDD requires administrative privileges to access block devices and manage mounts.
- **Source protection:** `blockdev --setro` provides software-based write protection. It is not a substitute for a dedicated hardware write blocker.
- **Destination selection:** Make sure the destination disk has enough available space for the forensic image.
- **Hash verification:** Matching hashes confirm that the acquired image content matches the source content read during acquisition. They do not independently establish the authenticity or chain of custody of the evidence.
- **Acquisition errors:** `conv=noerror,sync` allows `dd` to continue after read errors, but the report should be reviewed carefully if errors occur.

## Disclaimer

FOXDD is intended for educational, research and authorized professional forensic investigations.

Always ensure that you have the necessary authorization before acquiring or analyzing storage devices.

## Author

**Martin Morente Vargas**
