<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">8-Bit RPG Creator</h1>

*8-Bit RPG Creator* (2014) by Scott Cawthon lets you put together a role-playing game in the style
of the eighties, and play it. This runs the Windows version on Linux with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `8-Bit RPG Creator.7z`. It is not in the git repository; the zip version of this
project has it, unpacked, in the folder `Game`.

| File | SHA-256 |
| --- | --- |
| `8-Bit RPG Creator.exe` | `91f148a59ae6d949d7fb4dc2e0b93ade2eebccc34162678802ce43c7115689dc` |

Also about 0.4 GB of disk space.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/eight-bit-rpg-creator -- install ~/Downloads/"8-Bit RPG Creator.7z"
nix run github:KaleniG/eight-bit-rpg-creator
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.eight-bit-rpg-creator = {
  url = "github:KaleniG/eight-bit-rpg-creator";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.eight-bit-rpg-creator.nixosModules.default ];
programs.eight-bit-rpg-creator.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.eight-bit-rpg-creator.homeManagerModules.default ];
programs.eight-bit-rpg-creator.enable = true;
```

Rebuild, then install the game itself once:

```sh
eight-bit-rpg-creator install ~/Downloads/"8-Bit RPG Creator.7z"
```

After that, *8-Bit RPG Creator* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.eight-bit-rpg-creator = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/EightBitRPGCreator"
                      # null: ~/.local/share/eight-bit-rpg-creator
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.eight-bit-rpg-creator`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 7zip xdotool gcc libx11-dev xwayland libxrandr-dev
```

Then, in the folder with this README:

```sh
./eight-bit-rpg-creator install    # with the file or a folder behind it, if it is somewhere else
./eight-bit-rpg-creator menu       # adds it to your app menu
./eight-bit-rpg-creator            # starts it
```

## Fedora

```sh
sudo dnf install wine 7zip xdotool gcc libX11-devel xorg-x11-server-Xwayland libXrandr-devel
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine 7zip xdotool gcc libx11 xorg-xwayland libxrandr
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `7z` (or `bsdtar`) for the archive,
`xdotool`, `gcc` with the headers of X11, `Xwayland`. Then use the same three commands as for
[Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Unpack the file and start `8BitRPGCreator.exe`. Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

It is played with the mouse. Escape or Alt + F4 leaves the game.

All commands:

```
eight-bit-rpg-creator                  start the game
eight-bit-rpg-creator install [FILE]   set everything up
eight-bit-rpg-creator menu             add the game to the app menu (not needed on NixOS)
eight-bit-rpg-creator status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/eight-bit-rpg-creator`; to keep it somewhere
else, set `EIGHTBITRPGCREATOR_DIR` to that folder, or `gameFolder` on [NixOS](#nixos). To remove
everything, delete that folder and, if you used `menu`, also
`~/.local/share/applications/eight-bit-rpg-creator.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/eight-bit-rpg-creator.png`.

## How it works

The game gets a Wine folder of its own. It is not changed in any way.

**The setup** of the game has to run, because the game is packed in it. `install` opens it and says
what to click.

**Full screen.** The game switches the screen to a small resolution. With Wine's setting
`EmulateModeset`, Wine enlarges the picture instead, and the real screen stays as it is.

**While it starts,** the game shows a small window and white areas before its picture. `cover.c`, a
small program, keeps the screen black until the picture is there.

**A screen of its own.** Wine draws the enlarged picture of this game at the left edge of the
screen, but the mouse acts as if it was in the middle. So the script starts the game in an X server
of its own (`Xwayland`, in full screen), where it can move the window to the middle. This needs a
desktop with Wayland; elsewhere, the game starts without it.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/eight-bit-rpg-creator/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.

`./make-zip "8-Bit RPG Creator.7z"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
