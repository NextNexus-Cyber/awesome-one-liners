#!/bin/sh
# MY MOBILE DEV + OSINT STACK 🚀 #UnlockingEndlessPossibilities
# Parallel status check with browser UA + HTTP fallback (fallbacks marked with *).
# Runs on Linux, Termux, and Andronix.
#
# Usage:
#   sh stack-check.sh       quick check: failing endpoints only (200 and 200* pass), sorted;
#                           exits 1 if anything fails, so `sh stack-check.sh && git push` works as a gate
#   sh stack-check.sh -v    verbose: every endpoint sorted, then a count per status

SITES="amd.com/en/developer.html packaging.python.org docs.github.com developer.ibm.com/open/projects codebrowser.dev ds100.org scikit-learn.org pytorch.org/blog researchgate.net tomstafford.github.io/psy6422 datatracker.ietf.org quicwg.org dblp.org en.wikichip.org fuse.wikichip.org siliconprawn.org pastraiser.com intel.com/research engineering.fb.com archive.org vault.fbi.gov dni.gov/nctc"

check() {
  printf '%s\n' $SITES | xargs -P 8 -I{} sh -c 'c=$(curl -sLA "Mozilla/5.0" -o /dev/null -m 10 -w "%{http_code}" "https://$1"); [ "$c" = 000 ] && c="$(curl -sLA "Mozilla/5.0" -o /dev/null -m 10 -w "%{http_code}" "http://$1")*"; printf "%s  %s\n" "$c" "$1"' _ {}
}

if [ "$1" = "-v" ]; then
  check | sort -k1,1 | awk '{print; c[$1]++} END {print "---"; for (k in c) print c[k], k}'
else
  out=$(check | grep -Ev '^200\*? ' | sort -k1,1)
  [ -z "$out" ] && exit 0
  printf '%s\n' "$out"
  exit 1
fi
