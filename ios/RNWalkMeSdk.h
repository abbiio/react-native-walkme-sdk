
#ifdef RCT_NEW_ARCH_ENABLED
#import <RNWalkMeSdkSpec/RNWalkMeSdkSpec.h>
#else
#if __has_include("RCTBridgeModule.h")
#import "RCTBridgeModule.h"
#import "RCTEventEmitter.h"
#else
#import <React/RCTBridgeModule.h>
#import <React/RCTEventEmitter.h>
#endif
#endif

#import <WalkMeSDK/WalkMeSDK.h>

#define wmCampaignInfoEventDismissed    @"wmCampaignInfoEventDismissed"
#define wmCampaignInfoEventWillShow     @"wmCampaignInfoEventWillShow"
#define wmCampaignInfoEventAction       @"wmCampaignInfoEventAction"

#ifdef RCT_NEW_ARCH_ENABLED
@interface RNWalkMeSdk : RCTEventEmitter <NativeWalkMeSdkSpec, WMCampaignInfoDelegate>
#else
@interface RNWalkMeSdk : RCTEventEmitter <RCTBridgeModule, WMCampaignInfoDelegate>
#endif

@end
