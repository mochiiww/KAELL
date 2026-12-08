# KAELL

Storage Hunters — Open World hub. **Source is not shipped here.**
Place: `98800969324557`

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mochiiww/KAELL/main/loader.lua"))()
```

The loader asks for a key, checks it, then pulls `payload.lua`.

## What is in this repo

| File | What |
|---|---|
| `loader.lua` | key gate + device lock + payload fetcher (readable, no game logic) |
| `payload.lua` | the actual hub — Prometheus-obfuscated (VM virtualisation, control-flow flattening, encrypted constants) |
| `kaell_bg.png` | window background, auto-downloaded by the payload on first run |

Keys live in [`mochiiww/KAELL-keys`](https://github.com/mochiiww/KAELL-keys) → `keys.json`.
Add a line = grant, delete a line = revoke (next run is rejected).

## Toggle

`RightShift` opens/closes the menu.

## Reality check on "no one can take the source"

Client-side Lua always ends up in the client. What this setup buys:

- Source is gone from the repo — `payload.lua` is VM bytecode-ish Lua, every local
  renamed, strings encrypted, control flow flattened. Reading it is a
  devirtualisation project, not a copy-paste.
- No key = no payload: the loader refuses before downloading, keys are per-user
  and revocable, and a key is device-locked to the first machine that used it.
- If someone does dump the payload anyway, they get the build they already can
  run — the key list is still what decides who gets future updates.

What it does **not** do: stop a determined reverser with a key. That requires
server-side delivery (Luarmor / your own API returning the payload only to a
validated client) — say the word and the loader can be swapped to that.

build: ratman4080
