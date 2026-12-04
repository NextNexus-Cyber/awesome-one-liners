# Awesome OSINT & Forensics One-Liners [![Awesome](https://awesome.re/badge.svg)](https://awesome.re)

> One command, one clue. Open-source intelligence and digital forensics one-liners for investigators, blue teams, and the curious. Curated by RoZel-RoSle (K2 King) of NEXT Nexus.

**Use responsibly.** Only investigate public data, your own devices, or systems you are authorized to test. Respect local law and privacy.

## Contents

- [Domains and DNS](#domains-and-dns)
- [IP and ASN](#ip-and-asn)
- [TLS Certificates](#tls-certificates)
- [People and Usernames](#people-and-usernames)
- [Web History](#web-history)
- [Files and Metadata](#files-and-metadata)
- [Hashing and Evidence](#hashing-and-evidence)
- [Memory Forensics](#memory-forensics)
- [Mobile Forensics](#mobile-forensics)
- [Network Forensics](#network-forensics)
- [Resources](#resources)

## Domains and DNS

- Who owns a domain - `whois example.com | grep -Ei 'registrar|creation|expiry|name server'`
- All DNS records at once - `for t in A AAAA MX NS TXT; do dig +short example.com $t; done`
- Subdomains from cert logs - `curl -s 'https://crt.sh/?q=%25.example.com&output=json' | jq -r '.[].name_value' | sort -u`
- Emails and hosts from public sources - `theHarvester -d example.com -b duckduckgo,crtsh`
- Check every site in your stack in parallel batches, with HTTP fallback - `printf '%s\n' site1 site2 | xargs -P 8 -I{} sh -c 'u="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 Chrome/131.0.0.0 Safari/537.36"; c=$(curl -sLA "$u" -o /dev/null -m 10 -w "%{http_code}" "https://$1"); [ "$c" = 000 ] && c="$(curl -sLA "$u" -o /dev/null -m 10 -w "%{http_code}" "http://$1")*"; printf "%-5s %s\n" "$c" "$1"' _ {} | sort`

## IP and ASN

- ASN, org and location for an IP - `curl -s https://ipinfo.io/8.8.8.8/json | jq '{ip, org, country, city}'`
- ASN, BGP prefix and AS name via Team Cymru - `whois -h whois.cymru.com " -v 8.8.4.4"`
- All prefixes registered to an ASN - `whois -h whois.radb.net -- '-i origin AS15169' | awk '/^route6?:/ {print $2}' | sort -u`

## TLS Certificates

- Issuer, validity dates and SANs of a live cert - `echo | openssl s_client -servername example.com -connect example.com:443 2>/dev/null | openssl x509 -noout -subject -issuer -dates -ext subjectAltName`
- Hostnames listed in a live cert - `echo | openssl s_client -servername example.com -connect example.com:443 2>/dev/null | openssl x509 -noout -ext subjectAltName | grep -oE 'DNS:[^, ]+' | cut -d: -f2 | sort -u`
- When a cert expires - `echo | openssl s_client -servername example.com -connect example.com:443 2>/dev/null | openssl x509 -noout -enddate`

## People and Usernames

- Find a username across sites - `sherlock someusername --print-found`
- Check which sites an email is registered on - `holehe someone@example.com --only-used`

## Web History

- Archived URLs for a domain - `echo example.com | waybackurls | sort -u > urls.txt`
- Snapshot list from the Wayback Machine - `curl -s 'http://web.archive.org/cdx/search/cdx?url=example.com&output=txt&limit=20'`

## Files and Metadata

- All metadata in a photo - `exiftool photo.jpg`
- GPS coordinates only - `exiftool -gpslatitude -gpslongitude -n photo.jpg`
- Strip metadata before you share - `exiftool -all= -overwrite_original photo.jpg`
- Readable text inside a binary - `strings -n 8 suspicious.bin | less`
- Hidden files inside a file - `binwalk -e firmware.bin`
- What a file really is - `file mystery.dat`

## Hashing and Evidence

- Hash every file in a folder - `find evidence/ -type f -exec sha256sum {} + > hashes.sha256`
- Verify nothing changed - `sha256sum -c hashes.sha256`
- Bit-for-bit disk image - `sudo dd if=/dev/sdX of=disk.img bs=4M conv=noerror,sync status=progress`

## Memory Forensics

- Running processes from a RAM dump - `vol -f mem.raw windows.pslist`
- Network connections in a dump - `vol -f mem.raw windows.netscan`

## Mobile Forensics

- Scan an iPhone backup for spyware - `mvt-ios check-backup --output results/ /path/to/backup`
- Scan an Android phone over ADB - `mvt-android check-adb --output results/`
- List installed Android apps - `adb shell pm list packages -3`

## Network Forensics

- Top talkers in a capture - `tshark -r capture.pcap -q -z conv,ip`
- DNS lookups in a capture - `tshark -r capture.pcap -Y dns -T fields -e dns.qry.name | sort | uniq -c | sort -rn`
- Service scan on your own host - `nmap -sV -T4 192.168.1.10`

## Resources

- [Awesome OSINT](https://github.com/jivoi/awesome-osint) - The big community OSINT directory.
- [Awesome Forensics](https://github.com/cugu/awesome-forensics) - Forensic analysis tools and resources.
- [FBI-tools](https://github.com/danieldurnea/FBI-tools) - OSINT and investigative tool collection.
- [Mobile Verification Toolkit](https://github.com/mvt-project/mvt) - Amnesty's spyware checker for phones.

## Contributing

One line per entry: a short description, a dash, then the command in backticks. Test it first. No tools for stalking, doxxing, or unauthorized access.

## License

[![CC0](https://licensebuttons.net/p/zero/1.0/88x31.png)](https://creativecommons.org/publicdomain/zero/1.0/)
