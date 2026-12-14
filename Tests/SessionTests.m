// Drive the real event handlers with a simulated USB bus, clock and display.
#import "Sidecar.h"
#import "Mode.h"
#include <assert.h>
static BOOL cable, shown, mirrored, consent, swapDuringPair, usbError;
static BOOL stalled, invalidList, keepScreen, wrongCode, changeScreen, renameDevice, interruptPair;
static unsigned usbFailures, displayNumber=11;
static NSString *lastStatus;
static void (^dropReply)(NSError *);
static unsigned connects, drops, settingsShown, logins;
static NSMutableArray *queue;
static NSArray *simUSB(void) { if (usbFailures) { --usbFailures; return nil; } return usbError ? nil : (cable ? @[@"one"] : @[]); }
static CGDirectDisplayID simDisplay(id manager, id item) { return shown && item ? displayNumber : 0; }
static BOOL simIndependent(CGDirectDisplayID display) { return display && !mirrored; }
static BOOL simUnmirror(CGDirectDisplayID display) { assert(display==11); mirrored=NO; return YES; }
#define main ApplicationEntryNotCalled
#define ipadKeys simUSB
#define displayFor simDisplay
#define independent simIndependent
#define unmirror simUnmirror
#define CGDisplayIsOnline(screen) ((screen) && (shown || keepScreen))
#define dispatch_async(where,work) [queue addObject:[work copy]]
#define dispatch_after(when,where,work) [queue addObject:[work copy]]
#import "Desk.m"
#undef dispatch_async
#undef CGDisplayIsOnline
#undef dispatch_after
#undef unmirror
#undef independent
#undef displayFor
#undef ipadKeys
#undef main

@interface Fake : NSObject <PadTarget,PadService,LoginItem>
@property(nonatomic,strong) NSMutableDictionary *saved;
@end
@implementation Fake
- (NSString *)identifier { return @"intended"; }
- (NSString *)name { return renameDevice ? @"Different" : @"Example"; }
+ (id)sharedManager { return nil; }
- (NSArray *)devices { return @[self]; }
- (NSArray *)connectedDevices { return invalidList ? nil : (shown ? @[self] : @[]); }
- (id)configForDevice:(id)d { return nil; }
- (void)connectToDevice:(id)d completion:(void (^)(NSError *))cb { assert(d==self && cable); ++connects; shown=YES; }
- (void)disconnectFromDevice:(id)d completion:(void (^)(NSError *))cb { assert(d==self); ++drops; dropReply=[cb copy]; if (!stalled) shown=NO; }
+ (id)mainAppService { return nil; }
- (NSInteger)status { return logins ? 1 : 0; }
- (BOOL)registerAndReturnError:(NSError **)e { ++logins; return YES; }
- (BOOL)unregisterAndReturnError:(NSError **)e { return NO; }
- (void)setBool:(BOOL)b forKey:(NSString *)k { self.saved[k]=@(b); }
- (BOOL)boolForKey:(NSString *)k { return [self.saved[k] boolValue]; }
- (void)setObject:(id)v forKey:(NSString *)k { self.saved[k]=v; }
@end
@interface Harness : Desk
- (void)prepare:(Fake *)f;
- (BOOL)paused;
@end
@implementation Harness
- (void)prepare:(Fake *)f {
    sc=f; startup=f; prefs=(id)f; usbKey=f.saved[@"Pair"][@"usb"];
    mode.paused=[f boolForKey:@"Paused"]; displayKey=f.saved[@"Pair"][@"display"];
    port=(IONotificationPortRef)(void *)1; added=removed=1;
}
- (BOOL)paused { return mode.paused; }
- (void)settings { ++settingsShown; }
- (void)report:(NSString *)message { lastStatus=message; }
- (NSString *)pairResponse:(NSString *)name display:(CGDirectDisplayID)screen code:(NSString *)code {
    assert(screen==11 && code.length==4);
    if (swapDuringPair) cable=NO;
    if (changeScreen) displayNumber++;
    if (interruptPair) [self usbNotice];
    if (renameDevice) renameDevice=NO;
    if (!consent) return nil;
    return wrongCode ? [code stringByAppendingString:@"0"] : code;
}
@end
static void flush(void) {
    unsigned limit=100;
    while (queue.count) {
        assert(limit-- > 0);
        dispatch_block_t b=queue.firstObject;
        [queue removeObjectAtIndex:0]; b();
    }
}
static void screen(Harness *h) { [h screens:nil]; flush(); }
static void usb(Harness *h, BOOL c) { cable=c; [h usbNotice]; flush(); }
static void powerEvent(Harness *h, NSString *s) {
    [h power:[NSNotification notificationWithName:s object:nil]]; flush();
}
int main(void) {
    @autoreleasepool {
        queue=[NSMutableArray array];
        Fake *f=[Fake new]; f.saved=[NSMutableDictionary dictionary];
        Harness *h=[Harness new]; [h prepare:f];
        usb(h,YES);
        assert(!connects && !logins && f.saved.count==0);
        [h pair]; assert(!f.saved.count);
        shown=YES; screen(h);
        [h pair]; assert(!f.saved.count);
        consent=YES; swapDuringPair=YES;
        [h pair]; assert(!f.saved.count);
        swapDuringPair=NO; cable=YES;
        mirrored=YES; [h pair]; assert(!f.saved.count); mirrored=NO;
        wrongCode=YES; [h pair]; assert(!f.saved.count); wrongCode=NO;
        changeScreen=YES; [h pair]; assert(!f.saved.count); changeScreen=NO; displayNumber=11;
        interruptPair=YES; [h pair]; assert(!f.saved.count); interruptPair=NO;
        renameDevice=YES; [h pair]; assert(!f.saved.count); renameDevice=NO;
        powerEvent(h,@"com.apple.screenIsLocked");
        [h pair]; assert(!f.saved.count);
        powerEvent(h,@"com.apple.screenIsUnlocked");
        [h pair]; flush();
        assert(!logins && [f.saved[@"Pair"][@"display"] isEqual:deviceKey(f)]);
        assert([f.saved[@"Pair"][@"usb"] isEqual:@"one"]);
        usbError=YES; usb(h,YES); assert(!drops);
        usbError=NO;
        [h toggleLogin]; assert(logins==1);
        usbFailures=1; usb(h,NO); assert(drops==1 && !shown);
        assert([lastStatus isEqual:@"detached"]);
        mirrored=YES; usb(h,YES); assert(connects==1 && shown && !mirrored);
        powerEvent(h,NSWorkspaceScreensDidSleepNotification); shown=NO; screen(h);
        powerEvent(h,NSWorkspaceScreensDidWakeNotification);
        assert(connects==2 && shown && !h.paused);
        shown=NO; screen(h);
        assert(h.paused && [f boolForKey:@"Paused"] && connects==2);
        usb(h,NO); usb(h,YES);
        powerEvent(h,NSWorkspaceWillSleepNotification); powerEvent(h,NSWorkspaceDidWakeNotification);
        assert(h.paused && connects==2);
        h=[Harness new]; [h prepare:f]; usb(h,YES); assert(h.paused && connects==2);
        [h resume]; flush(); assert(!h.paused && shown && connects==3);
        [h pause]; flush(); assert(h.paused && !shown && drops==2 && settingsShown==1);
        [h resume]; [h pause]; flush(); assert(h.paused && connects==3);
        assert(logins==1 && f.saved.count==2);
        [h resume]; flush();
        stalled=YES; [h pause];
        assert([lastStatus isEqual:@"disconnect.check"]);
        dropReply(nil); flush();
        assert([lastStatus isEqual:@"disconnect.error"] && h.paused);
        [h resume]; flush(); [h pause];
        void (^oldReply)(NSError *)=dropReply;
        [h resume]; flush();
        oldReply([NSError errorWithDomain:@"Test" code:1 userInfo:nil]); flush();
        assert([lastStatus isEqual:@"extended"]);
        stalled=NO; keepScreen=YES; [h pause]; flush();
        assert([lastStatus isEqual:@"disconnect.error"]);
        keepScreen=NO; [h resume]; flush();
        invalidList=YES; unsigned before=drops;
        [h pause]; flush(); assert(drops==before && [lastStatus isEqual:@"disconnect.error"]);
        invalidList=NO; [h resume]; flush();
        stalled=YES; [h pause]; dropReply(nil);
        assert(![lastStatus isEqual:@"disconnect.done"]);
        shown=NO; flush();
        assert([lastStatus isEqual:@"disconnect.done"] && h.paused);
        stalled=NO; [h resume]; flush();
        usbError=YES; usb(h,NO);
        assert([lastStatus isEqual:@"usb.error"]); usbError=NO;
        usb(h,NO); assert([lastStatus isEqual:@"detached"]);
        usb(h,YES);
        powerEvent(h, NSWorkspaceWillSleepNotification);
        usb(h,NO); powerEvent(h, NSWorkspaceDidWakeNotification);
        assert([lastStatus isEqual:@"detached"] && !shown);
        puts("Session checks passed: enrollment, removal, extended display, wake, manual disconnect, relaunch, pause/resume and cancellation.");
    }
    return 0;
}
