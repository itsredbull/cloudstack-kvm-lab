# Storage Design

## Overview

CloudStack uses two main storage types:

- Primary Storage
- Secondary Storage

## Primary Storage

Primary storage holds guest VM disks.

In a lab environment, this can be:

- local filesystem-backed storage
- NFS-backed storage

## Secondary Storage

Secondary storage holds:

- templates
- ISOs
- snapshots

## Lab Considerations

For a simple single-node lab, storage is often designed for ease of setup rather than high availability.

Trade-offs include:

- simpler deployment
- easier testing
- limited resilience
- reduced scalability

## Design Goals

- keep storage setup easy to understand
- support template and ISO workflow
- support VM deployment reliably

## Future Improvements

- separate storage host
- redundant storage
- performance benchmarking
- backup and snapshot strategy
