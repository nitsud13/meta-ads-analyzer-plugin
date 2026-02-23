#!/bin/bash
# Fetch ad performance data from Meta Marketing API
# Usage: META_ACCESS_TOKEN=token fetch-ads-data.sh <ad_account_id> <level> <date_preset> [fields]
#
# Levels: campaign, adset, ad
# Date presets: last_7d, last_14d, last_30d, last_90d, today, yesterday
# Fields: optional comma-separated list of fields to retrieve

set -euo pipefail

if [ -n "${META_ACCESS_TOKEN_FILE:-}" ]; then
  if [ ! -r "${META_ACCESS_TOKEN_FILE}" ]; then
    echo "ERROR: META_ACCESS_TOKEN_FILE is not readable: ${META_ACCESS_TOKEN_FILE}" >&2
    exit 1
  fi
  ACCESS_TOKEN="$(tr -d '\r\n' <"${META_ACCESS_TOKEN_FILE}")"
else
  ACCESS_TOKEN="${META_ACCESS_TOKEN:-}"
fi

if [ -z "${ACCESS_TOKEN}" ]; then
  echo "ERROR: Missing access token. Set META_ACCESS_TOKEN or META_ACCESS_TOKEN_FILE." >&2
  exit 1
fi

AD_ACCOUNT_ID="${1:?Missing ad account ID (e.g., act_123456789)}"
LEVEL="${2:?Missing level (campaign, adset, or ad)}"
DATE_PRESET="${3:-last_7d}"

# Default fields based on level
DEFAULT_FIELDS="campaign_name,adset_name,ad_name,impressions,clicks,spend,ctr,cpc,cpm,reach,frequency,actions,action_values,cost_per_action_type,conversions,conversion_values,cost_per_conversion"

FIELDS="${4:-$DEFAULT_FIELDS}"

API_VERSION="v21.0"
BASE_URL="https://graph.facebook.com/${API_VERSION}"

case "${LEVEL}" in
  campaign|adset|ad) ;;
  *)
    echo "ERROR: Invalid level '${LEVEL}'. Use campaign, adset, or ad." >&2
    exit 1
    ;;
esac

case "${DATE_PRESET}" in
  last_7d|last_14d|last_30d|last_90d|today|yesterday) ;;
  *)
    echo "ERROR: Invalid date_preset '${DATE_PRESET}'." >&2
    exit 1
    ;;
esac

# Fetch insights at the specified level
response=""
if ! response="$(curl -sS --fail-with-body -G \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  "${BASE_URL}/${AD_ACCOUNT_ID}/insights" \
  --data-urlencode "level=${LEVEL}" \
  --data-urlencode "date_preset=${DATE_PRESET}" \
  --data-urlencode "fields=${FIELDS}" \
  --data-urlencode "limit=500" \
  --data-urlencode "time_increment=1")"; then
  echo "ERROR: API request failed." >&2
  if [ -n "${response}" ]; then
    printf '%s\n' "${response}" >&2
  fi
  exit 1
fi

printf '%s\n' "${response}"
