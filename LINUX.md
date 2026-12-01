# HOTD4 Special on x86-64 Linux

Extract **HOTD4SP-Local-Builder-v1.1.12-linux.1.zip**. The Linux builder uses Python 3.11 or newer, SDL2, OpenGL and OpenAL. On Ubuntu 24.04 or a current Debian release:

```sh
sudo apt install build-essential cmake ninja-build python3 python3-pyelftools python3-capstone libgl-dev libsdl2-dev libopenal-dev zlib1g-dev
python3 tools/build_linux.py --dump "/path/to/hotd4sp" --output "$HOME/Games/HOTD4 Special"
```

Use your own supported extracted arcade dump. The builder discovers the functions in the stripped Special executable. This takes longer on the first build. The installed game keeps a local copy of the arcade data. Use `--validate-only` to check the dump or `--jobs 2` to limit compiler workers.

Open **Play HOTD4 Special** in the installation folder. To add it as a non-Steam game, select that file as a native Linux program. The preview starts Arcade directly at the cabinet canvas size of 1024×768.

- Use **5** for a credit, **1** or **Enter** to start, left click to shoot and right click to reload. **Esc** exits Arcade.
- Edit `hotd4sp/elf/lindbergh.ini` in the installation for graphics, sound and controls. The cabinet save is `lindbergh_nvram.bin` in the installation root.
- Set `gamepad = 1` for SDL gamepad aiming. Either stick aims, **RT / A** shoots, **X / LB** reloads, **Menu / Start** joins and **L3** inserts a credit.

Build into the same Linux installation directory to reuse your settings and cabinet save.
