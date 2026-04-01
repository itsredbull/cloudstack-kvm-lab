# Overview

This project documents a hands-on lab for deploying Apache CloudStack on a KVM-based environment.

## Purpose

The goal is to gain real-world experience with:

- cloud orchestration
- virtualization
- networking
- infrastructure troubleshooting

## What is CloudStack?

Apache CloudStack is an open-source cloud orchestration platform used to build IaaS clouds.

It manages:
- virtual machines
- networking
- storage
- templates

## Lab Scope

This lab uses a **single-node architecture**:

- management server and hypervisor on same host
- simplified storage
- bridge-based networking

## Focus Areas

- KVM/libvirt integration
- Linux bridge networking
- CloudStack system VMs
- shared networking model
- troubleshooting real issues

## Limitations

- not production-grade
- no redundancy
- simplified network design
