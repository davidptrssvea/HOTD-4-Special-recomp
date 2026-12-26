# HOTD4 Special v1.1.25

Windows Setup can now retry an installation that previously copied read-only files. This fixes a reproducible cause of the "Permission denied" failure reported in [HOTD4 #21](https://github.com/davidptrssvea/HOTD4-recomp/issues/21).

- Identical read-only copies are left in place. Changed files are staged before replacement.
- If replacement fails, Setup preserves the previous file and restores its read-only attribute.
- The original arcade files stay untouched. Missing source files or a destination that denies write access still require attention.

If Setup previously stopped while copying game data, extract the new Local Builder ZIP and run **Setup.cmd** against the same installation folder with your original extracted files. No reinstall is needed for a working game.

This is a Windows builder update. No game files are included.
