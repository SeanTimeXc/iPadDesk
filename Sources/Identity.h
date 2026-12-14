#import <Foundation/Foundation.h>
#import <IOKit/IOKitLib.h>
#import <CommonCrypto/CommonDigest.h>

// Domain-separated digests for local matching. These are not authentication secrets.
static NSString *digest(NSString *kind, NSString *identifier) {
    if (![identifier isKindOfClass:NSString.class] || !identifier.length) return nil;
    NSString *key = [NSString stringWithFormat:@"iPadDesk/1/%@/%@", kind, identifier];
    NSData *data = [key dataUsingEncoding:NSUTF8StringEncoding];
    unsigned char bytes[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256(data.bytes, (CC_LONG)data.length, bytes);
    return [[NSData dataWithBytes:bytes length:sizeof bytes] base64EncodedStringWithOptions:0];
}

static id propertyOfUSB(io_service_t object, CFStringRef key) {
    return CFBridgingRelease(IORegistryEntryCreateCFProperty(object, key, NULL, 0));
}

// A failed enumeration is not an unplug event.
static NSArray<NSString *> *ipadKeys(void) {
    io_iterator_t list = 0;
    if (IOServiceGetMatchingServices(0, IOServiceMatching("IOUSBHostDevice"), &list)) return nil;
    NSMutableArray *found = [NSMutableArray array];
    io_service_t item;
    while ((item = IOIteratorNext(list))) {
        NSString *model = propertyOfUSB(item, CFSTR("USB Product Name"));
        if ([model isKindOfClass:NSString.class] && [model containsString:@"iPad"] &&
            [propertyOfUSB(item, CFSTR("idVendor")) intValue] == 0x05ac) {
            NSString *key = digest(@"usb", propertyOfUSB(item, CFSTR("USB Serial Number")));
            if (!key) {
                IOObjectRelease(item);
                IOObjectRelease(list);
                return nil;
            }
            [found addObject:key];
        }
        IOObjectRelease(item);
    }
    BOOL valid = IOIteratorIsValid(list);
    IOObjectRelease(list);
    return valid ? found : nil;
}
