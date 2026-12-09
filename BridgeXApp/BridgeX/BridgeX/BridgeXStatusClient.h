//
//  BridgeXStatusClient.h
//  BridgeX
//

#import <Foundation/Foundation.h>

@interface BridgeXStatusClient : NSObject

+ (instancetype)sharedClient;

- (void)checkStatusWithCompletion:(void (^)(BOOL connected))completion;
- (void)setVerboseDiagnosticsEnabled:(BOOL)enabled
                          completion:(void (^)(BOOL saved))completion;
- (void)loadVerboseDiagnosticsEnabledWithCompletion:(void (^)(BOOL enabled, BOOL available))completion;
- (void)observeVerboseDiagnosticsChangesWithHandler:(void (^)(BOOL enabled, BOOL available))handler;

// Reports the latest display state immediately, then reports subsequent changes.
// available is NO only when the Darwin notification channel cannot be registered.
- (void)observeCarPlayDisplayChangesWithHandler:(void (^)(BOOL present, BOOL available))handler;

@end
