# mac-buddy tools

All tools work on a window id (`w1`) and element ids (`e12`) from the latest `observe`/`find`.

| Tool | What it does | Notes |
|---|---|---|
| `list_apps()` | Running apps and their windows | Start here when unsure what's open |
| `observe(app, window?)` | A window's element tree | Big web pages are shortened; use `find` |
| `find(window, text, role?, limit?)` | Search a window's elements | ≥ 2 characters; role like `Link`, `Button` |
| `launch_app(app, document?)` | Start an app in the background, optionally with a file | Only apps/files the task needs |
| `new_document(app)` | File ▸ New, in the background | Works with no windows open; document apps only |
| `click(window, element, action?)` | Press a button/link/row | Default action `AXPress` |
| `set_value(window, element, value)` | Set a field's whole value | Read-back verified; may trigger a dialog's default button |
| `insert_text(window, element, text, position="end")` | Add text | Read-back verified |
| `replace_text(window, element, find, replace, occurrence=1)` | Change part of a text | Read-back verified |
| `read_text(window, element, start?, length?)` | Read long text | Trees truncate long values |
| `type_text(window, text, element?)` | Type characters | Prefer the text tools above |
| `press_key(window, keys, element?)` | Shortcut or key, e.g. `cmd+s`, `return`, `escape` | Goes to that app only |
| `menu(window, path?)` / `select_menu(window, path)` | List / choose menu items | Disabled items are refused |
| `scroll(window, element, direction, pages)` / `scroll_to(window, element)` | Scroll | |
| `select_rows(window, elements)` | Select list/table rows | Read-back verified |
| `wait_for_save(window, seconds=10)` | Wait until the document is written to disk | For apps that save by themselves |
| `open_url(url, browser="Google Chrome")` | New background tab | Returns the tab's window id |
| `media_control(action, site?, browser?)` | `status` / `play` / `pause` for any site | Falls back to tab titles if Chrome's panel won't open |
| `bring_to_front(app, reason)` | Show an app | Only for watch/play/show requests |
| `meeting_notes_start(participants_told)` / `meeting_notes_stop()` | Read a meeting's live captions | Only after the person confirms they told everyone |
| `permissions(request=False)` | Check / ask for Accessibility | `request=True` opens the exact Settings pane |

## Result lines

- `ACTION …` — what was sent.
- `focus ok …` / `FOCUS MOVED …` — sampled every 5 ms during the action; the session watch also reports switches between calls, and says when the person switched apps themselves.
- `CHANGES in wN:` — the diff after the window settled. `+` added, `-` removed, `~` changed, `window title: "A" → "B"`.
- `NO CHANGE in wN within 3s` — nothing visible happened.
- `DISK: <path> was written (size N bytes, t ago)` / `unchanged on disk` / `can't be checked` (protected app container: state UNKNOWN, not unchanged).
- `NOTE: changed since your last look, elsewhere in the window` — changes that didn't block the action.
- `+ NEW WINDOW wN` / `- WINDOW wN CLOSED` — windows the action opened or closed.
