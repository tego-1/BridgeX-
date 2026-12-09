// SPDX-License-Identifier: GPL-3.0-or-later
#import <Foundation/Foundation.h>
#import "BridgeXCarPlay.h"
#import "BridgeXDiagnostics.h"
#import "BridgeXIPC.h"
#import "BridgeXSettingsIPC.h"

// Keep initialization small and start observers only after the dylib is loaded.
__attribute__((constructor))
static void BridgeXInitialize(void) {
    @autoreleasepool {
        NSLog(@"[BridgeX] Foundation loaded (CarPlay app integration is still in development).");
        BridgeXLogStartupDiagnostics();
        BridgeXStartStatusIPC();
        BridgeXStartSettingsIPC();
        BridgeXStartCarPlayDisplayDetection();
    }
}
