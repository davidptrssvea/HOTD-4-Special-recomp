# HOTD4 Special v1.1.24-beta.1

This optional Windows test build investigates a report that Malwarebytes quarantined **Play HOTD4 Special.exe** while returning from Settings. The cause is still unconfirmed.

The launcher skips unchanged settings and library registrations, avoids opening the library lock when nothing changed, and closes image files after loading them.

## How to test

1. Keep Malwarebytes real-time protection enabled. Download **HOTD4SP-Local-Builder-v1.1.24-beta.1.zip** below and extract it to a new writable folder.
2. Run **Setup.cmd** with your own supported **hotd4sp** arcade dump. Choose a separate portable installation folder. Leave your stable installation in place.
3. Open **HOTD4SP_Recomp\Play HOTD4 Special.exe**. Go to Settings, open Graphics/Inputs, then go back twice without changing anything.
4. Please report whether the alert returns, along with your Windows and Malwarebytes versions. If a file is quarantined, leave it there and share the detection report with personal details removed.

The stable updater skips this preview. Game data is not included.
