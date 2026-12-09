// SPDX-License-Identifier: GPL-3.0-or-later
#import "BridgeXCarPlay.h"

#import <UIKit/UIKit.h>
#import <notify.h>

static const char * const kBridgeXCarPlayDisplayStatus =
    "com.tego.bridgex.carplay.display.status";

static int gBridgeXCarPlayStatusToken = -1;
static BOOL gBridgeXHasPublishedDisplayState = NO;
static BOOL gBridgeXCarPlayDisplayPresent = NO;

static BOOL BridgeXHasCarPlayDisplay(void) {
    for (UIScreen *screen in UIScreen.screens) {
        if (screen.traitCollection.userInterfaceIdiom == UIUserInterfaceIdiomCarPlay) {
            return YES;
        }
    }
    return NO;
}

static void BridgeXPublishCarPlayDisplayState(void) {
    BOOL present = BridgeXHasCarPlayDisplay();

    if (gBridgeXHasPublishedDisplayState && present == gBridgeXCarPlayDisplayPresent) {
        return;
    }

    gBridgeXHasPublishedDisplayState = YES;
    gBridgeXCarPlayDisplayPresent = present;

    if (gBridgeXCarPlayStatusToken >= 0) {
        uint32_t result = notify_set_state(gBridgeXCarPlayStatusToken, present ? 1ULL : 0ULL);
        if (result == NOTIFY_STATUS_OK) {
            result = notify_post(kBridgeXCarPlayDisplayStatus);
        }
        if (result != NOTIFY_STATUS_OK) {
            NSLog(@"[BridgeX][CarPlay] Could not publish display state (%u).", result);
        }
    }

    NSLog(@"[BridgeX][CarPlay] CarPlay display %@.",
          present ? @"detected" : @"not detected");
}

void BridgeXStartCarPlayDisplayDetection(void) {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        uint32_t result = notify_register_check(
            kBridgeXCarPlayDisplayStatus,
            &gBridgeXCarPlayStatusToken
        );
        if (result != NOTIFY_STATUS_OK) {
            gBridgeXCarPlayStatusToken = -1;
            NSLog(@"[BridgeX][CarPlay] Could not register display status channel (%u).", result);
        }

        NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
        [center addObserverForName:UIScreenDidConnectNotification
                            object:nil
                             queue:NSOperationQueue.mainQueue
                        usingBlock:^(__unused NSNotification *notification) {
            BridgeXPublishCarPlayDisplayState();
        }];
        [center addObserverForName:UIScreenDidDisconnectNotification
                            object:nil
                             queue:NSOperationQueue.mainQueue
                        usingBlock:^(__unused NSNotification *notification) {
            BridgeXPublishCarPlayDisplayState();
        }];

        dispatch_async(dispatch_get_main_queue(), ^{
            BridgeXPublishCarPlayDisplayState();
        });

        NSLog(@"[BridgeX][CarPlay] Display observer started.");
    });
}
