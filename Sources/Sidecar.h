#import "Identity.h"
#import <AppKit/AppKit.h>
#import <dlfcn.h>

// Load only the system copy. Stop if the private API is unavailable.
@protocol PadTarget <NSObject>
- (NSString *)name;
- (id)identifier;
@end
@protocol PadService <NSObject>
+ (id)sharedManager;
- (NSArray *)devices;
- (NSArray *)connectedDevices;
- (id)configForDevice:(id)device;
- (void)connectToDevice:(id)device completion:(void (^)(NSError *))reply;
- (void)disconnectFromDevice:(id)device completion:(void (^)(NSError *))reply;
@end

static id<PadService> service(void) {
    if (!dlopen("/System/Library/PrivateFrameworks/SidecarCore.framework/SidecarCore", RTLD_LAZY|RTLD_LOCAL)) return nil;
    Class<PadService> type = NSClassFromString(@"SidecarDisplayManager");
    if (![type respondsToSelector:@selector(sharedManager)]) return nil;
    id<PadService> s = [type sharedManager];
    if (![s respondsToSelector:@selector(devices)] || ![s respondsToSelector:@selector(connectedDevices)] ||
        ![s respondsToSelector:@selector(configForDevice:)] ||
        ![s respondsToSelector:@selector(connectToDevice:completion:)] ||
        ![s respondsToSelector:@selector(disconnectFromDevice:completion:)]) return nil;
    return s;
}

static NSString *deviceKey(id<PadTarget> device) {
    if (![device respondsToSelector:@selector(identifier)]) return nil;
    return digest(@"display", [[device identifier] description]);
}
// Only a confirmed Sidecar identifier can select a device for automation.
static id<PadTarget> pick(NSArray *list, NSString *bound) {
    if (!bound.length) return nil;
    id<PadTarget> result = nil;
    for (id<PadTarget> device in list) {
        if (![deviceKey(device) isEqual:bound]) continue;
        if (result) return nil;
        result = device;
    }
    return result;
}

// USB and Sidecar have separate identities. Never infer correspondence from a name.
static id<PadTarget> candidate(NSArray *usb, NSArray *online) {
    if (usb.count != 1 || online.count != 1) return nil;
    for (id<PadTarget> device in online) {
        if ([device respondsToSelector:@selector(name)] && [[device name] length] && deviceKey(device))
            return device;
    }
    return nil;
}
static CGDirectDisplayID displayFor(id<PadService> manager, id device) {
    if (!device) return 0;
    @try {
        id number = [[manager configForDevice:device] valueForKey:@"displayID"];
        if (![number respondsToSelector:@selector(unsignedIntValue)]) return 0;
        CGDirectDisplayID screen = [number unsignedIntValue];
        return screen && CGDisplayIsOnline(screen) ? screen : 0;
    } @catch (NSException *problem) { return 0; }
}
static BOOL independent(CGDirectDisplayID screen) {
    return screen && CGDisplayIsOnline(screen) && !CGDisplayIsInMirrorSet(screen)
        && CGDisplayMirrorsDisplay(screen) == kCGNullDirectDisplay;
}
static BOOL unmirror(CGDirectDisplayID screen) {
    // Only detach an iPad mirror follower. Leave the main display and arrangement alone.
    if (!screen || !CGDisplayMirrorsDisplay(screen)) return NO;
    CGDisplayConfigRef transaction = NULL;
    if (CGBeginDisplayConfiguration(&transaction) != kCGErrorSuccess) return NO;
    if (CGConfigureDisplayMirrorOfDisplay(transaction, screen, kCGNullDirectDisplay) != kCGErrorSuccess) {
        CGCancelDisplayConfiguration(transaction);
        return NO;
    }
    return CGCompleteDisplayConfiguration(transaction, kCGConfigureForSession) == kCGErrorSuccess;
}
