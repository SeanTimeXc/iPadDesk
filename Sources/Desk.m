// Menu bar controller. All changes to the session state run on the main queue.
#import "Sidecar.h"
#import "Mode.h"

static NSString *L(NSString *key) {
    return [NSBundle.mainBundle localizedStringForKey:key value:key table:nil];
}

// Resolve SMAppService at runtime to support building with older Command Line Tools.
@protocol LoginItem <NSObject>
+ (id)mainAppService;
- (NSInteger)status;
- (BOOL)registerAndReturnError:(NSError **)error;
- (BOOL)unregisterAndReturnError:(NSError **)error;
@end
static id<LoginItem> loginItem(void) {
    if (!dlopen("/System/Library/Frameworks/ServiceManagement.framework/ServiceManagement", RTLD_LAZY|RTLD_LOCAL)) return nil;
    Class<LoginItem> type = NSClassFromString(@"SMAppService");
    if (![type respondsToSelector:@selector(mainAppService)]) return nil;
    return [type mainAppService];
}
static void later(double delay, dispatch_block_t block) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), block);
}

@interface Desk : NSObject <NSApplicationDelegate, NSMenuDelegate> {
    NSStatusItem *bar;
    NSMenuItem *status, *login, *pauseItem, *pairItem, *resumeItem;
    id<PadService> sc;
    id<LoginItem> startup;
    NSUserDefaults *prefs;
    NSString *usbKey, *displayKey;
    Mode mode;
    IONotificationPortRef port;
    io_iterator_t added, removed;
    unsigned long usbEvent, screenEvent, inflight, lossEvent;
    unsigned mirrorTries;
    BOOL screenSleeping, systemSleeping, locked, changing, pendingDetach;
}
- (void)usbNotice;
- (void)tryOnce:(unsigned)step ticket:(unsigned long)ticket;
@end

static void drain(void *context, io_iterator_t iterator) {
    io_service_t object;
    while ((object = IOIteratorNext(iterator))) IOObjectRelease(object);
    if (context) [(__bridge Desk *)context usbNotice];
}

@implementation Desk
- (void)report:(NSString *)message {
    status.title = message;
    bar.button.title = mode.paused ? @"iPad ‖" : @"iPad";
    bar.button.toolTip = message;
    BOOL ready = sc && port && added && removed;
    pairItem.enabled = ready && !displayKey;
    pauseItem.enabled = ready && displayKey && !mode.paused;
    resumeItem.enabled = ready && displayKey;
}
- (NSMenuItem *)add:(NSString *)title action:(SEL)action {
    NSMenuItem *entry = [bar.menu addItemWithTitle:title action:action keyEquivalent:@""];
    entry.target = self;
    return entry;
}
- (void)menuWillOpen:(NSMenu *)menu {
    NSInteger state = [startup status];
    login.state = state == 1 ? NSControlStateValueOn : NSControlStateValueOff;
    login.title = state == 2 ? L(@"login.settings") : L(@"login");
    login.enabled = startup != nil;
}
- (void)toggleLogin {
    if ([startup status] == 2) {
        [NSWorkspace.sharedWorkspace openURL:[NSURL URLWithString:@"x-apple.systempreferences:com.apple.LoginItems-Settings.extension"]];
        return;
    }
    BOOL ok = [startup status] == 1 ? [startup unregisterAndReturnError:NULL] : [startup registerAndReturnError:NULL];
    if (!ok) [self report:L(@"login.error")];
}
- (void)settings {
    [NSWorkspace.sharedWorkspace openURL:[NSURL URLWithString:@"x-apple.systempreferences:com.apple.Displays-Settings.extension"]];
}
- (void)quit { [NSApp terminate:nil]; }
- (void)forget {
    if (([startup status] == 1 || [startup status] == 2) && ![startup unregisterAndReturnError:NULL]) {
        [self report:L(@"login.remove")];
        return;
    }
    invalidate(&mode);
    [prefs removeObjectForKey:@"Pair"];
    [prefs removeObjectForKey:@"Paused"];
    [self quit];
}

// Confirm the active iPad with the user. The modal panel runs a nested event loop,
// so verify both identities again before storing anything.
- (BOOL)confirmPair:(NSString *)name {
    NSAlert *confirm = [NSAlert new];
    confirm.messageText = L(@"pair.title");
    confirm.informativeText = [NSString stringWithFormat:L(@"pair.details"), name];
    [confirm addButtonWithTitle:L(@"pair.accept")];
    [confirm addButtonWithTitle:L(@"cancel")];
    return [confirm runModal] == NSAlertFirstButtonReturn;
}
- (void)pair {
    if (!sc || displayKey) return;
    NSArray *keys = ipadKeys();
    id<PadTarget> device = candidate(keys, [sc connectedDevices]);
    if (!device || !displayFor(sc, device)) {
        [self report:L(@"pair.required")];
        return;
    }
    NSString *digestKey = deviceKey(device);
    if (![self confirmPair:device.name]) return;
    NSArray *now = ipadKeys();
    id current = candidate(now, [sc connectedDevices]);
    if (![now isEqual:keys] || ![deviceKey(current) isEqual:digestKey] || !displayFor(sc, current)) {
        [self report:L(@"pair.changed")];
        return;
    }
    usbKey = keys.firstObject;
    displayKey = digestKey;
    [prefs setObject:@{@"usb":usbKey, @"display":displayKey} forKey:@"Pair"];
    [self resume];
}

- (void)applicationDidFinishLaunching:(NSNotification *)note {
    bar = [NSStatusBar.systemStatusBar statusItemWithLength:NSVariableStatusItemLength];
    bar.menu = [NSMenu new];
    bar.menu.delegate = self;
    bar.menu.autoenablesItems = NO;
    status = [self add:L(@"checking") action:NULL];
    status.enabled = NO;
    [bar.menu addItem:NSMenuItem.separatorItem];
    pairItem = [self add:L(@"pair") action:@selector(pair)];
    resumeItem = [self add:L(@"resume") action:@selector(resume)];
    pauseItem = [self add:L(@"pause") action:@selector(pause)];
    [self add:L(@"settings") action:@selector(settings)];
    [bar.menu addItem:NSMenuItem.separatorItem];
    login = [self add:L(@"login") action:@selector(toggleLogin)];
    [self add:L(@"forget") action:@selector(forget)];
    [self add:L(@"quit") action:@selector(quit)];
    prefs = NSUserDefaults.standardUserDefaults;
    NSDictionary *pair = [prefs dictionaryForKey:@"Pair"];
    if ([pair[@"usb"] isKindOfClass:NSString.class] && [pair[@"usb"] length] == 44 &&
        [pair[@"display"] isKindOfClass:NSString.class] && [pair[@"display"] length] == 44) {
        usbKey = pair[@"usb"];
        displayKey = pair[@"display"];
        mode.paused = [prefs boolForKey:@"Paused"];
    }
    startup = loginItem();
    sc = service();
    if (!sc) {
        [self report:L(@"unsupported")];
        return;
    }
    port = IONotificationPortCreate(0);
    if (!port) { [self report:L(@"usb.unavailable")]; return; }
    IONotificationPortSetDispatchQueue(port, dispatch_get_main_queue());
    if (IOServiceAddMatchingNotification(port,kIOFirstMatchNotification,IOServiceMatching("IOUSBHostDevice"),drain,(__bridge void *)self,&added) ||
        IOServiceAddMatchingNotification(port,kIOTerminatedNotification,IOServiceMatching("IOUSBHostDevice"),drain,(__bridge void *)self,&removed)) {
        [self report:L(@"usb.listen")];
        return;
    }
    drain(NULL, added); drain(NULL, removed);
    NSNotificationCenter *workspace = NSWorkspace.sharedWorkspace.notificationCenter;
    for (NSString *name in @[NSWorkspaceWillSleepNotification, NSWorkspaceDidWakeNotification,
           NSWorkspaceScreensDidSleepNotification, NSWorkspaceScreensDidWakeNotification,
           NSWorkspaceSessionDidBecomeActiveNotification, NSWorkspaceSessionDidResignActiveNotification]) {
        [workspace addObserver:self selector:@selector(power:) name:name object:nil];
    }
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(screens:) name:NSApplicationDidChangeScreenParametersNotification object:nil];
    for (NSString *name in @[@"com.apple.screenIsLocked", @"com.apple.screenIsUnlocked"]) {
        [NSDistributedNotificationCenter.defaultCenter addObserver:self selector:@selector(power:) name:name object:nil];
    }
    if (displayKey) {
        [self report:mode.paused ? L(@"paused") : L(@"waiting")];
        [self usbNotice];
    } else {
        [self report:L(@"pair.hint")];
        later(0.4, ^{ if (!self->displayKey) [self->bar.button performClick:nil]; });
    }
}
- (void)applicationWillTerminate:(NSNotification *)note {
    [NSWorkspace.sharedWorkspace.notificationCenter removeObserver:self];
    [NSNotificationCenter.defaultCenter removeObserver:self];
    [NSDistributedNotificationCenter.defaultCenter removeObserver:self];
    if (added) IOObjectRelease(added);
    if (removed) IOObjectRelease(removed);
    if (port) IONotificationPortDestroy(port);
}
- (BOOL)applicationShouldHandleReopen:(NSApplication *)app hasVisibleWindows:(BOOL)flag {
    [bar.button performClick:nil]; return NO;
}
- (void)usbNotice {
    if (!usbKey) return;
    unsigned long event = ++usbEvent;
    later(0.7, ^{
        if (event != self->usbEvent) return;
        NSArray *keys = ipadKeys();
        if (!keys) { [self report:L(@"usb.error")]; return; }
        Effect effect = attach(&self->mode, [keys containsObject:self->usbKey]);
        if (effect == Start) [self begin:1.5];
        if (effect == Detach) [self endSession];
    });
}
- (void)power:(NSNotification *)note {
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{ [self power:note]; }); return;
    }
    NSString *n = note.name;
    if ([n isEqual:NSWorkspaceWillSleepNotification]) systemSleeping = YES;
    if ([n isEqual:NSWorkspaceDidWakeNotification]) systemSleeping = NO;
    if ([n isEqual:NSWorkspaceScreensDidSleepNotification]) screenSleeping = YES;
    if ([n isEqual:NSWorkspaceScreensDidWakeNotification]) screenSleeping = NO;
    if ([n isEqual:@"com.apple.screenIsLocked"] || [n isEqual:NSWorkspaceSessionDidResignActiveNotification]) locked = YES;
    if ([n isEqual:@"com.apple.screenIsUnlocked"] || [n isEqual:NSWorkspaceSessionDidBecomeActiveNotification]) locked = NO;
    BOOL rest = screenSleeping || systemSleeping || locked;
    if (!usbKey) { mode.sleeping = rest; return; }
    NSArray *keys = ipadKeys();
    BOOL present = keys ? [keys containsObject:usbKey] : mode.usb;
    if (!rest && !present && mode.sleeping && pendingDetach && !mode.paused) [self endSession];
    if (rest && mode.usb && !mode.paused) pendingDetach = YES;
    Effect effect = sleepChanged(&mode, rest, present);
    if (!rest) pendingDetach = NO;
    if (effect == Start) [self begin:3];
    if (effect == Detach) [self endSession];
    if (!rest && !mode.paused && !present) [self report:L(@"waiting")];
    if (!rest) [self usbNotice];
}
- (void)begin:(double)delay {
    unsigned long ticket = mode.generation;
    if (!allowed(&mode, ticket)) return;
    mirrorTries = 0;
    [self report:L(@"session.check")];
    later(delay, ^{ [self tryOnce:0 ticket:ticket]; });
}
- (void)resume {
    if (!sc || !port || !added || !removed) { [self report:L(@"restart")]; return; }
    if (!displayKey || !usbKey) return;
    userMode(&mode, false);
    [prefs setBool:NO forKey:@"Paused"];
    NSArray *keys = ipadKeys();
    if (!keys) { [self report:L(@"usb.error")]; return; }
    attach(&mode, [keys containsObject:usbKey]);
    if (!mode.usb) { [self report:L(@"waiting")]; return; }
    [self begin:0];
}
- (void)pause {
    userMode(&mode, true);
    [prefs setBool:YES forKey:@"Paused"];
    [self endSession];
    [self settings];
}
- (void)endSession {
    [self report:mode.paused ? L(@"paused") : L(@"detached")];
    if (!displayKey || !sc) return;
    id active = pick([sc connectedDevices], displayKey);
    if (!active) return;
    unsigned long ticket = mode.generation;
    [sc disconnectFromDevice:active completion:^(NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error && ticket == self->mode.generation)
                [self report:L(@"disconnect.error")];
        });
    }];
}

// A sustained loss while awake and tethered is treated as a manual disconnect.
- (void)screens:(NSNotification *)note {
    unsigned long event = ++screenEvent;
    later(0.35, ^{
        if (event != self->screenEvent || self->mode.sleeping || self->mode.paused || !self->mode.usb) return;
        if (!self->displayKey) return;
        [self observeScreen:NO];
        later(1, ^{
            if (event == self->screenEvent && !self->mode.checkingLoss) [self observeScreen:NO];
        });
    });
}
- (void)observeScreen:(BOOL)settled {
    unsigned long ticket = mode.generation;
    if (!allowed(&mode, ticket) || !displayKey) return;
    NSArray *currentUSB = ipadKeys();
    if (!currentUSB) { [self report:L(@"usb.error")]; return; }
    if (![currentUSB containsObject:usbKey]) { [self usbNotice]; return; }
    id active = pick([sc connectedDevices], displayKey);
    CGDirectDisplayID screen = displayFor(sc, active);
    Effect effect = observed(&mode, screen != 0, settled);
    if (effect == CheckLoss) {
        unsigned long loss = ++lossEvent;
        later(2, ^{
            if (ticket == self->mode.generation && loss == self->lossEvent && self->mode.checkingLoss)
                [self observeScreen:YES];
        });
    } else if (effect == Pause) {
        [prefs setBool:YES forKey:@"Paused"];
        [self report:L(@"paused")];
    } else if (screen) {
        [self report:independent(screen) ? L(@"extended") : L(@"check.mirror")];
    }
}
- (void)tryOnce:(unsigned)step ticket:(unsigned long)ticket {
    if (!allowed(&mode, ticket) || mode.checkingLoss || !sc) return;
    NSArray *currentUSB = ipadKeys();
    if (!currentUSB) { [self report:L(@"usb.error")]; return; }
    if (![currentUSB containsObject:usbKey]) { [self usbNotice]; return; }
    NSArray *online = [sc connectedDevices];
    id active = pick(online, displayKey);
    CGDirectDisplayID screen = displayFor(sc, active);
    if (displayKey && screen) {
        observed(&mode, true, true);
        if (independent(screen)) {
            [self report:L(@"extended")];
            return;
        }
        if (mirrorTries++ < 2 && unmirror(screen)) {
            later(1, ^{ [self tryOnce:step+1 ticket:ticket]; });
        } else [self report:L(@"choose.extend")];
        return;
    }
    if (mode.wasOnline) { [self observeScreen:NO]; return; }
    if (step >= 7) {
        [self report:L(@"retry")];
        return;
    }
    if (displayKey && !active && online.count == 0 && !changing && (step == 0 || step == 3 || step == 6)) {
        id found = pick([sc devices], displayKey);
        if (found) {
            changing = YES;
            unsigned long request = ++inflight;
            [self report:L(@"connecting")];
            [sc connectToDevice:found completion:^(NSError *error) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (request != self->inflight) return;
                    self->changing = NO;
                    if (!allowed(&self->mode, ticket)) {
                        if (!error && (self->mode.paused || !self->mode.usb)) [self endSession];
                        return;
                    }
                    // Completion does not start a second retry chain.
                    if (!error) [self observeScreen:NO];
                });
            }];
            later(30, ^{
                if (request != self->inflight || !self->changing) return;
                self->changing = NO;
                if (allowed(&self->mode, ticket) && !self->mode.wasOnline)
                    [self report:L(@"timeout")];
            });
        }
    }
    later(step < 3 ? 2 : 4, ^{ [self tryOnce:step+1 ticket:ticket]; });
}
@end

int main(void) {
    @autoreleasepool {
        NSApplication *app = NSApplication.sharedApplication;
        __attribute__((objc_precise_lifetime)) Desk *delegate = [Desk new];
        app.delegate = delegate;
        [app run];
    }
    return 0;
}
