require 'json'

package = JSON.parse(File.read(File.join(__dir__, 'package.json')))

# WalkMe iOS SDK version. By default the LATEST release (any minor/major, from the first
# SPM-only release up) is resolved at `pod install` time. An app can pin an exact version.
# Resolution: WALKME_SDK_VERSION env (one-off override) -> the app's package.json
# `walkme.sdkVersion` -> unset (latest):
#   "walkme": { "sdkVersion": "2.20.12" }
#
# This podspec lives in node_modules; during `pod install` CocoaPods' installation_root
# points at the app's `ios/` dir, so its parent is the app root (hoisting-safe).
app_root = Pod::Config.instance.installation_root&.parent
app_pkg  = app_root ? (JSON.parse(File.read(File.join(app_root.to_s, 'package.json'))) rescue {}) : {}

walkme_sdk_min_version = '2.20.12'
walkme_sdk_version =
  ENV['WALKME_SDK_VERSION'] ||
  app_pkg.dig('walkme', 'sdkVersion')

spm_requirement =
  if walkme_sdk_version && !walkme_sdk_version.to_s.strip.empty?
    { kind: 'exactVersion', version: walkme_sdk_version.to_s.strip }
  else
    { kind: 'versionRange', minimumVersion: walkme_sdk_min_version, maximumVersion: '10000.0.0' }
  end

Pod::Spec.new do |s|
  s.name         = package['name']
  s.version      = package['version']
  s.summary      = package['description']
  s.license      = package['license']

  s.authors      = package['author']
  s.homepage     = package['homepage']
  # React Native 0.75 (the minimum, required by `spm_dependency`) needs iOS 15.1.
  s.platform     = :ios, '15.1'

  s.source       = { :git => 'https://github.com/abbiio/react-native-walkme-sdk.git', :tag => s.version.to_s }
  s.source_files = 'ios/**/*.{h,m}'

  s.dependency 'React'

  # The WalkMe iOS SDK is no longer published to CocoaPods (trunk is read-only), so it is
  # consumed from Swift Package Manager instead. `spm_dependency` is what lets a
  # CocoaPods-autolinked library depend on an SPM package (React Native >= 0.75).
  #
  # `spm_dependency` links the product to this pod but does NOT embed the framework in the
  # app bundle, so the app's Podfile must call `walkme_post_install(installer)` from
  # `scripts/walkme_podfile.rb` (see README).
  #
  # `spm_dependency` is defined as a top-level method in React Native's
  # `react_native_pods.rb`, which makes it a *private* method on Object, so `respond_to?`
  # needs `include_private: true` to see it.
  if respond_to?(:spm_dependency, true)
    spm_dependency(s,
      url: 'https://github.com/abbiio/iosdk',
      requirement: spm_requirement,
      products: ['WalkMeSDK']
    )
  else
    raise '[react-native-walkme-sdk] React Native >= 0.75.0 is required: the WalkMe iOS SDK is ' \
          'integrated via the `spm_dependency` helper, which is unavailable in your React Native ' \
          'version. Use react-native-walkme-sdk 2.2.16 for older React Native versions.'
  end
end
