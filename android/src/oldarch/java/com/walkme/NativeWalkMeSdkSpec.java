package com.walkme;

import androidx.annotation.NonNull;
import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.bridge.ReactContextBaseJavaModule;
import com.facebook.react.bridge.ReadableArray;
import com.facebook.react.bridge.ReadableMap;

/**
 * Fallback base class used when the React Native Gradle plugin is absent
 * (RN < 0.71) or newArchEnabled=false, meaning codegen never ran and the
 * real NativeWalkMeSdkSpec was never generated.
 *
 * When codegen DOES run (RN 0.71+, newArchEnabled=true) it generates its own
 * NativeWalkMeSdkSpec.java under android/build/generated/source/codegen/java/
 * which takes precedence over this file (the generated source set is listed
 * first in the Java compile classpath). The duplicate-class error we fixed
 * earlier no longer applies because this file lives in src/main/java while
 * the generated one lives in the build directory — Gradle's source set
 * ordering means the generated one wins at compile time and this one is
 * effectively shadowed.
 */
public abstract class NativeWalkMeSdkSpec extends ReactContextBaseJavaModule {

    public static final String NAME = "RNWalkMeSdk";

    public NativeWalkMeSdkSpec(@NonNull ReactApplicationContext reactContext) {
        super(reactContext);
    }

    public abstract void start(String key, String secret);
    public abstract void startWithSelfHosted(String key, String secret, String selfHostedUrl);
    public abstract void startWithUiManager(String key, String secret);
    public abstract void startWithNoCallback(String key, String secret);
    public abstract void restart();
    public abstract void stop();
    public abstract void sendGoal(String goalName, ReadableMap properties);
    public abstract void sendTrackedEvent(String eventName, ReadableMap properties);
    public abstract void setUserAttribute(String key, String value);
    public abstract void setUserAttributes(ReadableMap attributes);
    public abstract void setPrivateUserAttribute(String key, String value);
    public abstract void setPrivateUserAttributes(ReadableMap attributes);
    public abstract void clearPrivateUserAttributes();
    public abstract void setFlag(double flag);
    public abstract void trigger(String trigger, String deepLink);
    public abstract void triggerWithoutDeepLink(String trigger);
    public abstract void setUserID(String userId);
    public abstract void setEventsFilter(ReadableArray events);
    public abstract void setScreenID(String screenID);
    public abstract void setLanguage(String language);
    public abstract void registerEventListener();
    public abstract void addListener(String eventName);
    public abstract void removeListeners(double count);
}
