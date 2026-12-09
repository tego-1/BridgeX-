// SPDX-License-Identifier: GPL-3.0-or-later
#import "BridgeXDiagnostics.h"
#import "BridgeXCompatibility.h"

void BridgeXLogStartupDiagnostics(void) {
    @autoreleasepool {
        NSDictionary<NSString *, id> *report = BridgeXRuntimeCompatibilityReport();

        NSLog(@"[BridgeX][Diagnostics] ===== Runtime report =====");
        NSLog(@"[BridgeX][Diagnostics] Process: %@ (pid %@)",
              report[@"processName"], report[@"processID"]);
        NSLog(@"[BridgeX][Diagnostics] Bundle: %@", report[@"bundleIdentifier"]);
        NSLog(@"[BridgeX][Diagnostics] OS: %@ (build %@)",
              report[@"osVersion"], report[@"osBuild"]);
        NSLog(@"[BridgeX][Diagnostics] Machine: %@", report[@"machine"]);
        NSLog(@"[BridgeX][Diagnostics] Architecture: %@", report[@"architecture"]);
        NSLog(@"[BridgeX][Diagnostics] Rootless bootstrap path present: %@",
              [report[@"rootlessBootstrapPathPresent"] boolValue] ? @"yes" : @"no");
        NSLog(@"[BridgeX][Diagnostics] Rootful injection path present: %@",
              [report[@"rootfulInjectionPathPresent"] boolValue] ? @"yes" : @"no");
        NSLog(@"[BridgeX][Diagnostics] ARM64 family: %@",
              [report[@"isArm64Family"] boolValue] ? @"yes" : @"no");
        NSLog(@"[BridgeX][Diagnostics] System uptime: %.1f seconds",
              [NSProcessInfo processInfo].systemUptime);
        NSLog(@"[BridgeX][Diagnostics] ==========================");
    }
}
