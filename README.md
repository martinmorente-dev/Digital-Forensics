🌐 [English](README.md) | [Spanish](README.es.md) | [Go back](https://github.com/martinmorente-dev/Cybersecurity)

# Digital Forensics

Central repository for digital forensics work: cases, developed tools, methodologies, and resources.

> ⚠️ For educational, research, and authorized professional use only.

## Purpose

This repository aims to centralize and document digital forensics investigations, tools, scripts, methodologies, and resources.

## Repository Structure

```text
digital-forensics/
├── cases/
├── tools/
├── scripts/
├── docs/
├── templates/
├── resources/
└── README.md
```

## Cases

Each case is documented in its own folder inside [`cases/`](cases/).

| Case | Type | Area | Status | Link |
| ---- | ---- | ---- | ------ | ---- |
|      |      |      |        |      |

## Tools

Each tool is documented in its own folder inside [`tools/`](tools/).

| Tool  | Description                                                                                        | Language | Status | Link                         |
| ----- | -------------------------------------------------------------------------------------------------- | -------- | ------ | ---------------------------- |
| FOXDD | Forensic disk acquisition with `dd`, write protection, hash verification and optional compression. | Bash     | Stable | [foxdd](./tools/Linux/foxdd) |

## Scripts

Each script is documented in its own folder inside [`scripts/`](scripts/).

| Script  | Description                                                                                        | Language | Status | Link                         |
| ----- | -------------------------------------------------------------------------------------------------- | -------- | ------ | ---------------------------- |
| Windows Write Bloquer | Windows Registry (.reg) scripts to enable or disable write protection for storage devices through the StorageDevicePolicies setting. | INI     | Stable | [Windows Write Bloquer](./scripts/Windows/Windows-WriteBloquer) |


## Areas Covered

- **Disk Forensics:** Disk acquisition, imaging and integrity verification.
- **File System Forensics:** File system analysis and artifact recovery.
- **Memory Forensics:** Volatile memory analysis.
- **Network Forensics:** Network traffic analysis and investigation.
- **Malware Analysis:** Malware examination and behavioral analysis.
- **Incident Response:** Incident investigation and evidence collection.

## Documentation

Methodologies, technical notes and investigation procedures are stored in [`docs/`](docs/).

## Templates

Reusable templates for forensic reports, case documentation and evidence handling are available in [`templates/`](templates/).

## Resources

Useful references, documentation, learning materials and external resources are collected in [`resources/`](resources/).

## Disclaimer

All tools, scripts and methodologies in this repository are intended exclusively for educational, research and authorized professional purposes.

The user is responsible for ensuring that their use complies with applicable laws and regulations.
