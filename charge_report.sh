#!/bin/bash

DAY="${2:-$(date +%F)}"
LOG_DIR="$1"
usage() {
    echo "Usage: $0 <LOG_DIR> [YYYY-MM-DD]"
}

if [[ -z "$LOG_DIR" || ! -d "$LOG_DIR" ]]; then
    usage
    exit 2
fi

zcat -f $(find "$LOG_DIR" -type f -name "*${DAY}*" )| awk -F "|" -v d="$DAY" '$3=="chargeReq" {key=d"|"$8; cnt[key]++} END {for(key in cnt) print key"|"cnt[key]}' | sort
zcat -f $(find "$LOG_DIR" -type f -name "*${DAY}*" )| awk -F "|" -v d="$DAY" '$3=="chargeReq" && $8=="result=FAILED" {print d"|"$8}' | sort | uniq -c
zcat -f $(find "$LOG_DIR" -type f -name "*${DAY}*" )| awk -F "|" -v d="$DAY" '$3=="chargeReq" && $8=="result=FAILED" {error=$9; sub(/^error=/,"",error); count[error]++} END {for(error in count) print error"|"count[error]}' | sort -k2,2nr | head -5 
zcat -f $(find "$LOG_DIR" -type f -name "*${DAY}*" )| awk -F "|" -v d="$DAY" '$3=="chargeReq" && $8=="result=FAILED" {latency=$10; sub(/^latencyMS=/,"",latency); sum += latency; count++} END {if(count>0) print sum/count}'