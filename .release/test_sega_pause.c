/* Compile with the desktop include paths, -DSDL_MAIN_HANDLED
 * -DRECOMP_GUEST_BASE=1 -O2 -flto -lSDL2. No arcade resources needed. */
#undef NDEBUG
#include <assert.h>
#include "hle_segaapi.c"

static uint8_t samples[48000 * 4 + 16];
uint8_t *g_guest_base = samples;
HostSettings *settings(void)
{
    static HostSettings state = {.volume = 100};
    return &state;
}

static double position(SegaBuf *b)
{
    LOCK();
    double current = b->pos;
    UNLOCK();
    return current;
}

int main(void)
{
    SDL_SetMainReady();
    SDL_setenv("SDL_AUDIODRIVER", "dummy", 1);
    SDL_setenv("SDL_AUDIO_DRIVER", "dummy", 1);
    segaapi_pause_output(1);
    segaapi_pause_output(0);
    SegaBuf idle = {.playing=1, .paused=1, .pos=123, .data=16, .size=4096};
    SegaBuf stream = {.playing=1, .looping=1, .data=16, .size=48000*4,
                      .chans=2, .rate=48000, .format=0x20, .next=&idle};
    g_bufs = &stream;
    open_output();
    assert(output_device);
    for (int i = 0; i < 10; ++i) {
        double previous = position(&stream);
        for (int n=0; n<200 && previous==position(&stream); ++n) SDL_Delay(2);
        segaapi_pause_output(1);
        double frozen = position(&stream);
        assert(previous != frozen);
        SDL_Delay(65);
        assert(position(&stream) == frozen);
        assert(position(&idle) == 123 && idle.paused);
        segaapi_pause_output(0);
    }
    SDL_CloseAudioDevice(output_device);
    SDL_DestroyMutex(g_lock);
    SDL_Quit();
    puts("PASS streaming cursor freezes and resumes, paused voices stay paused");
}
