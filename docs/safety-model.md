# Safety Model

This project is designed as a low-interaction honeypot.

The honeypot should receive HTTP traffic, but it should not be trusted and should not have free access to the rest of the LAN.

## Exposure Rules

Only expose:

- TCP/80 to the honeypot VM

Do not expose:

- SSH
- Proxmox
- Ollama
- Open WebUI
- SMB
- RDP
- router/admin interfaces

## Network Model

The honeypot VM should be restricted so it cannot freely reach other LAN systems.

The analyst VM pulls reports from the honeypot over SSH.

The honeypot should not directly contact the AI server.

## Operating Practice

Use controlled exposure windows while testing.

Before exposing the honeypot, verify:

- nginx is running
- logs are working
- SSH is not forwarded
- LAN access from the honeypot is blocked
- only TCP/80 is forwarded
- port forwarding can be disabled quickly

## Goal

The goal is to observe web scanning and attack-pattern behavior, not to run a high-interaction vulnerable target.
