//
//  UIBarButtonItem+SharedBackground.h
//  MOSS
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIBarButtonItem (SharedBackground)

/// Globally enable/disable the default shared background for all newly created bar button items.
/// Call once at app launch (usually in +load automatically). This method is idempotent.
+ (void)enableSharedBackgroundFix;

@end

NS_ASSUME_NONNULL_END
