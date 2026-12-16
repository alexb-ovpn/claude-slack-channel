# claude-slack-channel

A Slack [channel](https://code.claude.com/docs/en/channels) for Claude Code.
Runs on Node.js 22.19 or later straight from TypeScript, no build step.

Your own Slack bot relays messages into your running Claude Code session:

- **@mention in a listed channel** → the message reaches the session; Claude
  answers in the thread, as the bot. Anyone in the channel can mention it,
  people and other bots alike.
- **DM from a listed user** → same, in the DM.
- **Permission prompts** go by DM to the listed users only, as Allow/Deny
  buttons. People in channels can ask for work but cannot approve it.

Claude only sees the message that triggered it and reads more on demand
(thread, channel history, files, canvases, people, search in its channels).

**Set it up:** follow [SETUP.md](SETUP.md), step by step from cloning to the
first answer. It also lists what the Slack app may access, for workspace
admins.

## Configuration

Everything lives in one file, which you create and edit by hand:

```
~/.claude/channels/slack/config.json
```

It is the only place the plugin reads its settings from, whatever folder
you start Claude Code in. One bot runs in one session at a time, so one file
is enough. Files the bot downloads go to `~/.claude/channels/slack/inbox/`.

```json
{
  "botToken": "xoxb-…",
  "appToken": "xapp-…",
  "channels": ["C0123ABCDEF"],
  "users": ["U0123ABCDEF"]
}
```

| Key | Required | Meaning |
| --- | --- | --- |
| `botToken` | yes | Bot User OAuth Token (`xoxb-…`). The bot's identity. |
| `appToken` | yes | App-Level Token with `connections:write` (`xapp-…`). Opens the Socket Mode connection. |
| `channels` | no | Channel IDs the bot works in. In other channels it stays silent even if invited. Default: none. |
| `users` | no | User IDs who may DM the bot. They also receive the permission prompts and are the only ones who can answer them. Put yourself here. Default: none. |

- `channels` and `users` are re-read on every message, so edits apply
  immediately. Token changes need a session restart.
- The plugin sets the file's permissions to owner-only, because it holds the
  tokens.
- **Channel ID**: click the channel name → About → the ID is at the bottom.
  **User ID**: open the profile → ⋮ → Copy member ID.

## The bot's identity

Who the bot is in Slack (name, role, tone, when to stay silent) belongs in the
instructions of the session that runs it, such as `CLAUDE.md` or `AGENTS.md`.
The plugin adds no persona of its own and no rule against bots answering each
other; put that in the bot's instructions too if you need it.

## Run

Once [set up](SETUP.md):

```sh
claude --dangerously-load-development-channels plugin:slack-channel@claude-slack-channel
```

One session per bot: if two sessions use the same app token, Slack splits the
messages between them.

## Tools

| Tool | What it does |
| --- | --- |
| `reply` | Post Markdown as the bot, in a thread or DM |
| `upload_file` | Send local files to a conversation (a separate tool so it can keep asking for permission) |
| `react`, `edit_message`, `delete_message` | Act on messages |
| `fetch_messages` | Read a thread or channel history |
| `get_permalink` | Link to a message |
| `download_file` | Save a shared file locally for Claude to read |
| `search_messages` | Search the recent history of the listed channels |
| `list_channels`, `get_channel` | Conversations the bot is in |
| `get_user`, `find_users` | People and profiles |
| `create_canvas`, `read_canvas`, `edit_canvas`, `find_canvas_sections` | Canvases |

Message tools only work in listed channels and in listed users' DMs.

## Security

Everything posted to the bot in a listed channel becomes input to a session
that can run tools on your machine. The plugin decides only who can reach the
bot and where it may post; it does not limit what the session does. That is
your responsibility, through Claude Code's permissions, deny rules and hooks:
which files it may read, which commands it may run, which tools (such as
`upload_file`) must always ask. List only channels whose members you trust,
and put yourself in `users` so you are the one who approves actions.
