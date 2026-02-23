---
name: setup
description: Configure Meta Marketing API credentials for ad performance analysis
argument-hint: (no arguments needed)
allowed-tools:
  - Read
  - Write
  - Edit
  - AskUserQuestion
  - Bash
---

# Meta Ads Analyzer Setup

Configure the user's Meta Marketing API credentials so they can pull and analyze ad performance data.

## Setup Steps

### Step 1: Check for Existing Configuration

Read the settings file at `.claude/meta-ads-analyzer.local.md` in the current project directory. If it exists, show the current configuration (mask the access token, showing only the last 8 characters) and ask if the user wants to update it.

### Step 2: Guide API Token Creation

If the user does not already have a Meta Marketing API access token, walk them through creating one:

1. **Create a Meta App** (if they don't have one):
   - Go to https://developers.facebook.com/apps/
   - Click "Create App" and select "Business" type
   - Name the app (e.g., "Ad Performance Analyzer")
   - Connect it to their Business Portfolio

2. **Get a User Access Token**:
   - Go to https://developers.facebook.com/tools/explorer/
   - Select their app from the dropdown
   - Click "Generate Access Token"
   - Grant the minimum required permission: `ads_read`
   - Only add broader scopes (like `ads_management`) if they intentionally extend the plugin for write operations
   - Copy the short-lived token

3. **Exchange for Long-Lived Token** (lasts ~60 days):
   - Use this safer command (avoid putting secrets directly in shell history):
   ```
   read -r -p "Meta App ID: " APP_ID
   read -r -s -p "Meta App Secret: " APP_SECRET; echo
   read -r -s -p "Short-lived token: " SHORT_LIVED_TOKEN; echo
   curl -sS --fail-with-body -X POST "https://graph.facebook.com/v21.0/oauth/access_token" \
     --data-urlencode "grant_type=fb_exchange_token" \
     --data-urlencode "client_id=${APP_ID}" \
     --data-urlencode "client_secret=${APP_SECRET}" \
     --data-urlencode "fb_exchange_token=${SHORT_LIVED_TOKEN}"
   unset APP_SECRET SHORT_LIVED_TOKEN
   ```
   - The response contains the long-lived `access_token`

4. **Find their Ad Account ID**:
   - Go to https://business.facebook.com/settings/ad-accounts
   - The account ID is displayed (format: numbers only)
   - Prepend `act_` to get the API format: `act_123456789`

### Step 3: Collect Credentials

Ask the user for:
1. Their long-lived access token
2. Their ad account ID (with `act_` prefix)
3. Preferred default date range (offer: last_7d, last_14d, last_30d — default last_7d)

### Step 4: Save Configuration

Write the settings file at `.claude/meta-ads-analyzer.local.md` with this format:

```markdown
---
access_token: "USER_TOKEN_HERE"
ad_account_id: "act_XXXXXXXXX"
default_date_range: "last_7d"
---

# Meta Ads Analyzer Configuration

Settings for the Meta Ads Performance Analyzer plugin.
Last configured: YYYY-MM-DD
```

### Step 5: Verify Connection

Test the credentials by running a simple API call:

```bash
curl -sS --fail-with-body \
  -H "Authorization: Bearer ACCESS_TOKEN" \
  "https://graph.facebook.com/v21.0/AD_ACCOUNT_ID?fields=name,account_status"
```

If the response contains the account name, confirm success. If there's an error, help the user troubleshoot:
- **Error 190**: Token is invalid or expired — regenerate the token
- **Error 100**: Invalid parameter — check the ad account ID format
- **Error 200**: Permission denied — ensure `ads_read` permission is granted
- **Error 17**: Rate limit — wait and retry

### Step 6: Confirm Setup

Display a summary:
- Account name (from API response)
- Ad account ID
- Default date range
- Token expiration note (long-lived tokens expire in ~60 days)

Remind the user to add `.claude/meta-ads-analyzer.local.md` to their `.gitignore` to avoid committing credentials.
Also run `chmod 600 .claude/meta-ads-analyzer.local.md` after writing credentials.

## Important Notes

- NEVER display the full access token in output. Always mask it, showing only the last 8 characters.
- The `.local.md` file should NOT be committed to version control.
- If `.gitignore` exists and doesn't include the settings file pattern, offer to add it.
