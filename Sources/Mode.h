// Main queue only. A pause must survive reconnects, wake and USB events.
#pragma once
#include <stdbool.h>
typedef struct {
    bool usb, paused, sleeping, wasOnline, checkingLoss;
    unsigned long generation;
} Mode;

typedef enum { Nothing, Start, CheckLoss, Detach, Pause, Resume } Effect;

static inline void invalidate(Mode *m) {
    ++m->generation;
    m->checkingLoss = false;
}
static inline bool allowed(const Mode *m, unsigned long ticket) {
    return ticket == m->generation && m->usb && !m->paused && !m->sleeping;
}
static inline Effect attach(Mode *m, bool present) {
    if (m->usb == present) return Nothing;
    invalidate(m);
    m->usb = present;
    m->wasOnline = false;
    if (m->sleeping || m->paused) return Nothing;
    return present ? Start : Detach;
}
static inline Effect sleepChanged(Mode *m, bool sleeping, bool present) {
    if (sleeping == m->sleeping) return attach(m, present);
    invalidate(m);
    m->wasOnline = false;
    m->usb = present;
    m->sleeping = sleeping;
    return allowed(m, m->generation) ? Start : Nothing;
}
static inline Effect userMode(Mode *m, bool pause) {
    invalidate(m);
    m->paused = pause;
    m->wasOnline = false;
    return pause ? Pause : Resume;
}
static inline Effect observed(Mode *m, bool online, bool settled) {
    if (m->sleeping || !m->usb || m->paused) return Nothing;
    if (online) {
        m->wasOnline = true;
        m->checkingLoss = false;
    } else if (m->wasOnline) {
        if (!m->checkingLoss) {
            m->checkingLoss = true;
            return CheckLoss;
        }
        if (settled) return userMode(m, true);
    }
    return Nothing;
}
