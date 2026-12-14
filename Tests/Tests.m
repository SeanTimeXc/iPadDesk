// These checks need no display, USB connection or login item.
#import "Mode.h"
#import "Sidecar.h"
#include <assert.h>

@interface ScreenStub : NSObject<PadTarget>
@property(nonatomic, copy) NSString *name;
@property(nonatomic, copy) NSString *identifier;
@end
@implementation ScreenStub
@end

static int checks;
#define check(x) do { ++checks; assert(x); } while (0)
int main(void) {
    @autoreleasepool {
        Mode m = {0};
        check(!allowed(&m,0));
        check(attach(&m,true)==Start);
        unsigned long old = m.generation;
        check(attach(&m,true)==Nothing);
        check(allowed(&m,old));
        check(observed(&m,false,true)==Nothing && !m.paused);
        check(observed(&m,true,false)==Nothing && m.wasOnline);
        check(observed(&m,false,false)==CheckLoss);
        check(observed(&m,true,true)==Nothing && !m.paused && !m.checkingLoss);
        check(observed(&m,false,false)==CheckLoss);
        check(observed(&m,false,true)==Pause && m.paused);
        check(!allowed(&m,old));
        check(attach(&m,false)==Nothing);
        check(attach(&m,true)==Nothing);
        check(sleepChanged(&m,true,true)==Nothing);
        check(sleepChanged(&m,false,true)==Nothing && m.paused);
        Mode next = {.paused = m.paused};
        check(attach(&next,true)==Nothing && next.paused);
        check(userMode(&next,false)==Resume && allowed(&next,next.generation));
        old = next.generation;
        check(observed(&next,true,false)==Nothing);
        check(observed(&next,false,false)==CheckLoss);
        check(attach(&next,false)==Detach && !next.paused);
        check(!allowed(&next,old));
        check(observed(&next,false,true)==Nothing && !next.paused);
        check(attach(&next,true)==Start);
        check(observed(&next,true,false)==Nothing);
        check(observed(&next,false,false)==CheckLoss);
        check(sleepChanged(&next,true,true)==Nothing && next.sleeping);
        check(observed(&next,false,true)==Nothing && !next.paused);
        check(sleepChanged(&next,false,true)==Start);
        check(observed(&next,false,true)==Nothing && !next.paused);
        check(sleepChanged(&next,true,true)==Nothing);
        check(attach(&next,false)==Nothing);
        check(sleepChanged(&next,false,false)==Nothing);
        check(attach(&next,true)==Start);
        old = next.generation;
        check(userMode(&next,true)==Pause && !allowed(&next,old));
        check(userMode(&next,false)==Resume && !allowed(&next,old));
        check(allowed(&next,next.generation));
        ScreenStub *a=[ScreenStub new], *b=[ScreenStub new];
        a.name=@"Test iPad"; a.identifier=@"a";
        b.name=@"Test iPad"; b.identifier=@"b";
        check(candidate(@[@"usb"],@[a])==a);
        check(!candidate(@[@"one",@"two"],@[a]));
        check(!candidate(@[@"usb"],@[a,b]));
        check(!candidate(@[],@[a]));
        check(!candidate(nil,@[a]));
        check(!candidate(@[@"one"],@[]));
        check(!pick(@[a],nil));
        check(!pick(@[b],deviceKey(a)));
        check(pick(@[a,b],deviceKey(a))==a);
        check(!pick(@[a,a],deviceKey(a)));
        a.name=@"Renamed";
        check(pick(@[a],deviceKey(a))==a);
        check(deviceKey(a).length==44);
        check(![deviceKey(a) isEqual:digest(@"usb",a.identifier)]);
        check(!digest(@"usb",@""));
        check(!pick(@[],deviceKey(a)));
        check(!pick(@[[NSObject new]],deviceKey(a)));
        check(!displayFor(nil,nil));
        check(!independent(0));
        check(!unmirror(0));
        printf("Passed %d checks.\n",checks);
    }
    return 0;
}
