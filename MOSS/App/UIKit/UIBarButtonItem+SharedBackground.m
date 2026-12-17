//
//  UIBarButtonItem+SharedBackground.m
//  MOSS
//

#import "UIBarButtonItem+SharedBackground.h"
#import <objc/runtime.h>
#import <objc/message.h>

@implementation UIBarButtonItem (SharedBackground)

+ (void)load {
    // Auto-apply at load time
    [self enableSharedBackgroundFix];
}

+ (void)enableSharedBackgroundFix {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Class cls = [UIBarButtonItem class];
        // Swizzle common initializers
        swizzleInstanceMethod(cls, @selector(initWithImage:style:target:action:), @selector(moss_initWithImage:style:target:action:));
        swizzleInstanceMethod(cls, @selector(initWithTitle:style:target:action:), @selector(moss_initWithTitle:style:target:action:));
        swizzleInstanceMethod(cls, @selector(initWithBarButtonSystemItem:target:action:), @selector(moss_initWithBarButtonSystemItem:target:action:));
        swizzleInstanceMethod(cls, @selector(initWithCustomView:), @selector(moss_initWithCustomView:));
        // Also cover plain init / initWithCoder:
        swizzleInstanceMethod(cls, @selector(init), @selector(moss_init));
        swizzleInstanceMethod(cls, @selector(initWithCoder:), @selector(moss_initWithCoder:));
    });
}

#pragma mark - Swizzled inits

- (instancetype)moss_initWithImage:(UIImage *)image style:(UIBarButtonItemStyle)style target:(id)target action:(SEL)action {
    UIBarButtonItem *item = [self moss_initWithImage:image style:style target:target action:action];
    [item moss_applySharedBackgroundDefaults];
    return item;
}

- (instancetype)moss_initWithTitle:(NSString *)title style:(UIBarButtonItemStyle)style target:(id)target action:(SEL)action {
    UIBarButtonItem *item = [self moss_initWithTitle:title style:style target:target action:action];
    [item moss_applySharedBackgroundDefaults];
    return item;
}

- (instancetype)moss_initWithBarButtonSystemItem:(UIBarButtonSystemItem)systemItem target:(id)target action:(SEL)action {
    UIBarButtonItem *item = [self moss_initWithBarButtonSystemItem:systemItem target:target action:action];
    [item moss_applySharedBackgroundDefaults];
    return item;
}

- (instancetype)moss_initWithCustomView:(UIView *)customView {
    UIBarButtonItem *item = [self moss_initWithCustomView:customView];
    [item moss_applySharedBackgroundDefaults];
    return item;
}

- (instancetype)moss_init {
    UIBarButtonItem *item = [self moss_init];
    [item moss_applySharedBackgroundDefaults];
    return item;
}

- (instancetype)moss_initWithCoder:(NSCoder *)coder {
    UIBarButtonItem *item = [self moss_initWithCoder:coder];
    [item moss_applySharedBackgroundDefaults];
    return item;
}

#pragma mark - Core logic

- (void)moss_applySharedBackgroundDefaults {
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= 260000
    if (@available(iOS 26.0, *)) {
        self.hidesSharedBackground = YES;
        self.sharesBackground = NO;
//        self.style = UIBarButtonItemStylePlain;
    }
#endif
}

#pragma mark - Swizzle helper

static void swizzleInstanceMethod(Class cls, SEL original, SEL swizzled) {
    Method m1 = class_getInstanceMethod(cls, original);
    Method m2 = class_getInstanceMethod(cls, swizzled);
    if (!m1 || !m2) return;
    BOOL didAdd = class_addMethod(cls, original, method_getImplementation(m2), method_getTypeEncoding(m2));
    if (didAdd) {
        class_replaceMethod(cls, swizzled, method_getImplementation(m1), method_getTypeEncoding(m1));
    } else {
        method_exchangeImplementations(m1, m2);
    }
}

@end
