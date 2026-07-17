#!/usr/bin/env bash
#
# check-ec2-instances.sh
#
# List EC2 instances in your AWS account. Defaults to showing only "running"
# instances in your default region. Supports scanning a single region, a
# specific region, or every enabled region in the account.
#
# Requires: AWS CLI v2 (configured with credentials) and jq.
#
# Examples:
#   ./check-ec2-instances.sh                 # running instances, default region
#   ./check-ec2-instances.sh -r us-west-2    # running instances in us-west-2
#   ./check-ec2-instances.sh -a              # running instances, all regions
#   ./check-ec2-instances.sh -s all          # instances in any state
#   ./check-ec2-instances.sh -s stopped -a   # stopped instances, all regions
#   ./check-ec2-instances.sh -o json         # raw JSON output
#
set -euo pipefail

STATE="running"
REGION=""
ALL_REGIONS=false
OUTPUT="table"

usage() {
  cat <<'EOF'
Usage: check-ec2-instances.sh [options]

Options:
  -r REGION   AWS region to query (default: AWS_REGION / AWS_DEFAULT_REGION, else us-east-2)
  -a          Query all enabled regions in the account (overrides -r)
  -s STATE    Instance state to filter by: running (default), stopped, pending,
              stopping, terminated, or "all" for every state
  -o FORMAT   Output format: table (default) or json
  -h          Show this help message and exit
EOF
}

while getopts ":r:as:o:h" opt; do
  case "$opt" in
    r) REGION="$OPTARG" ;;
    a) ALL_REGIONS=true ;;
    s) STATE="$OPTARG" ;;
    o) OUTPUT="$OPTARG" ;;
    h) usage; exit 0 ;;
    :) echo "Error: -$OPTARG requires an argument." >&2; usage; exit 1 ;;
    \?) echo "Error: unknown option -$OPTARG." >&2; usage; exit 1 ;;
  esac
done

if [[ "$OUTPUT" != "table" && "$OUTPUT" != "json" ]]; then
  echo "Error: -o must be 'table' or 'json'." >&2
  exit 1
fi

# --- Dependency checks -------------------------------------------------------
if ! command -v aws >/dev/null 2>&1; then
  echo "Error: AWS CLI not found. Install it: https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html" >&2
  exit 1
fi
if ! command -v jq >/dev/null 2>&1; then
  echo "Error: jq not found. Install it (e.g. 'sudo apt-get install jq')." >&2
  exit 1
fi

# --- Credential check --------------------------------------------------------
if ! aws sts get-caller-identity >/dev/null 2>&1; then
  echo "Error: AWS credentials are not configured or are invalid." >&2
  echo "Configure them with 'aws configure' or by exporting AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY." >&2
  exit 1
fi

# --- Resolve default region if needed ---------------------------------------
if [[ -z "$REGION" ]]; then
  REGION="${AWS_REGION:-${AWS_DEFAULT_REGION:-us-east-2}}"
fi

# --- Build the state filter --------------------------------------------------
state_filter_args=()
if [[ "$STATE" != "all" ]]; then
  state_filter_args=(--filters "Name=instance-state-name,Values=${STATE}")
fi

# --- Determine which regions to scan -----------------------------------------
regions=()
if [[ "$ALL_REGIONS" == true ]]; then
  echo "Discovering enabled regions..." >&2
  mapfile -t regions < <(aws ec2 describe-regions \
    --region "$REGION" \
    --query 'Regions[].RegionName' \
    --output text | tr '\t' '\n' | sort)
else
  regions=("$REGION")
fi

# --- Query each region and collect instances --------------------------------
# jq extracts a flat list of instance objects, tagging each with its region.
# shellcheck disable=SC2016  # $region is a jq variable, not a shell variable
query='.Reservations[].Instances[] | {
  Region: $region,
  InstanceId: .InstanceId,
  Name: ((.Tags // []) | map(select(.Key=="Name")) | .[0].Value // "-"),
  Type: .InstanceType,
  State: .State.Name,
  PublicIp: (.PublicIpAddress // "-"),
  PrivateIp: (.PrivateIpAddress // "-"),
  AZ: .Placement.AvailabilityZone,
  LaunchTime: .LaunchTime
}'

all_instances="[]"
for r in "${regions[@]}"; do
  raw="$(aws ec2 describe-instances \
    --region "$r" \
    "${state_filter_args[@]}" \
    --output json 2>/dev/null || echo '{"Reservations":[]}')"
  region_instances="$(echo "$raw" | jq --arg region "$r" "[ $query ]")"
  all_instances="$(jq -s '.[0] + .[1]' <(echo "$all_instances") <(echo "$region_instances"))"
done

# --- Output -----------------------------------------------------------------
count="$(echo "$all_instances" | jq 'length')"

if [[ "$OUTPUT" == "json" ]]; then
  echo "$all_instances" | jq .
  exit 0
fi

state_label="$STATE"
[[ "$state_label" == "all" ]] && state_label="all states"
scope="region ${regions[0]}"
[[ "$ALL_REGIONS" == true ]] && scope="all regions"

echo "EC2 instances (${state_label}) in ${scope}: ${count}"
echo

if [[ "$count" -eq 0 ]]; then
  echo "No matching instances found."
  exit 0
fi

{
  printf 'REGION\tINSTANCE_ID\tNAME\tTYPE\tSTATE\tPUBLIC_IP\tPRIVATE_IP\tAZ\tLAUNCH_TIME\n'
  echo "$all_instances" | jq -r '.[] | [
    .Region, .InstanceId, .Name, .Type, .State,
    .PublicIp, .PrivateIp, .AZ, .LaunchTime
  ] | @tsv'
} | column -t -s $'\t'
