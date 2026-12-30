#!/bin/sh
set -f  # no filename expansion when the unquoted lists are split
# MY MOBILE DEV + OSINT STACK 🚀 #UnlockingEndlessPossibilities
# Parallel status check with browser UA + HTTP fallback (fallbacks marked with *).
# Runs on Linux, Termux, and Andronix.
#
# Usage:
#   sh stack-check.sh       quick check: failing endpoints only (200 and 200* pass), sorted;
#                           (WAF tier also passes 403~); exits 1 if anything fails, so `sh stack-check.sh && git push` works as a gate
#   sh stack-check.sh -v    verbose: every endpoint sorted, then a count per status

SITES="amd.com/en/developer.html packaging.python.org docs.github.com developer.ibm.com/open/projects codebrowser.dev ds100.org scikit-learn.org pytorch.org/blog tomstafford.github.io/psy6422 datatracker.ietf.org quicwg.org engineering.fb.com archive.org get.k3s.io"

# WAF-protected: block scripted curl even when healthy, so 403/466 and Anubis 202 count as a pass (shown as 403~ / 202~)
WAF="dblp.org intel.com/research researchgate.net siliconprawn.org pastraiser.com vault.fbi.gov dni.gov/nctc"

# Soft-warn: reset scripted connections (curl exit 56); reported, never fail the gate
WARN="en.wikichip.org fuse.wikichip.org"

# Databus site + the awesome-one-liners files it links to
D=nextnexus-cyber.github.io
R=github.com/NextNexus-Cyber/awesome-one-liners
SITES="$SITES $D/ $D/robots.txt $D/sitemap.xml $D/og-card.png $D/404.html $R $R/blob/main/embedded.md $R/blob/main/canbus.md $R/blob/main/time-and-watchdog.md $R/blob/main/osint-forensics.md $R/blob/main/nasa-space.md"

# Must answer 404 (custom no-ACK page), checked on its own so it never joins the 200 pool
NOT_FOUND="$D/nonexistent-bus-node"

probe() {
  printf '%s\n' $1 | xargs -P 8 -I{} sh -c 'c=$(curl -sLA "Mozilla/5.0" -o /dev/null -m 10 -w "%{http_code}" "https://$1"); [ "$c" = 000 ] && c="$(curl -sLA "Mozilla/5.0" -o /dev/null -m 10 -w "%{http_code}" "http://$1")*"; printf "%s  %s\n" "$c" "$1"' _ {}
}

check() {
  probe "$SITES"
  probe "$WAF" | sed -E 's/^(403|466)\*? /403~ /; s/^202\*? /202~ /'
}

warn() {
  probe "$WARN" | grep -Ev '^200\*? ' | sed 's/$/  (warn only)/' >&2
}

check404() {
  c=$(curl -sA "Mozilla/5.0" -o /dev/null -m 10 -w "%{http_code}" "https://$NOT_FOUND")
  [ "$c" = 404 ] || printf '%s  %s (expected 404)\n' "$c" "$NOT_FOUND"
}

if [ "$1" = "-v" ]; then
  warn
  check404
  check | sort -k1,1 | awk '{print; c[$1]++} END {print "---"; for (k in c) print c[k], k}'
else
  warn
  out=$( { check | grep -Ev '^(200\*?|403~|202~) ' | sort -k1,1; check404; } )
  [ -z "$out" ] && exit 0
  printf '%s\n' "$out"
  exit 1
fi
