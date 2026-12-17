//
//  UIStatusBarManager+CAPHandleTapAction.m
//  MOSS
//

#import <objc/runtime.h>

#import "UIStatusBarManager+CAPHandleTapAction.h"

NSString * const CAPHandleTapActionNotification = @"CAPHandleTapActionNotification";

static void (*originalHandleTapAction)(id, SEL, id) = NULL;

// Hooks the system class method to post a notification when the status bar is tapped
// Based on https://stackoverflow.com/a/59897714/1351469 (CC BY-SA 4.0); see THIRD_PARTY_NOTICES.md.

@implementation UIStatusBarManager (CAPHandleTapAction)

+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Class cls = NSClassFromString(@"UIStatusBarManager");

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wundeclared-selector"
        SEL originalSelector = @selector(handleTapAction:);
#pragma clang diagnostic pop

        Method originalMethod = class_getInstanceMethod(cls, originalSelector);

        originalHandleTapAction = (void *)method_getImplementation(originalMethod);

        Method swizzledMethod = class_getInstanceMethod(cls, @selector(cap_handleTapAction:));
        method_exchangeImplementations(originalMethod, swizzledMethod);
    });
}

- (void)cap_handleTapAction:(id)arg1 {
    // super handle
    if (originalHandleTapAction) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wundeclared-selector"
        originalHandleTapAction(self, @selector(handleTapAction:), arg1);
#pragma clang diagnostic pop
    }

    [[NSNotificationCenter defaultCenter] postNotificationName:CAPHandleTapActionNotification object:self userInfo:@{@"tapInfo": arg1}];
}

@end
