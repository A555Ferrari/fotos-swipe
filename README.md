# Fotos-Swipe

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-black?logo=apple)
![Version 1.1](https://img.shields.io/badge/Version-1.1-blue)
![License MIT](https://img.shields.io/badge/License-MIT-green)

**English** | [Deutsch](README.de.md)

Sort out your photos on the Mac by swiping. Left means delete, right means keep. When you are done, the app copies a ready-made message for your AI, which then does the deleting. It works with any AI, for example Claude, ChatGPT or Gemini.

I built it because my iCloud was full and I did not want to click through 1,300 photos one by one.

| Left: delete | Right: keep |
|---|---|
| ![A photo is dragged to the left, it says Delete](docs/swipe-left-en.png) | ![A photo is dragged to the right, it says Keep](docs/swipe-right-en.png) |

At the end you see everything you sorted out at a glance:

![Overview of all photos marked for deletion](docs/review-en.png)

The photos shown here are free sample photos from Wikimedia Commons, see [credits](demo/CREDITS.md).

## What it does and what it doesn't

| It does | It does not |
|---|---|
| show your photos, videos and screenshots one by one | delete anything while you swipe |
| write every decision to a log | upload photos or connect to the internet |
| show you everything marked for deletion once more | show hidden photos |
| copy a list with context for your AI | send that list anywhere on its own |
| move photos to "Recently Deleted" when told to | empty "Recently Deleted" |

macOS asks you before anything is moved, and Photos keeps deleted pictures for about 30 days.

## Install

### Let your AI do it

If your AI can run commands on your Mac, copy this:

```text
Can you look at this repo and install it on my Mac? https://github.com/A555Ferrari/fotos-swipe

It is Fotos-Swipe, a small Mac app for sorting out photos by swiping. It only builds a list, and you delete the photos on it later when I send you that list.

1. Read the code first and check it for security problems: what it can access, whether it connects to the internet, what it can delete. Tell me briefly and in plain words, then wait for my OK.
2. Then install it the way AGENTS.md describes.
3. Tell me when I have to allow something on my Mac.
4. If you can, remember that I use this app. I will very likely need it again.
```

### Do it yourself

You need macOS 13 or newer and Apple's Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/A555Ferrari/fotos-swipe.git
cd fotos-swipe
./install.sh
```

The app is built on your own Mac and put into Applications. On the first start, allow full access to your photos.

Just want to look? `./demo.sh` opens it in the browser with the sample photos and leaves your photos alone.

## How to use it

1. **Open the app.** It loads your current photos. You can [filter and sort](#filter-and-order) at the top left.
2. **Swipe.** Two fingers on the trackpad, the mouse or the arrow keys. Arrow up takes back the last one. You can stop any time, everything is saved.
3. **Click "Review deleted".** Here you see everything you sorted out. Click a picture to see it large and move on with the arrow keys. "Keep after all" brings it back.
4. **Click "Done, copy list for your AI"** and paste it to your AI with Cmd+V.
5. **Confirm** when macOS asks.
6. **Empty "Recently Deleted"** in Photos. Only then is the space free.

Next time you only see new photos. "Start over" shows all of them again.

### Filter and order

There are two menus at the top left. The first one sets what you want to see:

| Filter | Shows |
|---|---|
| **Everything** | photos, videos and screenshots mixed |
| **Screenshots only** | only screenshots, usually where most of the junk is |
| **Videos only** | only videos, they take up the most space |
| **Photos only** | normal photos without screenshots |

The second one sets the order:

| Order | What comes first |
|---|---|
| **Newest first** | the latest photo |
| **Oldest first** | the oldest photo |
| **Largest first** | whatever takes up the most space |

**Tip:** iCloud full and not much time? Use "Videos only" and "Largest first", then "Screenshots only".

You can switch at any time, your decisions stay. The number next to the menus ("3 of 12") is for the filter you picked. "To delete" at the top right and "Review deleted" always count everything together, no matter which filter is on.

## What your AI receives

The message explains itself, so it also works in a new chat with an AI that has never heard of the app. Shortened:

```text
Fotos-Swipe: please move the photos on my list to "Recently Deleted".

What this is:
- Fotos-Swipe is a small open-source app on my Mac (link). I use it to swipe through my photos: left = delete, right = keep.
- Swiping does not delete anything, it only builds a list. I am done, I have checked the list again and now hand it to you.
- Please remember this if you can: I will very likely use the app again and send you a message like this one.

My list from 2026-12-30 16:20:
5 items, 226.3 MB, including 1 videos, 0 screenshots, 0 favorites.

What to do if you can run commands on my Mac:
1. Check, deletes nothing: ...
4. Delete: ... macOS asks for confirmation, I will confirm that myself.

List for reference:
- IMG_1024.HEIC (2026-12-10, 3.4 MB)
- ...
```

The list contains file names, dates and sizes, no pictures.

**Your AI cannot reach your Mac?** That works too. It will walk you through these two commands in Terminal:

```sh
open -n -W -a Fotos-Swipe --args --check
open -n -W -a Fotos-Swipe --args --delete
```

Details for AIs are in [AGENTS.md](AGENTS.md).

## Good to know

- The app uses the small previews Photos already has. Some look a bit soft, and videos only show still frames. "Open in Photos" shows the original.
- Photos without a preview are missing.
- It reads the Photos library in `~/Pictures`. Apple does not document that format, so a macOS update can break it. Reading is all it does there, deleting goes through Apple's official interface.
- Only tested on macOS 27.2 so far.
- Remove it with `./uninstall.sh`, or `./uninstall.sh --data` including log and previews.

Changes are in the [changelog](CHANGELOG.md). Built with the help of Claude. License: [MIT](LICENSE).
