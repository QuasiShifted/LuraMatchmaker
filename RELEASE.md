# LuraMatchmaker v1.0

**A quick and easy Lura Matching Game tracker for WoW.**

Track the 5-symbol Lura sequence on your screen, shared live with your party or raid — no fumbling, no mid-pull mistakes.

## Features

- **Works in combat.** Syncs symbols through party/raid chat channels instead of addon messages, so your group stays in sync even while CHAT_MSG_ADDON is locked down mid-fight.
- **Zero macro setup.** Broadcast buttons are built directly into the tracker using secure action buttons — just click a rune and it's sent to the group. No `/run` scripts, no manual macro bars, no AddOn config files to touch.
- **Live group sync.** Receivers automatically mirror the sender's sequence as symbols are called, and the Clear button wipes everyone's tracker at once.
- **Self-echo protection.** GUID-based filtering prevents your own broadcasts from double-registering.
- **Two layouts.** Switch between the circular runestone view or a compact horizontal bar.
- **Customizable.** Draggable frame with saved position, adjustable scale, minimap icon, and sender/receiver mode toggle.
- **Five matching runes** — T, Triangle, Circle, Cross, Diamond — with icons that mirror the standard WoW raid target markers.

## Install

Drop the `LuraMatchmaker` folder into your `Interface/AddOns/` directory and log in. That's it.

## Usage

- Open the minimap icon or use the settings panel to toggle the tracker.
- **Sender mode:** click a rune to broadcast it to your group.
- **Receiver mode:** sit back — symbols appear automatically as your group's sender calls them.

---

*Claude Code was used to assist in the creation of this addon.*