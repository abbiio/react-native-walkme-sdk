
# react-native-walkme-sdk

## Getting started

`$ npm install react-native-walkme-sdk --save`

The bridge is autolinked.

> **Requires React Native 0.75 or later (since 2.3.0).** The WalkMe iOS SDK is no longer published to CocoaPods
> (trunk is read-only), so the bridge pulls it from Swift Package Manager through React Native's `spm_dependency`
> helper, which was added in React Native 0.75. On older React Native versions, stay on `react-native-walkme-sdk@2.2.16`.

### iOS

Add two things to your app's `ios/Podfile`, next to what React Native's template already generates:

- **(a)** the `require` at the top of the Podfile (outside the `target` block), after the existing `react_native_pods.rb` require;
- **(b)** `walkme_post_install(installer)` inside your `target`'s existing `post_install` block, after
  `react_native_post_install(...)`.

```ruby
# (a) Load the bridge's CocoaPods helpers
require Pod::Executable.execute_command('node', ['-p',
  'require.resolve(
    "react-native-walkme-sdk/scripts/walkme_podfile.rb",
    {paths: [process.argv[1]]},
  )', __dir__]).strip

target 'YourApp' do
  config = use_native_modules!
  use_react_native!(:path => config[:reactNativePath])

  post_install do |installer|
    react_native_post_install(installer, config[:reactNativePath], :mac_catalyst_enabled => false)

    # (b) Embed the WalkMe SDK framework into the app bundle
    walkme_post_install(installer)
  end
end
```

Then install pods and run the app:

```sh
cd ios && pod install
cd ..
npm start                 # Metro, keep it running
npx react-native run-ios  # build, install and launch on a simulator (or open the workspace in Xcode)
```

- You do **not** need `use_frameworks!`. `pod install` prints an advisory warning about SPM packages with static
  linking; it can be ignored.
- If your Podfile has `pod 'abbi'`, remove it. The bridge no longer depends on the `abbi` pod.
- The first `pod install` / build fetches `https://github.com/abbiio/iosdk`. That repository contains the binary of every
  release, so the first fetch is large (about 1.3 GB). SwiftPM caches it afterwards.

**SDK version.** By default the bridge resolves the latest WalkMe iOS SDK release (2.20.12 or newer) when you run
`pod install`. To pin an exact version instead, set it in your app's `package.json` and re-run `pod install`:

```json
"walkme": { "sdkVersion": "2.20.12" }
```

(`WALKME_SDK_VERSION=2.20.12 pod install` does the same for a one-off.)

#### What `walkme_post_install` does

A podspec can only configure its own pod, not the app target, so two fixes have to run from the app's Podfile:

- **Embed the framework.** `spm_dependency` links `WalkMeSDK.framework` but never copies it into the app. Without it the
  app aborts at launch on a device with `dyld: Library not loaded: @rpath/WalkMeSDK.framework/WalkMeSDK`. The helper adds
  an `[WalkMe] Embed SPM Frameworks` build phase that copies and codesigns it.
- **Make Archive work.** Xcode (FB12373687) collects the SPM xcframework's signature once per build directory and then
  fails to archive because of the duplicate: `"WalkMeSDK.xcframework-ios.signature" couldn't be copied to "Signatures"
  because an item with the same name already exists`. The helper adds a `[WalkMe] Dedupe XCFramework Signatures` build
  phase that keeps one copy.

Both phases are added to your app and extension targets only, by name, so re-running `pod install` never duplicates them.

#### Migrating from 2.2.x

1. Upgrade the package to `2.3.0` (React Native 0.75+).
2. Remove `pod 'abbi'` from your Podfile if you had it.
3. Add the two Podfile lines above.
4. Run `pod install`, then rebuild.

### Android

1. Open up `android/app/src/main/java/[...]/MainActivity.java`
  - Add `import com.reactlibrary.RNWalkMeSdkPackage;` to the imports at the top of the file
  - Add `new RNWalkMeSdkPackage()` to the list returned by the `getPackages()` method
2. Append the following lines to `android/settings.gradle`:
  	```
  	include ':react-native-walkme-sdk'
  	project(':react-native-walkme-sdk').projectDir = new File(rootProject.projectDir, 	'../node_modules/react-native-walkme-sdk/android')
  	```
3. Insert the following lines inside the dependencies block in `android/app/build.gradle`:
  	```
      compile project(':react-native-walkme-sdk')
  	```

## Usage
```javascript
import WalkMeSDK from 'react-native-walkme-sdk';
...
/**
 * Starts WalkMe SDK.
 *
 * @param appId The Application Id provided by WalkMe
 * @param appSecretKey The Application Secret key provided by WalkMe
 *
 * To get your Application Id and Application Secret key, login to WalkMe console at https://console.mobile.walkme.com
 * and click the settings icon near your Application Name. 
 */
WalkMeSDK.start(appId, appSecretKey)

/**
 * Starts WalkMe SDK - FOR SELF-HOSTED APPS ONLY!
 *
 * @param appId The Application Id provided by WalkMe
 * @param appSecretKey The Application Secret key provided by WalkMe
 * @param selfHostedUrl The self hosted url
 *
 * To get your Application Id and Application Secret key, login to WalkMe console at https://console.mobile.walkme.com
 * and click the settings icon near your Application Name. 
 */
WalkMeSDK.startWithSelfHosted(appId, appSecretKey, selfHostedUrl)

/**
 * Restarts WalkMe SDK.
 *
 * This method can be called only after WalkMe start was called first.
 * Restart WalkMe SDK is allowed if old session is at least 1 minute old
 */
WalkMeSDK.restart()

/**
 * Stop WalkMe SDK.
 *
 * This method can be called only after WalkMe start was called first.
 * Stop WalkMe SDK is allowed if old session is at least 1 minute old
 */
WalkMeSDK.stop()


/**
 * Sends a Goal to WalkMe's Backend.
 * A Goal is a user action that can be used to target your users.
 *
 * Usage Example :@
 *
 * WalkMeSDK.sendGoal("goalName")
 * WalkMeSDK.sendGoal("goalName", {"x": 3, "y": "yes", "z": false})
 *
 * @param goalName the Goal name.
 * @param properties the Goal properties, key-value structured (if any).
 */
WalkMeSDK.sendGoal(goalName, properties)

/**
 * Sends a Tracked Event to WalkMe's Backend.
 * A Tracked Event is a user action that can be used to target your users.
 *
 * Usage Example :@
 *
 * WalkMeSDK.sendTrackedEvent("trackedEvent")
 * WalkMeSDK.sendTrackedEvent("trackedEvent", {"x": 3, "y": "yes", "z": false})
 *
 * @param trackedEventName the Tracked Event name.
 * @param properties the Tracked Event properties, key-value structured (if any).
 */
WalkMeSDK.sendTrackedEvent(trackedEventName, properties)


/**
 * Sets a user attribute
 *
 * @param key the attribute key
 * @param value the attribute value
 *
 * Usage Example:
 * WalkMeSDK.setUserAttribute("key", "value")
 *
 */
WalkMeSDK.setUserAttribute(key, value)

/**
 * Sets multiple user attributes
 *
 * @param attributes the user attributes
 *
 * @code
 * Usage Example:
 * WalkMeSDK.setUserAttributes({"x": 3, "y": "yes", "z": false})
 */
WalkMeSDK.setUserAttributes(attributes)

/**
 * Sets a private user attribute
 *
 * @param key the attribute key
 * @param value the attribute value
 *
 * Usage Example:
 * WalkMeSDK.setPrivateUserAttribute("key", "value")
 *
 */
WalkMeSDK.setPrivateUserAttribute(key, value)

/**
 * Sets multiple private user attributes
 *
 * @param attributes the private user attributes
 *
 * @code
 * Usage Example:
 * WalkMeSDK.setPrivateUserAttributes({"x": 3, "y": "yes", "z": false})
 */
WalkMeSDK.setPrivateUserAttributes(attributes)

/**
 * Clears all private user attributes
 */
WalkMeSDK.clearPrivateUserAttributes()

/**
 * Launches a campaign by trigger key after redirecting the user to the given deep link
 * Once invoked, the method will show the campaign WITHOUT any of its segments (if defined)
 *
 * @code
 * Usage Example :
 * WalkMeSDK.trigger("key", "myApp://home/signup")
 */
WalkMeSDK.trigger(key, deepLink)

/**
 * Launches a campaign by trigger key
 * Once invoked, the method will show the campaign WITHOUT any of its segments (if defined)
 *
 * @code
 * Usage Example :
 * WalkMeSDK.trigger("key")
 */
WalkMeSDK.triggerWithoutDeepLink(key)

/**
 * Sets user id
 *
 * @param userId the user id as NSString
 *
 * @code
 * Usage Example:
 * WalkMeSDK.setUserID("someUserID")
 */
WalkMeSDK.setUserID(userId)

/**
 * Set events that won't be sent
 *
 * @param events of type WMStatsEventType that won't be sent
 *
 * @code
 * Usage Example :
 * WalkMeSDK.setEventsFilter(["interaction", "view_transition"])
 *
 */
WalkMeSDK.setEventsFilter(events)

/**
 * Set ID for a specific screen.
 * When used, this should be called everytime the screen shows
 *
 * @param screenID the ID to set for a specific screen
 *
 */
WalkMeSDK.setScreenID(screenID)

/**
 * Set the language for your campaigns.
 * When used, the language param you pass should match the name of one of the languages you’ve set up in the console.
 *
 * @param language the language for which you want the SDK to display your campaigns
 *
 */
WalkMeSDK.setLanguage(language)
```
