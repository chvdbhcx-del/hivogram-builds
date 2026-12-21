<p align="right"><a href="README.md">Русский</a> · <b>English</b></p>

<p align="center"><img src="docs/screens/icon.png" width="96" alt=""></p>

<h1 align="center">Hivogram</h1>

<p align="center"><b>All your Telegram accounts in one window.</b><br>
10, 30, 60 accounts: one message feed, one chat list, scheduled broadcasts and tools for working with customers.</p>

<p align="center">
<a href="https://github.com/chvdbhcx-del/hivogram-builds/releases/latest"><img src="https://img.shields.io/github/v/release/chvdbhcx-del/hivogram-builds?label=version&color=f5a623&labelColor=3a3f47" alt="Version"></a>
<img src="https://img.shields.io/badge/Windows-10%20%7C%2011-0078d4?labelColor=3a3f47" alt="Windows 10 and 11">
<img src="https://img.shields.io/badge/Android-8%2B-3ddc84?labelColor=3a3f47" alt="Android 8+">
<img src="https://img.shields.io/badge/iPhone-Safari-999999?labelColor=3a3f47" alt="iPhone, Safari">
<img src="https://img.shields.io/badge/license-GPL--3.0-6e7681?labelColor=3a3f47" alt="License GPL-3.0">
</p>

<p align="center">
<a href="#download"><b>Download: Windows, Android, iPhone</b></a>
</p>

<p align="center">
<a href="#who-it-is-for">Who it is for</a> · <a href="#what-hivogram-adds-to-telegram">Features</a> · <a href="#versions">Versions</a> · <a href="#limitations">Limitations</a> · <a href="#license">License</a>
</p>

## Download

All versions in one place. The links lead to the latest build and update themselves after every build.

| | What | File |
|---|---|---|
| **Desktop** | Windows 10/11, main version: built on Telegram Desktop, 60 accounts, "Inbox", broadcasts, templates | [Download](https://github.com/chvdbhcx-del/hivogram-builds/releases/latest/download/Hivogram-Desktop-setup.exe) |
| **WEBA** | Windows 10/11, built on the Telegram Web engine | [Download](https://github.com/chvdbhcx-del/hivogram-builds/releases/latest/download/Hivogram-WEBA-setup.exe) |
| **APK** | Android 7+ | [Download](https://github.com/chvdbhcx-del/hivogram-builds/releases/latest/download/Hivogram-APK.apk) |
| **Native** | Android 7+, native Hivogram | [Download](https://github.com/chvdbhcx-del/hivogram-builds/releases/latest/download/Hivogram-Native.apk) |
| **Website** | iPhone and browser | [Open](https://hivogram.pages.dev) |
| **UNI** | Windows 10/11, Unigram-based version | [Download](https://github.com/chvdbhcx-del/hivogram-builds/releases/latest/download/Hivogram-UNI-setup.exe) |
| **Rust** | Windows, lightweight version for weak PCs | [Download](https://github.com/chvdbhcx-del/hivogram-builds/releases/latest/download/Hivogram-Rust-setup.exe) |

- **Desktop** — the main version for Windows: Hivogram on the latest Telegram Desktop, up to 60 accounts, the "Inbox" feed, broadcasts and templates, [more below](#hivogram-desktop). If SmartScreen complains: "More info" → "Run anyway".
- **WEBA** — an additional version for Windows on the Telegram Web engine, [more below](#weba-apk-and-website).
- **APK** — Android on the same engine as WEBA: the same look and the same features.
- **Native** — the native Hivogram client for Android, fast and light, works in the background without Google services, [more below](#native-android).
- **Website** — iPhone: open in Safari → "Share" → "Add to Home Screen".
- **UNI** — the native Windows version on the Unigram engine, [more below](#unigram-version). One-click installer: run `setup.exe` and click "Yes" once, the certificate and the package install themselves.
- **Rust** — Hivogram Lite, a separate lightweight client that uses many times less memory, [more below](#hivogram-lite-rust).

From then on, all versions update themselves. Older builds: [all releases](https://github.com/chvdbhcx-del/hivogram-builds/releases).

<p align="center"><img src="docs/screens/desktop-allchats.png" width="100%" alt="Hivogram on Windows: all chats of all accounts in one list"></p>

<p align="center"><img src="docs/screens/grid-desktop-main.png" width="100%" alt="PC: Inbox, All chats, Broadcast, Auto-replies"></p>

<p align="center"><img src="docs/screens/grid-phone-main.png" width="100%" alt="Phone: Android chats and Inbox, iPhone All chats and a chat"></p>

<sub>Screenshots are in demo mode, accounts and chats are made up. PC: window 1440×900. Phone: screen 390×844. Updated 20.12.2026.</sub>

## Who it is for

For people who run many accounts at once: sales and support, agencies and SMM, shops, arbitrage, community managers. Instead of a dozen Telegram Desktop windows, endless switching and missed messages, you get one app where you see everything at once.

Inside is real Telegram: chats, files, voice messages, round videos, stickers, bots, folders and profiles work as in the regular client, look the same and have the same animations. The Telegram keys are already built in: install it, sign in by QR code or phone number, and start working.

## What Hivogram adds to Telegram

Everything the official Telegram apps do not have, in one list. Where a feature is not in every version, the versions are listed in brackets: **WEBA** (together with APK and the website), **Native**, **UNI**, **Rust**, **Desktop**. No note means all versions.

### Many accounts

- **Up to 60 accounts in one window** (50 in Rust) instead of Telegram's three. On the left is the account rail: avatar, its own color, unread counter. `Ctrl+1…9` opens the account you need, `Ctrl+Tab` cycles through them (WEBA). Drag to change the order (Desktop).
- **"Inbox"**: new messages from all accounts in one feed. Each card is labeled with the account and the chat. You can reply right from it, mark it as read or snooze it for an hour. Rules filter out the rest: muted chats, channels, groups without a mention. Desktop also has "Tracked" people and "Hidden" chats.
- **"All chats"**: chats of all accounts in one list by time. The list is on the left, the chat in its own account is on the right. Filters by accounts, labels, statuses and "Waiting for a reply longer than N minutes" (WEBA, Native, UNI, Rust).
- **Search across all accounts at once**, with results grouped by account (WEBA, Native, Rust).
- **Sleep mode**: accounts you are not using right now are unloaded from memory, but they remember their chats and counters. Every minute, a few sleeping accounts wake up in turn and fetch new messages, so you learn about messages on sleeping accounts right away. The open account, an account with a call or a broadcast, and accounts marked "Don't sleep" stay awake. That is why the window neither slows down nor crashes even with 60 accounts.
- **Accounts do not interfere with each other**: each has its own storage and its own process. If one hangs, the others keep working, and Hivogram reloads only that one. Each account can have its own SOCKS5 or HTTP proxy (WEBA).
- **Account groups**: "Sales", "Support", "Personal", each with its own notifications, sound and quiet hours by day of the week (WEBA, Native, Rust).
- **Shared settings**: theme, language, font, animations and notifications change once for all accounts.
- **"Personal chats only"** in the account menu: the counter and notifications cover personal chats only, without groups and channels.
- **Notifications labeled with the account** and a reply right from the popup, plus a shared counter on the taskbar icon (WEBA, UNI, Rust, Desktop).

<p align="center"><img src="docs/screens/grid-desktop-accounts.png" width="100%" alt="Sleep mode and settings for all accounts"></p>

### Calls

- **Calls to any account**, not only the open one. Someone calls "Кофейня" while "Офис" is open: a card "Incoming call to Кофейня" appears at the top with "Answer" and "Decline" buttons, and answering switches the account by itself. A minimized call stays as a green bar with a timer (WEBA, Rust).
- **"Calls" tab**: calls of all accounts in one list, with missed calls shown separately (Native, Rust).

<p align="center"><img src="docs/screens/grid-phone-calls.png" width="100%" alt="Calls: to another account, incoming, conversation, call bar"></p>

On iPhone you hear the call while Hivogram is open: iOS does not let websites ring from the background.

### Broadcasts

- **Broadcasts now, later and every day**, without the sender's name. Chats are saved as sets or collected from a Telegram folder, and then you pick a set with one tap.
- **Works with the computer off**: daily messages are scheduled in advance in Telegram's scheduled messages for a week ahead, and Telegram itself sends them. With Premium, the broadcast is set up as a repeating one right on the server.
- **Protects the account from a ban**: one chat at a time with a 3–5 second pause, waiting when Telegram asks you to wait, and a stop with an explanation if Telegram considers the account a spammer. An interrupted send resumes from the same place, with no duplicates.
- **"Broadcast log · all accounts"**: for each chat you see whether the message arrived and why not, with a separate errors menu.
- **"Broadcast by list"**: to a list of phone numbers, with photos and formatting. Numbers without Telegram are saved to a .txt file (WEBA, Native, Rust, Desktop).

### Working with customers

- **Reply templates**: type `/` in the input field and pick a template. The name of the person you are talking to, the account, the date and the time are filled in. One shared library for all accounts or only for selected ones (WEBA, Native, UNI, Rust).
- **Dialog statuses**: "Urgent", "Open", "Waiting for customer", "Done" and your own with any colors. The list is sorted by how important a reply is and split into groups. The status shows as a dot or a word next to the time. Statuses are set automatically: the customer writes — "Open", you reply — "Waiting for customer" (WEBA, Native, UNI, Rust).
- **Labels and notes**: colored tags on chats ("VIP", "Paid") and a note about the contact, visible only to you. You can filter by labels (WEBA, Native, UNI, Rust).
- **Reminders and reply time**: "Remind me in an hour" brings the chat back at the right moment, the card shows how long the customer has already been waiting, and the settings have weekly statistics by account (WEBA, Rust).
- **Telegram Business on all accounts**: business hours, greeting and "away" message are set for all accounts at once. With Premium, Telegram itself replies. Without Premium, Hivogram replies while it is open (WEBA, Native, UNI, Rust).
- **"By time" auto-reply**: for example, from 19:00 to 09:00 your text goes to a customer while you are offline. The time and the text are configurable (WEBA, Native, Rust, Desktop; coming soon in UNI).
- **"AI replies"** (off by default): a bot answers people in private chats from your knowledge base, using your own key (OpenAI, Claude, Gemini, OpenRouter, Groq, DeepSeek and others, the service is detected from the key). It says honestly that it is an AI. What it does not know, it hands over to you and goes quiet. There is a pause for each account and chat, a log and a daily reply limit (WEBA on Windows, Native, Rust, Desktop; coming soon in UNI).
- **AI assistant**: "Draft reply" in the input field and "Chat summary", sent only on your click (WEBA, Native, Rust).
- **Translation of messages and chats without Premium**, with the option to connect your own DeepL, Google or LibreTranslate (WEBA).
- **"Read all"** for an account (WEBA, Desktop) and **"Archive all"** for an account or a folder (WEBA).

<p align="center"><img src="docs/screens/grid-desktop-status.png" width="100%" alt="Statuses on PC: list, sorting, chat status and labels, editor"></p>

<p align="center"><img src="docs/screens/grid-phone-status.png" width="100%" alt="Statuses on phone: list, sorting, chat status, editor"></p>

### Privacy

- **No ads**: Telegram's sponsored posts in channels are removed on all accounts.
- **Ghost mode** (off by default): read without a read receipt, stay "offline", hide "typing…", view stories unnoticed (WEBA, Native, Rust).
- **Deleted and edited messages** stay with you marked "deleted", and an edited message shows its edit history (WEBA, Native, Rust, Desktop).
- **App password** and **hidden accounts** under a separate password. Without it, they are not visible anywhere (WEBA, Native, Rust).
- **Telegram ID** in anyone's profile, a click copies it.
- **Signed updates**: the app checks for them every hour and installs only those signed with the Hivogram key.

### Conveniences

- **Voice message transcription without Premium** (Rust, Desktop).
- **A click on a phone number** in a message opens a chat with that person, a right click opens the menu "Copy number", "Add to contacts" (WEBA).
- **Faster file uploads and downloads** (WEBA).
- **Bot Mini Apps** in a separate window on Windows, bot buttons as neat capsules (WEBA, Rust).

### Coming soon

- **Auto follow-up**: if a new customer stays silent for a day, Hivogram reminds them with your message.

## Versions

### Hivogram Desktop

**Desktop** is the main version. Hivogram for Windows on the latest Telegram Desktop: the same familiar Telegram for PC, with its speed, look and animations, plus Hivogram's multi-account support.

<p align="center"><img src="docs/screens/grid-desktop-tdesktop.png" width="100%" alt="Hivogram Desktop: Inbox, the Settings screen, new broadcast, broadcast log, templates from the chat menu, sleep mode, person tracking, deleted messages and edit history"></p>

<sub>Renders of the Desktop interface made from its real windows, accounts and chats are made up. Window 1440×900, dark theme.</sub>

### WEBA, APK and website

**WEBA, APK and website** is an additional version on the Telegram Web engine: Windows, Android and iPhone look the same and do the same things.

<p align="center"><img src="docs/screens/grid-desktop-weba.png" width="100%" alt="WEBA: broadcast log of all accounts, AI replies, By time auto-reply, deleted and edited messages"></p>

<sub>Screenshots are in demo mode, accounts and chats are made up. Window 1440×900, dark theme.</sub>

### Native Android

**Native** is a separate Android client based on the official Telegram for Android. It runs as fast and smoothly as regular Telegram on a phone and does not depend on Google services: notifications arrive on phones without them too. It installs alongside the APK version.

<p align="center"><img src="docs/screens/grid-phone-native.png" width="100%" alt="Native Android: Inbox, All chats, Broadcast, Autoreplies, statuses and labels, calls, templates, settings"></p>

### Unigram version

**UNI** is a Windows build on the [Unigram](https://github.com/UnigramDev/Unigram) engine: a native Windows app (not browser-based), fast and economical with memory, with an interface in the spirit of Windows 11.

<p align="center"><img src="docs/screens/grid-desktop-unigram.png" width="100%" alt="Unigram version: Inbox, All chats, Broadcast, Autoreplies, list by importance, chat status and labels, status editor, settings"></p>

<sub>Accounts, chats and conversations in the screenshots are made up. Window 1440×900, dark theme.</sub>

### Hivogram Lite (Rust)

**Rust** is a lightweight client for Windows, written in Rust. There is no browser inside, so it uses many times less memory and runs fine on weak and office PCs.

<p align="center"><img src="docs/screens/lite/desktop-lite.png" width="100%" alt="Hivogram Lite: accounts on the left, list by reply importance, group chat"></p>

<p align="center"><img src="docs/screens/grid-desktop-lite.png" width="100%" alt="Hivogram Lite: Inbox, All chats, Broadcast, Autoreplies, chat status and labels, Calls, settings, voice chat"></p>

<sub>Accounts, chats and conversations in the screenshots are made up. Window 1440×900, dark theme.</sub>

## Limitations

<details>
<summary>What to know before you start</summary>

- **All versions:** Hivogram is an unofficial client built on Telegram's open source code. Telegram may treat broadcasts, auto-replies and auto-repeat as spam and limit the account: write to people who expect your messages, and start with small limits.
- **Versions differ:** where a feature is not everywhere, the list above says in brackets which versions have it.
- **iPhone:** the site does not run in the background, so notifications, calls, auto-replies and auto-repeat work while Hivogram is open.

</details>

## The Hivo family

All Hivo clients share one look: a honeycomb hexagon with the messenger’s symbol.

<table><tr>
<td align="center" width="25%"><a href="#"><img src="docs/brand/hivogram.png" width="72" alt="Hivogram"><br><b>Hivogram</b></a><br><sub>Telegram client · <b>this one</b></sub></td>
<td align="center" width="25%"><a href="https://github.com/chvdbhcx-del/gemspaceallinone"><img src="docs/brand/hovi.png" width="72" alt="Hivo Space"><br><b>Hivo Space</b></a><br><sub>GemSpace client</sub></td>
<td align="center" width="25%"><a href="https://github.com/chvdbhcx-del/maxpatcher"><img src="docs/brand/hivomax.png" width="72" alt="Hivo Max"><br><b>Hivo Max</b></a><br><sub>Max client</sub></td>
<td align="center" width="25%"><a href="https://github.com/chvdbhcx-del/whatsaihelper"><img src="docs/brand/hivowa.png" width="72" alt="Hivo WA"><br><b>Hivo WA</b></a><br><sub>WhatsApp client</sub></td>
</tr></table>

## License

GPL-3.0-or-later. Hivogram Lite is MIT.
