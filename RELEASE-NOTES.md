# HOTD4 Special native Linux preview 1

Build and run HOTD4 Special Arcade directly on x86-64 Linux. The builder checks the user's extracted arcade dump and compiles locally with SDL2, OpenGL and OpenAL. The installed **Play HOTD4 Special** script starts the game without Wine or PowerShell.

- Use the mouse and keyboard or enable SDL gamepad aiming in the installed `lindbergh.ini`.
- The installation keeps its settings and cabinet save on subsequent builds.

The preview uses the 1024×768 arcade canvas. Setup analyzes the stripped executable on the first build and reuses the result on subsequent builds.

See [Linux setup](https://github.com/davidptrssvea/HOTD-4-Special-recomp/blob/v1.1.12-linux.1/LINUX.md) for dependencies, installation, settings and controls.
