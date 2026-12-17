#!/bin/sh
# Asks for the bot's name and the owner's name, puts them into
# slack-app-manifest.json and opens Slack's "create app" form with the result.
set -e
cd "$(dirname "$0")"

printf 'Bot name, up to 35 characters (e.g. Optimus Prime (Alex)): '
read -r BOT_NAME
echo
echo 'The bot description will read:'
echo '  "Claude Code bot of <your name>. Mention it in a channel or DM it."'
printf 'Your name, to put in place of <your name> (e.g. Alex Smith): '
read -r OWNER_NAME
export BOT_NAME OWNER_NAME

echo
echo 'Your bot:'
echo "  Name:        $BOT_NAME"
echo "  Description: Claude Code bot of $OWNER_NAME. Mention it in a channel or DM it."
printf 'Press Enter to continue, or Ctrl+C to start over. '
read -r _

# Node does the JSON editing and URL encoding, so names with quotes or
# parentheses come through intact.
url=$(node -e '
  const { BOT_NAME: name, OWNER_NAME: owner } = process.env
  if (!name || !owner) { console.error("both names are required"); process.exit(1) }
  if (name.length > 35) { console.error(`the bot name has ${name.length} characters; Slack allows 35`); process.exit(1) }
  const m = require("./slack-app-manifest.json")
  m.display_information.name = name
  m.features.bot_user.display_name = name
  m.display_information.description = `Claude Code bot of ${owner}. Mention it in a channel or DM it.`.slice(0, 140)
  console.log("https://api.slack.com/apps?new_app=1&manifest_json=" + encodeURIComponent(JSON.stringify(m)))
')

echo "Opening Slack. Pick the workspace, review and create the app."
opened=no
if command -v open >/dev/null 2>&1; then open "$url" 2>/dev/null && opened=yes
elif command -v xdg-open >/dev/null 2>&1; then xdg-open "$url" 2>/dev/null && opened=yes
fi
[ "$opened" = yes ] || printf 'Could not open a browser. Open this link:\n%s\n' "$url"
