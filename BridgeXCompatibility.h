// SPDX-License-Identifier: GPL-3.0-or-later
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Returns observational runtime facts only. These values do not claim that
/// a particular CarPlay hook or iOS release is supported.
FOUNDATION_EXPORT NSDictionary<NSString *, id> *BridgeXRuntimeCompatibilityReport(void);

NS_ASSUME_NONNULL_END
