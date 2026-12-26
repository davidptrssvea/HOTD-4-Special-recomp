# HOTD4 Special v1.1.24

Windows Setup now repairs an OpenXR cache missing the platform definitions header or containing empty SDK files. Optional VR builds use the verified MSYS2 1.1.62-1 archive even when the SDK is absent from the package index.

Setup also checks for empty SDL runtime files. If desktop startup fails with 0xC0000142, hotd4sp-last-run.log now records local SDL file sizes and versions. For a fresh tool cache, run Setup.cmd -RepairTools and choose your existing installation folder.

The Local Builder ZIP contains no game files.
