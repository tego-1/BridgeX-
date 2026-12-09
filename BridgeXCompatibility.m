// SPDX-License-Identifier: GPL-3.0-or-later
#import "BridgeXCompatibility.h"

#include <sys/sysctl.h>
#include <sys/utsname.h>
#include <unistd.h>

static NSString *BridgeXOperatingSystemBuild(void) {
    char build[128] = {0};
    size_t length = sizeof(build);

    if (sysctlbyname("kern.osversion", build, &length, NULL, 0) != 0 || build[0] == '\0') {
        return @"unavailable";
    }

    return [NSString stringWithUTF8String:build] ?: @"unavailable";
}

static NSString *BridgeXMachineIdentifier(void) {
    struct utsname systemInfo;
    if (uname(&systemInfo) != 0) {
        return @"unavailable";
    }

    return [NSString stringWithUTF8String:systemInfo.machine] ?: @"unavailable";
}

static NSString *BridgeXCompiledArchitecture(void) {
#if defined(__arm64e__)
    return @"arm64e";
#elif defined(__arm64__)
    return @"arm64";
#elif defined(__arm__)
    return @"arm";
#else
    return @"unknown";
#endif
}

NSDictionary<NSString *, id> *BridgeXRuntimeCompatibilityReport(void) {
    @autoreleasepool {
        NSProcessInfo *processInfo = [NSProcessInfo processInfo];
        NSOperatingSystemVersion version = processInfo.operatingSystemVersion;
        NSFileManager *fileManager = [NSFileManager defaultManager];

        NSString *versionString = [NSString stringWithFormat:@"%ld.%ld.%ld",
                                   (long)version.majorVersion,
                                   (long)version.minorVersion,
                                   (long)version.patchVersion];

        BOOL rootlessBootstrapPresent = [fileManager fileExistsAtPath:@"/var/jb"];
        BOOL rootfulInjectionPathPresent =
            [fileManager fileExistsAtPath:@"/Library/MobileSubstrate/DynamicLibraries"];

        return @{
            @"osVersion": versionString,
            @"osBuild": BridgeXOperatingSystemBuild(),
            @"machine": BridgeXMachineIdentifier(),
            @"architecture": BridgeXCompiledArchitecture(),
            @"processName": processInfo.processName ?: @"unknown",
            @"bundleIdentifier": [NSBundle mainBundle].bundleIdentifier ?: @"unknown",
            @"processID": @(getpid()),
            @"rootlessBootstrapPathPresent": @(rootlessBootstrapPresent),
            @"rootfulInjectionPathPresent": @(rootfulInjectionPathPresent),
            @"isArm64Family": @(
#if defined(__arm64__) || defined(__arm64e__)
                YES
#else
                NO
#endif
            )
        };
    }
}
