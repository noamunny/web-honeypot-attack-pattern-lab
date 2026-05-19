# Web Honeypot Attack Pattern Lab

A low-interaction nginx web honeypot built in a homelab to study real-world web attack workflow stages.

The setup uses two VMs:

- honeypot-01: serves fake web bait through nginx on TCP/80
- honey-analyst-01: pulls logs over SSH and summarizes reports with local Ollama

The goal is to safely observe external web traffic and turn raw nginx logs into useful attack-pattern notes.
