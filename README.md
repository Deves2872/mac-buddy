# Mac Buddy

**A helper that uses your Mac's apps for you, in the background, and proves every step worked.**

Ask in plain words, typed or spoken: "add 'Buy oat milk' to my shopping list and save it", "play The Rookie on Prime Video", "take notes of this meeting". Mac Buddy does it while you keep working. It never takes over your keyboard, your pointer or the app you're in. It says "done" only when it can show the result: the changed text, the file saved on disk, the video actually playing.

Or ask it to **show you how**: a ghost pointer glides to each button and explains the step, so you learn to do it yourself.

> **New to Mac Buddy?** The [user guide](docs/GUIDE.md) explains everything in plain language.

---

## What you can use it for

| You want to… | Just say… |
|---|---|
| **Edit and save documents** | "In TextEdit, add the line 'call mom' to my notes and save it." |
| **Tidy up files** | "Rename report-draft.txt to report-final.txt" · "Move the files ending in -hold into the on-hold folder." |
| **Find information on screen** | "What's the quantity of SKU-1003 in my inventory document?" · "How many files are in Downloads?" |
| **Watch something** | "Play the Lofi Girl stream on YouTube" · "Resume The Rookie on Prime Video" · "Pause it." |
| **Learn how to do something** | Choose **Show me how**: "Show me how to make text bold in TextEdit." |
| **Take meeting notes** | "Take notes of this meeting." It reads the meeting's live captions, after you confirm you've told everyone. |
| **Run a Terminal command** | "Check how much free disk space I have." It shows the exact command, and you click Run. |
| **Work across apps** | "Make a list of the invoices in this Finder folder in a new TextEdit document." |

It's built for people who **don't** want to learn every app, like parents, grandparents and busy professionals, and for developers who want Claude to drive their Mac safely.

---

## Three ways to use it

### 1. The Mac Buddy app: for everyone

A menu bar app (👋). Hold **⌘ and double-click** anywhere, or press **⌃⌥Space**, and a chat opens next to your pointer. You can type, or hold 🎤 and talk. Voice is turned into text on your Mac with open-source Whisper.

For now the app is built from this repository:

```bash
git clone https://github.com/Deves2872/mac-buddy && cd mac-buddy
uv sync
uv run python scripts/build_app.py --install     # creates ~/Applications/Mac Buddy.app
open ~/Applications/"Mac Buddy.app"
```

On first launch it asks for an Anthropic API key, which is stored in your Keychain. It also asks for **Accessibility** permission, using a popup that opens the exact Settings switch.

### 2. Inside Claude: no API key needed

Mac Buddy is also a **Claude Code plugin**, so Claude can use your Mac's apps directly. Your Claude plan covers the model.

```
/plugin install mac-buddy --marketplace Deves2872/mac-buddy
```

Requires [uv](https://docs.astral.sh/uv/) (`curl -LsSf https://astral.sh/uv/install.sh | sh`). The skill in [`skills/mac-buddy/SKILL.md`](skills/mac-buddy/SKILL.md) teaches Claude the working method: look, act, check what changed, and claim success only with proof. It also teaches it to stay in the background and follow the safety rules.

### 3. The command line: for developers

```bash
uv sync
echo 'ANTHROPIC_API_KEY=sk-ant-...' > .env            # git-ignored
uv run mac-buddy "In TextEdit, add the line 'hello' to the open document and save it."
uv run mac-buddy                                      # chat mode
uv run mac-buddy-log                                  # replay the last run
```

---

## How it works

Mac Buddy reads each app's **accessibility tree**, the same structure VoiceOver uses. It doesn't use screenshots. It acts by pressing buttons, choosing menu items and setting text through that tree, and it sends keystrokes to the target app only. So it can work in apps you're not looking at, without moving your pointer.

```mermaid
flowchart TB
  subgraph FE["Front ends"]
    A["Mac Buddy app<br/>menu bar · voice · tutorials"]
    B["Command line<br/>one task or chat"]
    C["Claude Code + skill<br/>plugin"]
  end
  subgraph BR["Brains"]
    P["Planner<br/>plan once, run steps"]
    L["Agent loop<br/>step by step, recovery"]
    CL["Claude<br/>guided by the skill"]
  end
  S["MCP server<br/>tools · safety guards · verification"]
  subgraph OS["macOS layer"]
    AX["Accessibility<br/>read and act"]
    SF["Synthetic focus<br/>keys to one app"]
    FW["Focus watch<br/>who moved focus"]
    DK["Disk checks<br/>saves really landed"]
  end
  APPS["Your Mac's apps"]
  A --> P
  B --> P
  B --> L
  P -- "if something surprises it" --> L
  C --> CL
  P --> S
  L --> S
  CL --> S
  S --> AX & SF & FW & DK
  AX & SF & FW & DK --> APPS
```

- **One server, many brains.** All the guarantees live in the MCP server, not in a prompt: it refuses to act on a window that changed since the agent last looked, it never opens files in front of you, and it reports what changed after every action. So any brain on top gets the same safety: the planner, the step-by-step agent, or Claude itself.
- **Plan once, run many.** The planner asks the model for the whole plan in one call, runs the steps without it, and checks each result. A request you've made before reuses its saved plan, with **zero** model calls.
- **Proof, not promises.** Every action returns what changed in the window, whether your focus stayed put, and, for documents, whether the file on disk was written.

Read more in [docs/DESIGN.md](docs/DESIGN.md).

---

## Safety and privacy

- **It never takes your focus.** Your keyboard, pointer and front app stay yours. The only exception is when you ask to watch something: then it brings the video to the front at the end.
- **It never decides for you.** No purchases, rentals, subscriptions or trials. It never picks your Netflix profile or account, and it never types passwords.
- **You approve every Terminal command.** You see the exact command first, and risky ones (deleting files, sudo, installing software) are flagged in red.
- **Meeting notes are open, never hidden.** It asks you to confirm you've told the other participants, shows a badge while it runs, and reads captions without recording audio.
- **Your data stays local where possible.** Voice is transcribed on your Mac. Other apps' window titles aren't sent to the model when planning. The API key lives in the Keychain, and logs stay in `~/Library/Logs/mac-buddy`.

## What it can and can't do

**Rule of thumb:** if VoiceOver can use an app, Mac Buddy can too. That covers Apple's apps (TextEdit, Notes, Finder, Mail, Calendar, Pages, Numbers…), most Mac apps, web pages in Chrome and Safari, and Electron apps such as Slack and VS Code.

It **can't** use anything drawn on a canvas: games, the Figma or Photoshop canvas, maps, remote desktops. It never drags, draws or uses your mouse. It also can't approve macOS permission prompts for you.

---

## Results

On an 8-task benchmark run unattended on a real Mac:

| Passed | Said "done" when it wasn't | Took the person's focus | Median time |
|---|---|---|---|
| 77 of 78 | **0** | 1 (found, then fixed) | 28 s |

The Claude skill passed 12 of 12 checks, against 8 of 12 for the bare server. Details, including the failures: [docs/RESULTS.md](docs/RESULTS.md).

---

## Project structure

```
mac-buddy/
├── mac_buddy/
│   ├── core/          talks to macOS: accessibility (ax), window snapshots and diffs,
│   │                  synthetic focus, the focus watch, permissions
│   ├── server/        the MCP server: tools, safety guards, verification; per-app notes
│   ├── agent/         the brains: planner, step-by-step agent loop, terminal chat,
│   │                  live display and logs, Terminal commands, meeting notes
│   ├── app/           the Mac Buddy menu bar app: chat panel, ghost-pointer overlay,
│   │                  voice (Whisper), permission popups, Keychain, background worker
│   └── bench/         the benchmark: tasks, checkers, simulated person, safety checks
├── skills/mac-buddy/  the Claude skill (SKILL.md), its tool reference and test cases
├── .claude-plugin/    plugin and marketplace manifests (makes this repo installable)
├── scripts/           build_app.py (builds Mac Buddy.app), run-server.sh (starts the plugin's server)
├── docs/              GUIDE.md (users), DESIGN.md (how it works), RESULTS.md, benchmark logs
├── pyproject.toml     package, dependencies and commands
└── LICENSE            MIT
```

## For developers

| Command | What it does |
|---|---|
| `uv run mac-buddy "task"` | Run one task (planned first; `--no-plan` asks the model at every step) |
| `uv run mac-buddy` | Chat in the terminal |
| `uv run mac-buddy-app` | Run the menu bar app from source |
| `uv run mac-buddy-server` | The MCP server alone, for any MCP client |
| `uv run mac-buddy-log [-v]` | Replay the latest run |
| `uv run mac-buddy-setup` | Ask for Accessibility permission |
| `uv run mac-buddy-bench --runs 5` | Run the benchmark (keep your hands off the Mac) |
| `uv run python -m mac_buddy.bench.safety` | Safe-failure checks: stale, element gone, window gone, no-op |
| `claude plugin eval skills/mac-buddy --allow-tools Skill` | Re-run the skill's test cases |

To use the server from another MCP client:

```json
{ "mcpServers": { "mac-buddy": { "command": "uv", "args": ["--directory", "/path/to/mac-buddy", "run", "mac-buddy-server"] } } }
```

**Requirements:** macOS 13 or later (developed and tested on an Apple Silicon Mac with macOS 27), [uv](https://docs.astral.sh/uv/), and Accessibility permission for the app that runs it.

## License

[MIT](LICENSE) © Deves
