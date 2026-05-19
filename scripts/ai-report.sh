#!/bin/bash

LOG="${LOG:-/var/log/nginx/honeypot_access.log}"
AI_REPORT="${AI_REPORT:-$HOME/honeypot-reports/ai-input-$(date +%F).txt}"

# Example internal/test IPs.
# Edit these for your own lab.
INTERNAL_IPS="${INTERNAL_IPS:-^(192\.168\.1\.10|192\.168\.1\.20|192\.168\.1\.30)}"

mkdir -p "$(dirname "$AI_REPORT")"

cat > "$AI_REPORT" <<EOF
You are analyzing external traffic from a low-interaction nginx web honeypot.

Purpose:
This is an attack-pattern lab. The goal is to observe real-world web attack workflow stages: discovery, fingerprinting, scanning, probing, bait interaction, exploit attempts, and follow-up behavior. Recon is one stage, not the whole goal. Focus on what stage the observed traffic appears to represent and what it teaches for red-team / pentest methodology.

Environment:
The honeypot intentionally serves fake bait pages, including an admin portal, login paths, API bait, exposed-config bait, backup bait, server/debug bait, and app-specific bait.

Important:
This report is filtered for external traffic only. Internal LAN test traffic should be excluded.

Analysis rules:
- Judge behavior from the logs only.
- Do not invent IP reputation or outside threat-intel claims.
- Browser-like user agents should be described as browser-like traffic unless behavior clearly shows automation.
- Scanning, fingerprinting, 404s, unusual paths, or scanner-like user agents are evidence of recon or probing, not evidence of compromise by themselves.
- If something looks malicious, say so and explain what log evidence supports that.
- Evidence of compromise requires signs of successful abuse, such as suspicious POST payloads, file upload, command execution, webshell behavior, unexpected access to sensitive bait, or abnormal outbound activity.
- Do not give generic recommendations like patching, IDPS, notifying a security team, or blocking IPs.
- Do not assume browser-like traffic is human-operated. Describe it as browser-like traffic, mobile browser-like traffic, or possible manual browsing unless the behavior proves automation or human control.

Classify observed traffic by attack workflow stage:
- discovery / first contact
- fingerprinting
- automated scanning
- bait probing
- exploit attempt
- credential attack
- post-exploitation / follow-up
- unknown

Give this structure exactly:
1. Daily briefing
2. External traffic observed
3. Bait interaction
4. Tools, behavior, and patterns
5. Red-team / pentest lessons
6. Evidence of compromise

External-only report:

EOF

{
  echo "Generated: $(date)"
  echo

  echo "Total external requests:"
  awk -v internal="$INTERNAL_IPS" '$1 !~ internal' "$LOG" | wc -l

  echo
  echo "External source IPs:"
  awk -v internal="$INTERNAL_IPS" '$1 !~ internal {print $1}' "$LOG" | sort | uniq -c | sort -nr | head -15

  echo
  echo "Top external requested paths:"
  awk -v internal="$INTERNAL_IPS" '$1 !~ internal' "$LOG" | awk -F\" '{print $2}' | awk '{print $2}' | sort | uniq -c | sort -nr | head -15

  echo
  echo "Top external user agents:"
  awk -v internal="$INTERNAL_IPS" '$1 !~ internal' "$LOG" | awk -F\" '{print $6}' | sort | uniq -c | sort -nr | head -10

  echo
  echo "External bait category hits:"

  echo -n "Secrets/config: "
  awk -v internal="$INTERNAL_IPS" '$1 !~ internal' "$LOG" | grep -E '(/\.env|/config\.php|/\.git/config|/db\.sql)' | wc -l

  echo -n "Admin/login: "
  awk -v internal="$INTERNAL_IPS" '$1 !~ internal' "$LOG" | grep -E '(/admin|/login|/phpmyadmin|/wp-login\.php)' | wc -l

  echo -n "API/docs: "
  awk -v internal="$INTERNAL_IPS" '$1 !~ internal' "$LOG" | grep -E '(/api/|/swagger\.json|/graphql)' | wc -l

  echo -n "Backup/artifacts: "
  awk -v internal="$INTERNAL_IPS" '$1 !~ internal' "$LOG" | grep -E '(/backup\.zip|/backup|/old|/dump)' | wc -l

  echo -n "Server/debug: "
  awk -v internal="$INTERNAL_IPS" '$1 !~ internal' "$LOG" | grep -E '(/server-status|/debug|/actuator|/metrics)' | wc -l

  echo -n "App-specific probes: "
  awk -v internal="$INTERNAL_IPS" '$1 !~ internal' "$LOG" | grep -E '(/druid|/jenkins|/grafana|/kibana|/solr)' | wc -l

  echo
  echo "Recent external requests:"
  awk -v internal="$INTERNAL_IPS" '$1 !~ internal' "$LOG" | tail -n 15

} >> "$AI_REPORT"

echo "Created AI input report:"
echo "$AI_REPORT"
