# Architecture

This lab uses a simple two-VM design.

## honeypot-01

The honeypot VM runs nginx on TCP/80 and serves static bait pages.

Its job is to receive web traffic, log requests, and expose fake web surfaces such as:

- admin/login pages
- exposed config paths
- API/docs bait
- backup artifact bait
- server/debug bait
- app-specific bait

The honeypot should not be trusted. It is designed to receive traffic, not to analyze it or talk freely to the rest of the LAN.

## honey-analyst-01

The analyst VM pulls reports from the honeypot over SSH.

Its job is to:

- collect reports
- store daily summaries
- call a local Ollama server
- generate AI-assisted analysis

This keeps the honeypot from directly contacting the AI server.

## Exposure Model

Only TCP/80 should be exposed during controlled test windows.

Do not expose:

- SSH
- Proxmox
- Ollama
- Open WebUI
- SMB
- RDP
- router/admin interfaces

## Traffic Flow

Internet traffic reaches the router public IP on TCP/80, then forwards to the honeypot VM on TCP/80.

The analyst VM pulls logs internally over SSH.

The local AI server only communicates with the analyst VM, not the honeypot.
