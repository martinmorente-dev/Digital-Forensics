🌐 [English](README.md) | [Spanish](README.es.md)

# Windows Write Protection Tools

This repository contains two Windows Registry (`.reg`) files to enable
or disable the write-protection setting through the
`StorageDevicePolicies` registry key.

## Included files

---

File Purpose Value

---

`bloquer.reg` Enables write `WriteProtect = 1`
protection.

`grant_write_permission.reg` Disables write `WriteProtect = 0`
protection.

---

## How it works

Both files modify the following Windows Registry value:

```reg
HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\StorageDevicePolicies
```

- `WriteProtect = 1`: sets write protection.
- `WriteProtect = 0`: disables this write-protection setting.

## Usage

1. Download the `.reg` files from the repository.
2. Run `bloqueador.reg` to enable write protection, or
   `permitir_escritura.reg` to disable it.
3. Confirm the Registry changes when prompted by Windows.
4. If the change does not take effect immediately, reconnect the device
   or restart the computer.
5. Verify that the device behaves as expected.

Administrator privileges may be required to import the Registry changes.

## Important considerations

- These files modify a Windows Registry setting; they do not provide
  physical write protection.
- The effect of this setting may depend on the Windows version, device
  type, and drivers.
- It does not guarantee write protection for every disk or storage
  device.
- It is not a replacement for a hardware write blocker or proper
  digital forensics procedures.
- Creating a backup before modifying the Registry is recommended.
- Use these files only on computers and devices that you own or are
  authorized to administer.

## Purpose

These files are intended for learning and controlled testing involving
Windows and storage-device protection. For actual forensic work, follow
appropriate procedures and use a hardware write blocker when required.

## Disclaimer

Use of these files is the user's responsibility. The author is not
responsible for data loss, configuration issues, or damage resulting
from their use.
