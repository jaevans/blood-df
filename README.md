# Disk Viewer

A native macOS window, written in Blood, for finding what uses disk space, asking an LLM about it, and deleting it.

    blood build -o build/dfviewer
    ./build/dfviewer            # scans your home folder
    ./build/dfviewer ~/Library  # or any folder

`./scripts/bundle.sh` builds `build/Disk Viewer.app` with its icon (drawn in `assets/icon.svg`), ready to drag to Applications.
It is signed for this Mac only, and rebuilding it may mean granting Full Disk Access again.

- Click a row to inspect it. Click it again, or its arrow, to open the folder. Tick boxes to act on several items.
- "Largest files" lists the 300 largest files under the current folder.
- "Chart" draws the current folder as rings, four levels deep, largest first from twelve o'clock. Click a wedge to inspect it, click it again to open a folder, Cmd-click to tick it, and click the centre to go up. Grey wedges stand for items too small to draw.
- Sizes are space allocated on disk. Hard links are counted once, symlinks are not followed, and other volumes are skipped. APFS clones are counted in full, so deleting one can free less than shown.
- Files under 64 KB are summed per folder, not listed.
- Grant Disk Viewer (or your terminal, if you start it there) Full Disk Access to include folders macOS hides.

## Deleting

"Move to Trash" uses `/usr/bin/trash` (macOS 15 or later). "Delete permanently" cannot be undone. Both ask first.
An item is refused if it changed identity since the scan, or if `protected` in `remove.blood` covers it: macOS itself, home folders, standard folders such as `~/Library/Caches` (their contents are allowed), and keys.

## Chat

The chat runs Claude Code by default, with only Read, Glob and Grep, limited to the folders you selected.
`.ssh`, `.aws`, `.gnupg`, `.kube`, `.config/gh` and `Library/Keychains` in your home folder are blocked. Anything else it reads is sent to the model.
Selected files, as opposed to folders, are described by name, size and date only. Claude Code stores these chats with its other sessions.

Optional settings in `~/.config/dfviewer/config.json`:

    { "backend": "claude", "model": "sonnet", "timeout_s": 300 }

Or any program that takes the prompt on stdin and prints an answer. It runs with your full permissions; the read-only limits above apply to Claude only:

    { "backend": "command", "program": "/opt/homebrew/bin/ollama", "args": ["run", "llama3.2"] }

## License

MIT, see [LICENSE](LICENSE).
