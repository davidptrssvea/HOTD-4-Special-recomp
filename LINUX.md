# HOTD4 Special on x86-64 Linux

Download and extract [HOTD4SP-Local-Builder-v1.1.12-linux.1.zip](https://github.com/davidptrssvea/HOTD-4-Special-recomp/releases/tag/v1.1.12-linux.1). Run the builder from the extracted ZIP folder.

## Required arcade dump

Use the extracted **HOTD4 Special** arcade dump. Point `--dump` at the folder containing `elf/hod4M.elf` and the complete `fs/` data folder.

```text
hotd4sp/
├── elf/
│   └── hod4M.elf
└── fs/
```

Regular HOTD4 uses the same executable filename. The Special builder checks the SHA-256 of Special’s own executable. [HOTD4 Special executable checksum](https://github.com/davidptrssvea/HOTD-4-Special-recomp/blob/v1.1.12-linux.1/tools/elf-variants.json)

## Build on Linux

The Linux builder uses Python 3.11 or newer, SDL2, OpenGL and OpenAL. The commands below show the setup on Ubuntu or Debian.

```sh
sudo apt install build-essential cmake ninja-build python3 python3-pyelftools python3-capstone libgl-dev libsdl2-dev libopenal-dev zlib1g-dev
python3 tools/build_linux.py --dump "/path/to/hotd4sp" --output "$HOME/Games/HOTD4 Special"
```

Use your own supported extracted arcade dump. The builder discovers the functions in the stripped Special executable. This takes longer on the first build. The installed game keeps a local copy of the arcade data. Use `--validate-only` to check the dump or `--jobs 2` to limit compiler workers.

## Find the Linux launcher

After a successful build, `tools/build_linux.py` creates the executable script `Play HOTD4 Special` at the top level of the directory you passed to `--output`. The final `Build complete. Start:` line gives the full path. The `.cmd` files in the extracted ZIP are Windows launchers.

With the example output directory above, run this command to start Arcade at 1024×768.

```sh
"$HOME/Games/HOTD4 Special/Play HOTD4 Special"
```

If the `Play` file is missing, check the `--output` path and look for the build completion message. `--validate-only` checks the dump. Run the full build to create the launcher.

## Add the game to Steam

1. In the Steam desktop client on Linux, open **Games → Add a Non-Steam Game to My Library → Browse**.
2. Select `Play HOTD4 Special` inside your `--output` folder. The script has no filename extension. If the file picker filters it out, enter the full path to the script.
3. Click **Add Selected Programs**. Leave **Force the use of a specific Steam Play compatibility tool** unchecked in the shortcut’s **Properties → Compatibility**. Steam launches the script as a native Linux program.

[Steam's guide to adding non-Steam games](https://help.steampowered.com/en/faqs/view/4B8B-9697-2338-40EC)

## Controls and settings

- Use **5** for a credit, **1** or **Enter** to start, left click to shoot and right click to reload. **Esc** exits Arcade.
- Edit `hotd4sp/elf/lindbergh.ini` in the installation for graphics, sound and controls. The cabinet save is `lindbergh_nvram.bin` in the installation root.
- Set `gamepad = 1` for SDL gamepad aiming. Either stick aims, **RT / A** shoots, **X / LB** reloads, **Menu / Start** joins and **L3** inserts a credit.

Build into the same Linux installation directory to reuse your settings and cabinet save.
