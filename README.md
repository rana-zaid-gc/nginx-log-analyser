# nginx-log-analyser — Analyse Web Server Logs from the Command Line

A Bash script that parses an nginx access log and reports the most common IP addresses, requested paths, response status codes, and user agents. Built to practice the core Linux log-analysis toolkit: `awk`, `sort`, `uniq`, and `head`.

> Project URL: https://roadmap.sh/projects/nginx-log-analyser

## What it reports

1. **Top 5 IP addresses** with the most requests
2. **Top 5 most requested paths**
3. **Top 5 response status codes**
4. **Top 5 user agents**

## Usage

```bash
# Make the script executable (once)
chmod +x log-analyser.sh

# Run it, passing the log file as an argument
./log-analyser.sh nginx-access.log
```

### Getting the sample log

```bash
curl -o nginx-access.log "https://gist.githubusercontent.com/nilbuild/e66c3b9ea89a1a030d3b739eeeef22d0/raw/77fb3ac837a73c4f0206e78a236d885590b7ae35/nginx-access.log"
```

## Example output

```
Top 5 IP addresses with the most requests:
178.128.94.113 - 1087 requests
142.93.136.176 - 1087 requests
138.68.248.85 - 1087 requests
159.89.185.30 - 1086 requests
86.134.118.70 - 277 requests

Top 5 most requested paths:
/v1-health - 4560 requests
/ - 270 requests
/v1-me - 232 requests
/v1-list-workspaces - 127 requests
/v1-list-timezone-teams - 75 requests

Top 5 response status codes:
200 - 5740 requests
404 - 937 requests
304 - 621 requests
400 - 192 requests

Top 5 user agents:
DigitalOcean Uptime Probe 0.22.0 (https://digitalocean.com) - 4347 requests
Mozilla/5.0 (Windows NT 10.0; Win64; x64) ... Chrome/129.0.0.0 Safari/537.36 - 513 requests
...
```

## How it works

Every analysis uses the same classic Linux pipeline:

```bash
awk '{print $COLUMN}'  |  sort  |  uniq -c  |  sort -rn  |  head -5
```

| Step | What it does |
|------|--------------|
| `awk '{print $1}'` | Extracts the field of interest (e.g. column 1 = IP) |
| `sort` | Groups identical values together (required before `uniq`) |
| `uniq -c` | Collapses duplicates and prefixes each with its count |
| `sort -rn` | Sorts by count, highest first (`-r` reverse, `-n` numeric) |
| `head -5` | Keeps the top 5 |

The only difference between the four reports is **which field** is extracted:

| Report | Field |
|--------|-------|
| IP address | column 1 (`$1`) |
| Request path | column 7 (`$7`) |
| Status code | column 9 (`$9`) |
| User agent | last quoted field (split on `"` with `-F'"'`) |

## Stretch goal — alternative solutions

The same result can be achieved with different tools. For example, **top 5 IPs**:

**Using `awk` (main solution):**
```bash
awk '{print $1}' nginx-access.log | sort | uniq -c | sort -rn | head -5
```

**Using `cut` instead of `awk`:**
```bash
cut -d' ' -f1 nginx-access.log | sort | uniq -c | sort -rn | head -5
```

**Using `grep` to extract IPs with a pattern:**
```bash
grep -oE '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' nginx-access.log | sort | uniq -c | sort -rn | head -5
```

All three produce the same ranking — they just extract the field differently (`awk` by column, `cut` by delimiter, `grep` by pattern).

## What I learned

- Parsing structured log files field by field
- The `sort | uniq -c | sort -rn | head` counting pattern (a DevOps staple)
- Extracting fields by column (`awk`), delimiter (`cut`), and pattern (`grep`)
- Handling fields that contain spaces (user agents) by changing the separator
- How real log analysis answers operational questions: who's hitting the server, what they request, and what's erroring

---

