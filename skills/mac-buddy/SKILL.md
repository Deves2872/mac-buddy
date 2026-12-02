---
name: mac-buddy
description: Operate any Mac app for the person — TextEdit, Finder, Stickies, Notes, Chrome/Safari web pages (YouTube, Netflix, Prime Video), System apps — in the BACKGROUND through the mac-buddy accessibility tools, verifying every step and never taking their keyboard, pointer or front app. Use this whenever the person asks you to do something in an app on their Mac ("add a line to my notes and save it", "rename these files in Finder", "play Stranger Things on Netflix", "resume my show", "pause the video", "take notes of this meeting", "what does my open document say?"), even if they don't mention mac-buddy, accessibility or automation. Also use it when they want to be shown how to do something in a Mac app.
---

# Mac Buddy: use the person's Mac apps, in the background

The `mac-buddy` MCP server reads each app's accessibility tree (the same structure VoiceOver uses) and acts on it — pressing buttons, choosing menu items, setting text — **without** bringing the app forward, moving the pointer, or typing into the person's own app. They keep working while you work. Every action returns what actually changed, so you can prove the result instead of assuming it.

That proof is the point of this skill. An assistant that says "done" only when it is done, and never steals the person's focus, is worth more than a fast one that is sometimes wrong.

## Getting the tools

The tools come from the plugin's MCP server and are named `mcp__plugin_mac-buddy_mac__<tool>`. If they aren't loaded yet, load the ones you need in a **single** call instead of searching around — for example `ToolSearch` with `select:mcp__plugin_mac-buddy_mac__list_apps,mcp__plugin_mac-buddy_mac__observe,mcp__plugin_mac-buddy_mac__find,mcp__plugin_mac-buddy_mac__click,mcp__plugin_mac-buddy_mac__insert_text,mcp__plugin_mac-buddy_mac__replace_text,mcp__plugin_mac-buddy_mac__set_value,mcp__plugin_mac-buddy_mac__press_key,mcp__plugin_mac-buddy_mac__select_menu,mcp__plugin_mac-buddy_mac__launch_app,mcp__plugin_mac-buddy_mac__new_document,mcp__plugin_mac-buddy_mac__wait_for_save,mcp__plugin_mac-buddy_mac__read_text,mcp__plugin_mac-buddy_mac__open_url,mcp__plugin_mac-buddy_mac__media_control,mcp__plugin_mac-buddy_mac__bring_to_front`. (The full list is in `references/tools.md`.)

## The loop

1. **Find the app.** `list_apps` shows what's running. If the app the task needs isn't running, `launch_app(app, document?)` starts it in the background (optionally opening a file the task names).
2. **Look.** `observe(app)` returns the window's element tree: lines like `[e36] TextField value="Untitled.txt" id=saveAsNameTextField (focused)`. Ids (`e36`) belong to that window (`w1`) and stay stable for the same element. The first look at an app may include a **NOTE** with app-specific know-how (how TextEdit's save sheet works, how to enter a folder in Finder, how to search Netflix): follow it.
3. **Act** with the most precise tool: `insert_text` / `replace_text` for edits, `set_value` for fields, `click` for buttons and links, `select_menu(window, ["File", "Save…"])` for menus, `press_key` for shortcuts, `select_rows` for list items.
4. **Read the result, every time.** Each action returns:
   - `CHANGES in w1:` — `+` added, `-` removed, `~` changed. This is your evidence.
   - `focus ok …` or `FOCUS MOVED …` — whether the person's front app stayed put.
   - `DISK: … was written` — for documents, whether the file on disk really changed.
   - `NO CHANGE … do NOT assume it worked` — the app accepted the request but nothing visible happened. Treat it as not done.
5. **Verify before you report.** Re-read text you edited (`read_text`), check the save actually hit the disk, check a video is actually playing. Then tell the person what changed and how you know.

## When the server refuses — and why that's good

The server checks that the window still matches what you last saw before every action:

- `ERROR: STALE` — the window changed since your last look; **nothing was done**. Read the changes it lists (your view is now current), make sure your target is still right, and retry with current ids.
- `ELEMENT GONE` / `WINDOW GONE` — the element or window no longer exists; nothing was done. Observe again.
- `REFUSED` — the action would have done something unsafe (e.g. opening files from Finder would launch their app in front of the person). Do what the message suggests instead.

Never repeat a write (typing, saving, moving) without first checking whether the previous attempt already landed — look at the CHANGES or observe. A duplicated line or a double-moved file is worse than asking.

## Staying in the background

The person is using their Mac while you work. Nothing you do should bring an app forward, move the pointer or type into their app; the tools are built for this. If a result says **FOCUS MOVED** and you might have caused it, stop and tell the person what happened. A `NOTE: the person switched apps themselves` is just information — carry on.

The one exception is when the task is to **watch, play or show** something: once it's playing, `bring_to_front(app, reason)` so they can see it. Don't use it for anything else.

## Common jobs

**Documents (TextEdit and similar).** Edit with `insert_text`/`replace_text`, then save (`press_key cmd+s` or `select_menu File ▸ Save…`) and confirm `DISK: … was written`. A brand-new document needs the save sheet: the app note explains it (go-to-folder with `cmd+shift+g`, then the name field, then Save). If the person says "the open document" but none is open and they named no file, create one with `new_document(app)`; if they also asked to save, save it as plain text in `~/Documents/Untitled.txt` (or `Untitled 2.txt`… — never replace an existing file) and tell them the path. Apps that save by themselves (Stickies) have no Save command: `wait_for_save(window)` confirms the write.

**Electron apps** (Slack, Discord, VS Code, Notion, Teams…) and browsers only expose their interface once asked; the server switches that on the first time it looks, so if a first `observe` looks nearly empty, look again a moment later. Their trees are big: use `find`. Some controls are tabs rather than buttons (VS Code's sidebar icons are `RadioButton:TabButton`), so search by text before narrowing by role.

**Finder.** Use list view; select rows with `select_rows`. Enter a folder by selecting only that folder, then `cmd+down`. Moving uses Copy, then *Move Item Here* in the destination (this uses the clipboard — mention it). The free-space line changes on its own; ignore it.

**Web pages (Chrome, Safari).** Pages are big, so `observe` shortens them; use `find(window, "text", role?)` to locate links and buttons. `open_url(url)` opens a page in a new **background** tab. Searching by URL is the most reliable way in — the browser note gives the URLs for YouTube, Netflix and Prime Video. Results can start with ads; pick the real title. YouTube may play an ad first: wait for its *Skip* button and click it. `media_control("status" | "play" | "pause")` tells you whether something is really playing and controls it on any site.

**Never decide for the person** where it's theirs to decide: don't pick a profile ("Who's watching?") or account unless they named it — ask. Never buy, rent, subscribe or start a trial; if a title isn't in their plan, say so. Never type passwords or payment details; if a site wants a sign-in, tell them. If there's nothing to resume (they finished the series), say that rather than guessing an episode.

**Meeting notes.** Only for a meeting the person is in, and only openly. Before `meeting_notes_start(participants_told=true)`, ask them to tell the other participants that notes are being taken and wait for their confirmation — in many places the law requires consent, and hidden note-taking isn't something to help with. The tool reads the meeting's live captions (no audio). When they say stop, `meeting_notes_stop()` returns the caption lines; write the notes from those only: summary, decisions, action items (who: what, when), open questions. Don't invent anything the captions don't say.

**Terminal commands.** Use your own shell tool, not the Mac UI: show the person the exact command and why, and run it only with their approval. Flag anything that deletes, overwrites, uses sudo, installs software or changes system settings.

**Teaching ("show me how…").** Do it as a walkthrough: one plain-language step at a time, naming the exact menu, button or shortcut as it appears on their screen (read it from `observe`/`menu`, don't guess labels). Offer to do each step for them; if they do it themselves, observe to check it actually happened before moving on.

## Permissions

The server needs macOS **Accessibility** permission for the app that runs it (Claude, or the terminal Claude Code runs in). If a tool says it's missing, call `permissions(request=True)`: it shows macOS's own prompt and opens System Settings on the exact pane, and tells you which app to switch on. Tell the person that one switch, wait for them, then `permissions()` to confirm. The first time you control Chrome or Terminal, macOS may also ask the person to allow it — that's expected.

## Reporting

Finish with a short, plain answer: what you did, the evidence (the changed text, `DISK: … was written`, "playing" from `media_control`), and anything you could not confirm. If something failed or you had to stop, say so plainly — a clear "I couldn't" is far more useful than an unverified "done".

For the tool-by-tool reference, see `references/tools.md`.
