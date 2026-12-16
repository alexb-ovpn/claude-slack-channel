# Installation, step by step

From nothing to a Slack bot that answers from your Claude Code session. Each
person sets up their own bot: their own app, name and tokens.

The bot posts as itself, not as you. It connects over Socket Mode: the plugin
opens an outbound connection to Slack, so nothing on your machine has to be
reachable from the internet.

## Before you start

- **Node.js 22.19 or later**: `node --version`.
- **Claude Code 2.1.234 or later** (`claude --version`), so that permission
  prompts reach Slack. Log in with a claude.ai account or a Console API key;
  Bedrock, Vertex and Foundry logins don't support channels. On a claude.ai
  Team or Enterprise plan, an Owner first enables channels under
  **Organization settings → Claude Code → Channels**.
- **A Slack workspace** where you may create apps. If the workspace restricts
  app installs, you need an admin for step 4.

## 1. Get the code

```sh
git clone <this repository's URL> claude-slack-channel
cd claude-slack-channel
```

## 2. Create the Slack app

```sh
./create-app.sh
```

It asks for:

- **the bot's name**, up to 35 characters, e.g. `Optimus Prime (Alex)`;
- **your name**, shown in the bot's description, so people know whose bot it
  is.

Then it opens Slack's create-app form with everything filled in. Pick the
workspace, review, and click **Create**. Optionally set an icon under **Basic
Information → Display Information**.

## 3. Create the app token (`xapp-…`)

On the app's page at <https://api.slack.com/apps>:
**Basic Information → App-Level Tokens → Generate Token and Scopes**. Name it
anything, add the scope `connections:write` (only this one), generate, copy
the token.

## 4. Install the app and copy the bot token (`xoxb-…`)

**OAuth & Permissions → Install to Workspace**, approve. The **Bot User OAuth
Token** appears on the same page only after the install; copy it.

If an admin has to approve the install, the bot token appears once they have.

## 5. Invite the bot to a channel

In each channel the bot should work in, type:

```
/invite @<bot name>
```

or use the channel's settings → **Integrations → Add apps**. The bot never
joins a channel by itself, and in a private channel only a member can add it.

## 6. Collect the IDs

- **Channel ID** (starts with `C`): click the channel name → **About** → the ID
  is at the bottom.
- **Your member ID** (starts with `U`): your profile → **⋮** → **Copy member
  ID**.

## 7. Write the config file

Create this file in your home folder (create the folders too):

```
~/.claude/channels/slack/config.json
```

It is the only config the plugin reads, whatever folder you start Claude Code
in. Put in it the two tokens from steps 3 and 4, the channel IDs and your
member ID from step 6:

```json
{
  "botToken": "xoxb-…",
  "appToken": "xapp-…",
  "channels": ["C0123ABCDEF"],
  "users": ["U0123ABCDEF"]
}
```

`users` is who may DM the bot and approve its actions: put yourself there.
All keys are explained in the [README](README.md#configuration). The plugin
makes the file readable only by you, since it holds the tokens.

## 8. Install the plugin in Claude Code

In the folder whose `CLAUDE.md` or `AGENTS.md` describes the bot (its
persona, what it should do, when to stay silent), start `claude` and run:

```
/plugin marketplace add <path to this folder, or owner/repo on GitHub>
/plugin install slack-channel@claude-slack-channel
/exit
```

When asked, choose **project scope**, not user scope. An installed plugin
starts its connection to Slack in every session where it is enabled, even
without the channel flag, and Slack spreads the bot's messages over all of
them. Sessions without the flag drop what they get, so messages go missing.
With project scope, only sessions in the bot's folder connect.

## 9. Start Claude Code with the channel

```sh
claude --dangerously-load-development-channels plugin:slack-channel@claude-slack-channel
```

Run it in the bot's folder from step 8. The flag is needed because the plugin
is not on Anthropic's approved list. In the warning, choose **I am using this
for local development**.

Run one session per bot. If two sessions use the same app token, Slack splits
the messages between them.

### Decide what the bot may do without asking

Every tool call the bot makes asks for permission first, in your terminal or
as an Allow/Deny DM, unless you allow it in Claude Code's settings. To let it
answer without asking you each time, add to the bot folder's
`.claude/settings.json`:

```json
{
  "permissions": {
    "allow": [
      "mcp__plugin_slack-channel_slack-channel__reply",
      "mcp__plugin_slack-channel_slack-channel__react",
      "mcp__plugin_slack-channel_slack-channel__fetch_messages",
      "mcp__plugin_slack-channel_slack-channel__search_messages",
      "mcp__plugin_slack-channel_slack-channel__get_user",
      "mcp__plugin_slack-channel_slack-channel__find_users"
    ]
  }
}
```

Leave out what should keep asking, such as `upload_file` (sends local files to
Slack) or the canvas tools. Limiting what the bot can read, run and send is
your job, with Claude Code's permissions, deny rules and hooks: anyone in a
listed channel can ask it for things.

## 10. Try it

- In the channel: `@<bot name> hi`. The bot answers in the thread.
- DM the bot. It answers there.
- Ask for something that needs a permission, e.g. to run a command. An
  Allow/Deny prompt arrives in your DM with the bot.

## If the bot does not answer

| Symptom | Check |
| --- | --- |
| No reaction at all | Is Claude Code running with the flag from step 9? Run `/mcp` in it: the `slack-channel` server should be connected. |
| Server fails to start | The config file must have both tokens with the right prefixes (`xoxb-`, `xapp-`) and be valid JSON. |
| Silent in a channel | Is the channel ID in `channels`, and was the bot invited (step 5)? The message must @mention the bot. |
| Silent in DMs | Is your member ID in `users`? |
| `missing_scope` errors | The app was installed before its scopes changed: **OAuth & Permissions → Reinstall to Workspace**, then copy the new bot token. |

## What the app can do (for the admins)

All scopes are bot scopes. There are no user-token scopes, so the app never
acts as a person.

| Scope | Why |
| --- | --- |
| `channels:history`, `groups:history`, `im:history`, `mpim:history` | Receive messages and read history in conversations the bot is a member of |
| `channels:read`, `groups:read`, `im:read`, `mpim:read` | Channel names, topics, member counts |
| `im:write` | Open a DM with its owner to ask for permission before an action |
| `chat:write` | Post, edit and delete its own messages |
| `reactions:write` | React to messages |
| `files:read`, `files:write` | Read files shared in its conversations; upload files |
| `users:read`, `users:read.email`, `users.profile:read` | Look up people in the workspace directory: names, titles, emails, profile fields |
| `canvases:read`, `canvases:write` | Create, read and edit canvases |

It requests no admin, user-management or channel-management scopes: it cannot
create, archive, rename or join channels, or invite or remove people. It reads
messages only in conversations it was added to; its search scans those, not
the workspace. Two things reach wider: the people directory (any member's
profile) and channel names and topics, which `channels:read` exposes for all
public channels.

Events: `message.channels`, `message.groups`, `message.im`, `message.mpim`.
Interactivity is on for the Allow/Deny buttons of permission prompts.

### Who can use it

Being invited to a channel is not enough. The bot's owner keeps a local list in
the bot's `config.json` on their machine:

- **Channels**: the bot acts only in listed channels, and only on messages
  that @mention it. Anyone in a listed channel can mention it.
- **DMs**: only from listed users.
- **Approvals**: when Claude needs permission for an action, the prompt goes by
  DM to the listed users only. People in channels can ask for work but cannot
  approve it.
