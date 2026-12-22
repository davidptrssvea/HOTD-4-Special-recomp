"""Exercise the actual Special damage hook with stand-ins for the guest CPU and SDL."""
import os
from pathlib import Path
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
runtime = root / "source/lindberghrecomp/src/runtime"
home = root / "source/games/hotd4sp/src/special_home.h"
stub = r"""
#include <assert.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include "gameplay_options.h"

typedef struct { uint32_t eax, esp; } CPU;
typedef int SDL_atomic_t;
#define SDL_AtomicSet(ptr, value) (*(ptr) = (value))
enum { GAME_MANAGER = 0, PLAYER_MANAGER = 4, MANAGER = 300 };
static uint32_t mem[1024];
#define rd32(a) mem[(a)/4]
#define wr32(a,v) (rd32(a)=(v))
#define RET(v) do { c->eax=v; return; } while(0)
#define push32(c,v) ((void)0)

static int primary, dual, invulnerable, lethal, prompts;
static int host_solo_player(void) { return primary; }
static int host_gun2_state(void *a,void *b) { return dual; }
void host_special_continue(void) { ++prompts; }
void L_080C1396(CPU *c) {
    if (invulnerable) { c->eax=0; return; }
    lethal = --rd32(c->eax+0x40) == 0;
    c->eax=1;
}
"""
checks = r"""
int main(int argc, char **argv) {
    gameplay_options_load();
    int free_play=atoi(argv[1]);
    assert(gameplay_special_home_mode() && gameplay_free_play()==free_play);
    primary=atoi(argv[2]);
    dual=atoi(argv[3]);
    wr32(GAME_MANAGER,100);
    wr32(100+0x34,9);
    wr32(PLAYER_MANAGER,MANAGER);
    wr32(MANAGER+0x34,500);
    wr32(MANAGER+0x38,700);
    wr32(500+0x38,3);
    wr32(700+0x38,3);
    wr32(MANAGER+0x3c,100);
    wr32(MANAGER+0x40,100);
    assert(home_update(MANAGER));
    int total=3*(1+dual);
    for (int round=0; round<(free_play?100:1); ++round) {
        assert(home_lives[primary]==3 && home_lives[primary^1]==(dual?3:0));
        for (int hit=1; hit<=total; ++hit) {
            CPU c={MANAGER,1000};
            int before=home_hud_snapshot();
            invulnerable=1;
            h_home_damage(&c);
            assert(home_hud_snapshot()==before && prompts==round);
            c.eax=MANAGER;
            invulnerable=0;
            h_home_damage(&c);
            assert(lethal==(!free_play && hit==total));
            int refill=free_play && hit==total;
            assert(prompts==round+refill);
            assert(home_lives[0]+home_lives[1]==(refill?total:total-hit));
            if (refill) {
                assert(rd32(MANAGER+0x40)==100 && home_hud==home_hud_snapshot());
                assert(rd32(500+0x38)==3 && rd32(700+0x38)==3);
            }
        }
    }
    printf("Home FreePlay=%d P%d dual=%d continues=%d\n",free_play,primary+1,dual,prompts);
}
"""

if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as work:
        folder = Path(work)
        source = folder / "test.c"
        text = home.read_text(encoding="utf-8")
        source.write_text(stub + text[:text.index("static void h_home_life_sprite")] + checks, encoding="utf-8")
        exe = folder / "test.exe"
        subprocess.run(["gcc", "-std=gnu11", "-I", runtime, source, runtime / "gameplay_options.c", "-o", exe], check=True)
        (folder / "special-home-mode.txt").write_text("1")
        for free in ("0", "1"):
            (folder / "arcade-free-play.txt").write_text(free)
            for primary in ("0", "1"):
                for dual in ("0", "1"):
                    subprocess.run([exe, free, primary, dual], cwd=folder, check=True,
                                   env=dict(os.environ, HOTD4_SETTINGS_DIR=work))