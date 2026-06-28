
package com.walkme;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

import com.facebook.react.TurboReactPackage;
import com.facebook.react.bridge.NativeModule;
import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.module.model.ReactModuleInfo;
import com.facebook.react.module.model.ReactModuleInfoProvider;

import java.util.HashMap;
import java.util.Map;

/**
 * Implements TurboReactPackage so the SDK works with both the legacy bridge
 * and the New Architecture (TurboModules).  TurboReactPackage is backward-
 * compatible: on old arch the runtime calls createNativeModules() (provided
 * by the base class); on new arch it calls getModule().
 */
public class RNWalkMeSdkPackage extends TurboReactPackage {

    @Nullable
    @Override
    public NativeModule getModule(@NonNull String name, @NonNull ReactApplicationContext reactContext) {
        if (RNWalkMeSdkModule.NAME.equals(name)) {
            return new RNWalkMeSdkModule(reactContext);
        }
        if (RNWalkMeSDKUiManager.NAME.equals(name)) {
            return new RNWalkMeSDKUiManager(reactContext);
        }
        return null;
    }

    @Override
    public ReactModuleInfoProvider getReactModuleInfoProvider() {
        return () -> {
            Map<String, ReactModuleInfo> map = new HashMap<>();
            map.put(
                RNWalkMeSdkModule.NAME,
                new ReactModuleInfo(
                    RNWalkMeSdkModule.NAME,
                    RNWalkMeSdkModule.class.getName(),
                    false,  // canOverrideExistingModule
                    false,  // needsEagerInit
                    true,   // hasConstants
                    false,  // isCxxModule
                    true    // isTurboModule — safe for both archs; runtime decides usage
                )
            );
            map.put(
                RNWalkMeSDKUiManager.NAME,
                new ReactModuleInfo(
                    RNWalkMeSDKUiManager.NAME,
                    RNWalkMeSDKUiManager.class.getName(),
                    false,
                    false,
                    true,
                    false,
                    false   // UIManager helper is not a TurboModule
                )
            );
            return map;
        };
    }
}
