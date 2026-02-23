# Meta Ads Analyzer

A [Claude Code](https://docs.anthropic.com/en/docs/claude-code) plugin that pulls live data from Meta's Marketing API and gives you campaign performance analysis, creative reviews, and optimization recommendations — all from your terminal.

## What It Does

- **Performance Analysis** — Campaign, ad set, and ad-level metrics with benchmark comparisons
- **Creative Review** — Analyze ad copy, headlines, and CTAs alongside performance data
- **Optimization Agent** — Autonomous deep-dive analysis with budget reallocation recommendations
- **Industry Benchmarks** — Built-in benchmarks by vertical, objective type, and placement

## Requirements

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) CLI installed and working
- A Meta Business account with an active ad account
- A Meta Marketing API access token (setup guide below)

## Installation

Clone this repo into your Claude Code plugins directory:

```bash
git clone https://github.com/nitsud13/meta-ads-analyzer.git ~/.claude/plugins/meta-ads-analyzer
```

Restart Claude Code (or start a new session) for the plugin to load.

## Getting Your Meta API Credentials

Before using the plugin, you need a Meta Marketing API access token and your ad account ID. Here's how to get them:

### Step 1: Create a Meta App

1. Go to [Meta for Developers](https://developers.facebook.com/apps/)
2. Click **Create App** and select the **Business** type
3. Name the app (e.g., "Ad Performance Analyzer")
4. Connect it to your Business Portfolio

### Step 2: Generate an Access Token

1. Go to the [Graph API Explorer](https://developers.facebook.com/tools/explorer/)
2. Select your app from the dropdown
3. Click **Generate Access Token**
4. Grant the minimum required permission: `ads_read`
5. Only add broader scopes (like `ads_management`) if you intentionally extend this plugin to write/change ads
6. Copy the short-lived token

### Step 3: Exchange for a Long-Lived Token

Short-lived tokens expire quickly. Exchange yours for a long-lived token (~60 days) by running this in your terminal:

```bash
read -r -p "Meta App ID: " APP_ID
read -r -s -p "Meta App Secret: " APP_SECRET; echo
read -r -s -p "Short-lived token: " SHORT_LIVED_TOKEN; echo

curl -sS --fail-with-body \
  -X POST "https://graph.facebook.com/v21.0/oauth/access_token" \
  --data-urlencode "grant_type=fb_exchange_token" \
  --data-urlencode "client_id=${APP_ID}" \
  --data-urlencode "client_secret=${APP_SECRET}" \
  --data-urlencode "fb_exchange_token=${SHORT_LIVED_TOKEN}"

unset APP_SECRET SHORT_LIVED_TOKEN
```

Enter your values when prompted. You can find the App ID and App Secret in your app's **Settings > Basic** page on Meta for Developers.

The response JSON will contain your long-lived `access_token`.

### Step 4: Find Your Ad Account ID

1. Go to [Business Settings > Ad Accounts](https://business.facebook.com/settings/ad-accounts)
2. Your account ID is displayed as a number (e.g., `123456789012345`)
3. Prepend `act_` for the API format: `act_123456789012345`

## Configuration

Once you have your credentials, there are two ways to configure the plugin:

### Option A: Run the Setup Command

Open Claude Code and run:

```
/meta-ads:setup
```

This walks you through entering your credentials, saves the config file, and verifies the connection.

### Option B: Create the Config File Manually

Create the file `~/.claude/meta-ads-analyzer.local.md` (or `.claude/meta-ads-analyzer.local.md` in your project directory):

```markdown
---
access_token: "YOUR_LONG_LIVED_TOKEN"
ad_account_id: "act_YOUR_ACCOUNT_ID"
default_date_range: "last_7d"
---

# Meta Ads Analyzer Configuration

Settings for the Meta Ads Performance Analyzer plugin.
```

Available date range options: `last_7d`, `last_14d`, `last_30d`

> **Important**: This file contains your API token. Add `*.local.md` to your `.gitignore` to avoid committing credentials. The `.gitignore` in this repo already excludes it.

After creating the file, lock down file permissions:

```bash
chmod 600 ~/.claude/meta-ads-analyzer.local.md
```

### Optional: Set ROAS Targets

You can add custom ROAS targets to the config file. The plugin uses these when making optimization recommendations:

```markdown
---
access_token: "YOUR_LONG_LIVED_TOKEN"
ad_account_id: "act_YOUR_ACCOUNT_ID"
default_date_range: "last_7d"
---

# Meta Ads Analyzer Configuration

## Account ROAS Targets
- Prospecting ROAS target: 1.5x+
- Retargeting ROAS target: 2.0x+
```

## Usage

### Commands

**Analyze performance** at different levels and date ranges:

```
/meta-ads:analyze                    # Campaign overview, last 7 days
/meta-ads:analyze adset last_14d     # Ad set breakdown, last 14 days
/meta-ads:analyze ad last_30d        # Individual ad performance, last 30 days
```

**Review ad creatives** to see what copy and visuals are working:

```
/meta-ads:creative-review            # Creative analysis, last 7 days
/meta-ads:creative-review last_30d   # Creative analysis, last 30 days
```

### Natural Language

You can also just ask questions in plain English. The plugin's optimizer agent will automatically kick in for deeper analysis:

```
"Do a full audit of my Meta ads"
"Why did my ROAS drop this week?"
"Which ads are performing best?"
"Optimize my Facebook campaigns"
"What should I pause?"
"Why is my CPA so high?"
```

### What You Get

The plugin produces structured reports including:

- **Account overview** — Total spend, impressions, clicks, conversions, blended ROAS
- **Campaign breakdown** — Each campaign ranked with performance indicators (Strong / OK / Watch / Action Needed)
- **Ad set analysis** — Winners, losers, learning phase status, fatigue warnings
- **Creative insights** — Top-performing headlines, copy patterns, CTA effectiveness
- **Prioritized recommendations** — Specific actions to take today, this week, and this month

## Plugin Components

| Component | Type | Description |
|-----------|------|-------------|
| `meta-ads-analysis` | Skill | Core metrics knowledge, benchmarks, and analysis framework |
| `setup` | Command | Interactive credential configuration |
| `analyze` | Command | Pull and analyze performance data |
| `creative-review` | Command | Analyze ad creatives alongside metrics |
| `meta-ads-optimizer` | Agent | Autonomous deep-dive optimization audit |

## Customizing the Plugin

Everything in this plugin is a markdown file, which means you can edit any of it to match your business, your vertical, or the way you like to work. No code changes needed — just edit the files and Claude will follow the updated instructions on the next run.

### Benchmarks

The file `skills/meta-ads-analysis/references/benchmarks.md` contains industry benchmarks by vertical (Fashion, Health & Beauty, Electronics, etc.), objective type, and placement. These are what the plugin compares your metrics against.

**Customize it by:**
- Adjusting the benchmark ranges to match your own historical performance
- Adding your specific vertical if it's not listed
- Removing verticals you don't care about to keep analysis focused
- Updating seasonal adjustment percentages based on your experience

### Optimization Playbook

The file `skills/meta-ads-analysis/references/optimization-playbook.md` is the strategy guide the plugin uses when making recommendations. It covers scaling frameworks, troubleshooting decision trees, creative best practices, and audience strategies.

**Customize it by:**
- Adding your own proven optimization strategies
- Adjusting budget allocation rules (the default is 70/20/10 for winners/testing/experimental)
- Updating creative best practices for your brand or niche
- Changing the scaling thresholds to match your comfort level

### Analysis Framework

The file `skills/meta-ads-analysis/SKILL.md` defines how the plugin structures its analysis — what metrics to prioritize, how to categorize ad sets (winners, losers, learning, fatigued), and how to format recommendations.

**Customize it by:**
- Changing the thresholds for what counts as "winning" or "losing" (e.g., adjust the >$50 spend minimum)
- Reordering the analysis steps to focus on what matters most to you
- Modifying the recommendation categories or adding new ones
- Adding custom metrics or KPIs specific to your business

### Commands

The files in `commands/` (`analyze.md`, `creative-review.md`, `setup.md`) control what each slash command does. They define the workflow, output format, and error handling.

**Customize it by:**
- Changing the default output format or table structure
- Adding new analysis steps to existing commands
- Adjusting the star rating criteria in creative reviews
- Modifying error messages or troubleshooting guidance

### Optimizer Agent

The file `agents/meta-ads-optimizer.md` is the system prompt for the autonomous optimization agent. It controls how deep dives work — what data gets pulled, how it's analyzed, and how the final report is structured.

**Customize it by:**
- Changing the report template to match your preferred format
- Adjusting which data levels get pulled automatically
- Adding specific areas of focus (e.g., always check audience overlap)
- Modifying the tone — make it more aggressive or conservative with recommendations

### Tips for Editing

- All files use standard markdown — no special syntax required
- Changes take effect on the next Claude Code session (or the next time the skill/command is invoked)
- You can test changes immediately by running a command after editing
- If something breaks, `git checkout -- <file>` will restore the original

## Troubleshooting

### Common API Errors

| Error Code | Meaning | Fix |
|-----------|---------|-----|
| 190 | Token invalid or expired | Regenerate your access token (see setup steps above) |
| 100 | Invalid parameter | Check your ad account ID format — should be `act_` followed by numbers |
| 200 | Permission denied | Ensure your token has the `ads_read` permission |
| 17 | Rate limited | Wait a minute and try again |

### Token Expired

Long-lived tokens last ~60 days. When yours expires, repeat Step 2 and Step 3 above to generate a new one, then run `/meta-ads:setup` or update the config file manually.

### No Data Returned

- Make sure you have active (or recently active) campaigns in the date range you're querying
- Try a wider date range: `/meta-ads:analyze campaign last_30d`

## Security

- Your access token is stored locally in a `.local.md` file — **never committed to git**
- Tokens are always masked in output (only the last 8 characters are shown)
- The plugin reads data from Meta's API — it does not modify your campaigns, budgets, or ads
- Long-lived tokens expire after ~60 days and must be refreshed manually
- Avoid putting credentials directly in command-line arguments whenever possible

## Support

Need help with setup, customization, or getting the most out of your Meta ad campaigns? Reach out:

- Website: [2020tek.com](https://2020tek.com/)
- LinkedIn: [Dustin Thompson](https://www.linkedin.com/in/dustinjthompson)

## License

MIT
