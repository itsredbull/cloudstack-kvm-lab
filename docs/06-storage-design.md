# Storage Design

## Overview

CloudStack in this lab uses two storage classes:

- Primary Storage for VM disks
- Secondary Storage for templates, ISOs, snapshots

## Layout Used in This Lab

- Primary storage: local path `/export/primary`
- Secondary storage: NFS mount `/export/secondary`
- Filesystem used on local volume: XFS

## Why This Layout

- local primary storage keeps VM disk I/O simple in a single-node lab
- NFS secondary storage keeps template/ISO handling consistent
- setup is easy to rebuild when testing different CloudStack settings

## Storage Validation Commands

```bash
lsblk -f
findmnt /export/primary
findmnt /export/secondary
mount | grep -E 'nfs|xfs|ext4'
df -h /export/primary /export/secondary
```

Checks performed before zone deployment:

- both storage paths exist and are writable
- secondary storage NFS mount persists across reboot
- enough free space for at least one system VM template and test guest templates

## Operational Notes

- Primary storage pressure appears quickly in template-heavy testing.
- Secondary storage must be stable before template registration.
- In this lab, unstable NFS mounts caused delayed template visibility after upload.

## Known Trade-offs

- no storage redundancy
- no shared primary storage failover
- performance numbers are representative only for lab use

## Future Improvements

- add dedicated storage host
- benchmark template deploy times by storage type
- document snapshot and backup lifecycle
