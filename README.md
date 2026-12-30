# Throne for Blood

A new Blood project that rebuilds the desktop UX of [Throne](https://github.com/throneproj/Throne)
(a Qt + sing-box proxy client) in the **Obsidian Glass** design system from the Blood template.

- Upstream reference clone: [`../throne/`](../throne) (Throne, GPL-3.0; Qt 6 C++ UI, Go core).
- Built on `pkg/ui` from [anomalyco/blood](https://github.com/anomalyco/blood) (Blood 0.0.27).
- No Rust, no web view, no JavaScript, no Qt. One native GPU window.

> **Scope note:** this build reproduces Throne's UI, state model, and config output. It does **not**
> run sing-box or route real traffic. See [What is real and what is simulated](#what-is-real-and-what-is-simulated).

## Run it

```bash
cd throne-blood
blood check
blood lint
blood test      # 18 tests: link parser, inbox import, formatting, config text, state flow
blood build     # writes ./throne
./throne
```

The toolchain setup (`BLOOD_CC` wrapper, Clang headers, `libwgpu_native.so` under `~/.local`) is the
same as for the Blood template. See [`../template-blood/README.md`](../template-blood/README.md).

## Platforms

| Platform | State | How |
|---|---|---|
| Linux x64 | Built and runs | `blood build --release -o dist/throne-blood-linux-x64` (prebuilt in `dist/`) |
| Windows x64 | Source is ready; build on Windows | Uses `HOME`, then `USERPROFILE`, for the inbox file (`%USERPROFILE%/.config/throne-blood/inbox.txt`). Blood on Windows is experimental: install Blood on Windows, then run `blood build --release -o dist/throne-blood-windows-x64.exe`. |
| Linux arm64, macOS | Build on that system | `blood build --release` on that machine |
| Android, iOS | Not supported | `pkg/ui` mobile targets use a different app model. This needs a port, not only a build flag. |

A Windows or mobile build was not made or tested here (this machine is Linux x64 and has no Windows
cross-compiler or Android SDK).

## What Throne's window became

| Throne (upstream Qt) | Throne for Blood |
|---|---|
| Menu buttons: Program, Settings, Groups, Routing, Tools | Same five tiles in the Dashboard toolbar |
| Round start/stop button | Round power button (accent ▶ / red ■) with uptime |
| "Tun mode", "System proxy" checkboxes | Same two checkbox rows in the toolbar |
| Group tabs above the profile table | Default / Fast / Media chips with a profile count |
| Profile table: check, Type, Address, Name, Latency, Traffic | Same columns, plus a "—" for untested latency |
| Bottom tabs: Logs, Connections, Traffic Graph, Runtime Stats | Same four tabs, 224 pt panel |
| Status bar: `[Group] Profile`, Mixed address, traffic | Same, with a running dot and session time |
| Program menu → add profile from link | Program modal: share-link input, examples, error hint |
| Settings dialog | Obsidian Glass settings sheet (theme, accent, engine switches, about) |
| Groups / Routing / Tools | Full pages: group cards, routing modes, config text + profile cleanup |

The whole app sits in the Obsidian Glass shell: gradient canvas, sidebar with an engine card and
session totals, title bar, status bar, raised cards, modal scrims, and self-dismissing toasts.
Dark and light modes and all six accents (Prism, Cyan, Emerald, Amber, Rose, Graphite) recolor
every surface, chip, badge, icon, and the traffic graph.

## What is real and what is simulated

Real (state, logic, and tests):

- **State and messages** (`src/main.blood`): one `State` struct, one `Msg` enum, `on()` updates it,
  `draw()` renders it. All UI actions go through `on()`.
- **Share-link import** (`parse_link` in `src/model.blood`): parses `socks://`, `socks5://`,
  `http://`, `https://`, `trojan://`, `vless://`, `vmess://` (base64 JSON: `ps`, `add`, `port`), and
  `ss://` links (both `ss://userinfo@host:port` and `ss://base64(body)` forms). Strips query strings,
  percent-decodes the name fragment, and rejects links without a valid `host:port`.
- **Scout inbox import** (`import_inbox` in `src/main.blood`): on startup, reads links from
  `~/.config/throne-blood/inbox.txt`, adds them as profiles in the Default group, selects the first
  imported profile, logs the import, and clears the file. [Throne Scout](../throne-scout) writes this
  file with **Send to Throne**.
- **Groups, selection, removal** with active-index repair.
- **Latency test**: stable per-address values from a small hash (24–213 ms). Same address, same
  number.
- **Start/stop and the 1-second timer**: `ToggleRun` schedules `.Tick(gen)` with `cmds.after(1000ms)`.
  A run counter (`tick_gen`) invalidates timers from older runs. Each tick adds traffic to the
  session and the active profile and pushes one bar into the 24-second traffic history.
- **Logs** with uptime stamps, one line per engine/route/profile action.
- **Core config text** (`singbox_config`): sing-box style JSON built from the active profile,
  routing mode, Tun switch, and mixed port 2080. Shown on the Tools page.
- **Appearance**: dark/light, six accents, toasts, dialogs, Esc/Enter keys, and accessible
  labels/switches on custom controls.
- **15 headless tests** (`src/model_tests.blood`) cover the parser, formatters, config builder,
  tick/timer rules, add/remove, groups, and theme/state flow.

Simulated (clearly labeled in the UI and config):

- **Proxy core**: no sing-box process, no sockets, no tunneling. "Core started" lines, connection
  rows, and traffic counters come from state and the tick timer.
- **Tun mode / System proxy switches**: stored in state, written into the generated config note /
  log lines. Nothing in the OS network settings changes.
- **Connections tab**: five fixed sample rows (`CONN_HOSTS` … in `src/model.blood`) shown while the
  engine runs.
- **MASQUE outbound**: the generated config writes `"type": "masque"` as a custom outbound marker.
  A real core needs the matching outbound plugin.
- **Groups**: profiles belong to one group (chosen when added). Upstream's automatic group selection
  and per-group routing profiles are not rebuilt.

To make it a real client, start a sing-box-compatible core as a child process and write
`singbox_config(s)` to its config file on start/stop. The state hooks (`ToggleRun`, `Tick`,
`add_log`) are the places to connect it. That needs process and file capabilities in
`package.blood` (`caps` is empty today) and a core binary on disk.

## Project structure

```
throne-blood/
  package.blood          package "throne", entry throne.main, deps: ui, ui.tokens, motion
  package.lock           locked deps (Blood 0.0.27)
  src/
    main.blood           State, Msg, initial_state(), on(), sidebar/title/status/toast, draw(), main()
    theme.blood          Obsidian Glass tokens: Palette, Mode, Accent, Tone, palette(), accent_set()
    widgets.blood        Template widgets: ts, button, button_sm, badge, swatch, segmented2, toggle,
                         toggle_row, input, progress, card, sidebar_item, divider, side_caption
    kit.blood            Throne widgets: icon, tile_button, tab_chip, check_row, power_button,
                         kv_row, status_dot, latency_tone
    model.blood          Profile, Parsed, initial data, parse_link, fmt_bytes, fmt_duration, ping_ms,
                         singbox_config, sample connections
    model_tests.blood    18 tests
    views/
      dashboard.blood    toolbar, group tabs, profile table, bottom panel (logs/connections/traffic/stats)
      groups.blood       group cards + explanation
      routing.blood      routing mode segmented control, rule summary
      tools.blood        latency/reset buttons, generated config block, profile cleanup
      settings.blood     settings modal sheet
      program.blood      add-profile modal (share link + examples)
```

## Add a protocol or page

- **New protocol**: add the scheme test in `parse_link` (`src/model.blood`) and the outbound type in
  `outbound_type`. Add one test in `model_tests.blood`.
- **New page**: add a `Page` variant, a sidebar item with `.Navigate(.NewPage)`, a title/subtitle in
  `page_title`/`page_subtitle`, and a branch in `draw()` plus a `views/new_page.blood` with
  `draw_new_page(mut v, pal, s)`.
- **New engine action**: add a `Msg` variant, handle it in `on()`, log with `add_log`, and send a
  toast with `show_toast` + `cmds.after(..., .ExpireToast(id))`.
- **Colors / brands**: edit `theme.blood`; rename by changing package `name`, `entry`, and the
  window title in `main()`.

## Credits

- [throneproj/Throne](https://github.com/throneproj/Throne) — UX, terminology, and profile model
  (GPL-3.0). This project is a separate Blood implementation, not a Throne build.
- [anomalyco/blood](https://github.com/anomalyco/blood) — language, `pkg/ui`, and `motion`.
- The Obsidian Glass tokens and base widgets come from `../template-blood/`.
