#!/bin/bash

LOG="${LOG:-/var/log/nginx/honeypot_access.log}"

# Example internal/test IPs.
# Edit these for your own lab.
INTERNAL_IPS="${INTERNAL_IPS:-^(192\.168\.1\.10|192\.168\.1\.20|192\.168\.1\.30)}"

echo "=== Honeypot Summary ==="
echo "Generated: $(date)"

echo
echo "Total requests:"
wc -l "$LOG"

echo
echo "Top requested paths:"
awk -F\" '{print $2}' "$LOG" | awk '{print $2}' | sort | uniq -c | sort -nr | head -15

echo
echo "Bait category hits:"

echo -n "Secrets/config: "
grep -E 'GET|POST|HEAD' "$LOG" | grep -E '(/\.env|/config\.php|/\.git/config|/db\.sql)' | wc -l

echo -n "Admin/login: "
grep -E 'GET|POST|HEAD' "$LOG" | grep -E '(/admin|/login|/phpmyadmin|/wp-login\.php)' | wc -l

echo -n "API/docs: "
grep -E 'GET|POST|HEAD' "$LOG" | grep -E '(/api/|/swagger\.json|/graphql)' | wc -l

echo -n "Backup/artifacts: "
grep -E 'GET|POST|HEAD' "$LOG" | grep -E '(/backup\.zip|/backup|/old|/dump)' | wc -l

echo -n "Server/debug: "
grep -E 'GET|POST|HEAD' "$LOG" | grep -E '(/server-status|/debug|/actuator|/metrics)' | wc -l

echo -n "App-specific probes: "
grep -E 'GET|POST|HEAD' "$LOG" | grep -E '(/druid|/jenkins|/grafana|/kibana|/solr)' | wc -l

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
echo "Top source IPs:"
awk '{print $1}' "$LOG" | sort | uniq -c | sort -nr | head -15

echo
echo "Top user agents:"
awk -F\" '{print $6}' "$LOG" | sort | uniq -c | sort -nr | head -10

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
echo "Recent requests:"
tail -n 10 "$LOG"
