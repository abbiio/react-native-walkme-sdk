# walkme_podfile.rb — CocoaPods post_install helpers for react-native-walkme-sdk.
#
# The WalkMe iOS SDK is consumed from Swift Package Manager via `spm_dependency`
# (the `abbi` pod is no longer published), which leaves two integration gaps that can
# only be fixed from the consuming app's Podfile `post_install`, because both concern
# the *app* target rather than the pod:
#   1. CocoaPods links an SPM product to the Pods target but never embeds its
#      framework into the app bundle (the app would crash at launch).
#   2. The xcframework's signature is collected once per build directory, and the
#      archive step then fails on the duplicate (release archives would fail).
# Rather than have every app copy/paste that logic, the bridge ships it here and the
# app just calls `walkme_post_install(installer)`.
#
# Usage in the app Podfile:
#
#   require Pod::Executable.execute_command('node', ['-p',
#     'require.resolve("react-native-walkme-sdk/scripts/walkme_podfile.rb", {paths: [process.argv[1]]})',
#     __dir__]).strip
#
#   post_install do |installer|
#     react_native_post_install(installer, ...)
#     walkme_post_install(installer)
#   end

# Public entry point: applies every WalkMe integration fix. Safe to call once,
# after react_native_post_install.
def walkme_post_install(installer)
  walkme_embed_spm_frameworks(installer)
  walkme_dedupe_xcframework_signatures(installer)
end

# Embed the WalkMe SPM framework into the app bundle.
# REQUIRED: the bridge hard-links @rpath/WalkMeSDK.framework, but `spm_dependency` only
# links the SPM product to the Pods target — CocoaPods never copies it into the app
# bundle. Without this the app aborts at launch on device with:
#   dyld: Library not loaded: @rpath/WalkMeSDK.framework/WalkMeSDK
# (The simulator can survive without it — it loads straight from the build products
# dir — but a device cannot.) This adds a build phase that rsyncs the framework in and
# codesigns it with the app's identity. Idempotent: the phase is found-or-created by
# name, so re-running `pod install` never duplicates it.
#
# Scoped narrowly on purpose: the phase is added only to embeddable targets
# (apps/extensions, not test/library targets), and the build script touches only
# WalkMeSDK.framework (no wildcard that could match a host app's own framework).
# Signing mirrors CocoaPods' own embed script: sign only when Xcode is actually
# signing, and preserve the framework's identifier/entitlements.
def walkme_embed_spm_frameworks(installer)
  embed_phase_name = '[WalkMe] Embed SPM Frameworks'
  embed_script = <<~SH
    set -euo pipefail
    [ -n "${BUILT_PRODUCTS_DIR:-}" ] || { echo "error: BUILT_PRODUCTS_DIR unset"; exit 1; }
    [ -n "${FRAMEWORKS_FOLDER_PATH:-}" ] || exit 0
    DST="${TARGET_BUILD_DIR}/${FRAMEWORKS_FOLDER_PATH}"
    mkdir -p "$DST"
    for FW in WalkMeSDK.framework; do
      SRC="${BUILT_PRODUCTS_DIR}/${FW}"
      if [ -d "$SRC" ]; then
        /usr/bin/rsync -a --delete "$SRC/" "$DST/$FW/"
        # The framework in the build products is read-only and rsync -a preserves that;
        # codesign must be able to rewrite the copied binary.
        /bin/chmod -R u+w "$DST/$FW"
        if [ -n "${EXPANDED_CODE_SIGN_IDENTITY:-}" ] \\
           && [ "${CODE_SIGNING_REQUIRED:-}" != "NO" ] \\
           && [ "${CODE_SIGNING_ALLOWED:-}" != "NO" ]; then
          /usr/bin/codesign --force --sign "${EXPANDED_CODE_SIGN_IDENTITY}" \\
            --preserve-metadata=identifier,entitlements,flags "$DST/$FW"
        fi
      else
        rm -rf "$DST/$FW"
      fi
    done
  SH

  walkme_add_build_phase(installer, embed_phase_name, embed_script)
end

# Keep exactly ONE signature file for the WalkMe XCFramework in the build products
# directory, so archiving does not fail with:
#   "WalkMeSDK.xcframework-ios.signature" couldn't be copied to "Signatures"
#   because an item with the same name already exists.
#   (NSCocoaErrorDomain 516 / NSPOSIXErrorDomain 17)
#
# WHY: the WalkMe SDK is an SPM *binaryTarget* xcframework. For every build directory
# that consumes such an xcframework, Xcode plans a `SignatureCollection` task that
# writes `<Name>.xcframework-<platform>.signature` into that directory. CocoaPods gives
# each pod target its own `CONFIGURATION_BUILD_DIR`
# (`${PODS_CONFIGURATION_BUILD_DIR}/react-native-walkme-sdk`), which is a
# *subdirectory* of the shared archive build-products path, so the signature is
# collected twice:
#   Release-iphoneos/WalkMeSDK.xcframework-ios.signature
#   Release-iphoneos/react-native-walkme-sdk/WalkMeSDK.xcframework-ios.signature
# The archive action then FLATTENS every signature it finds under the build products
# path into a single `<archive>/Signatures/` folder, and the second copy collides with
# the first. It is an Xcode bug (Apple FB12373687) that any CocoaPods library consuming
# an SPM binary target hits.
#
# So: after the app target is built, collapse the duplicates. The nested copy is
# removed when the top-level one exists, otherwise it is promoted to the top level —
# either way the archive still records one signature for the framework. Scoped to the
# WalkMe framework name, so a host app's own xcframework signatures are never touched.
def walkme_dedupe_xcframework_signatures(installer)
  dedupe_phase_name = '[WalkMe] Dedupe XCFramework Signatures'
  dedupe_script = <<~SH
    set -euo pipefail
    [ -n "${BUILT_PRODUCTS_DIR:-}" ] || exit 0
    for SIG in "${BUILT_PRODUCTS_DIR}"/*/*.xcframework-*.signature; do
      [ -e "$SIG" ] || continue
      BASE="$(basename "$SIG")"
      case "$BASE" in
        WalkMeSDK.xcframework-*) ;;
        *) continue ;;
      esac
      TOP="${BUILT_PRODUCTS_DIR}/$BASE"
      if [ -e "$TOP" ]; then
        rm -f "$SIG"
      else
        mv "$SIG" "$TOP"
      fi
    done
  SH

  walkme_add_build_phase(installer, dedupe_phase_name, dedupe_script)
end

# Found-or-create the named shell-script build phase on every embeddable user target,
# and strip it from non-embeddable ones (e.g. a unit-test bundle).
def walkme_add_build_phase(installer, phase_name, script)
  embeddable = [:application, :app_extension, :watch2_app, :watch2_extension]
  installer.aggregate_targets.each do |agg|
    project = agg.user_project
    next unless project
    agg.user_target_uuids.each do |uuid|
      native_target = project.objects_by_uuid[uuid]
      next unless native_target.respond_to?(:symbol_type)
      existing = native_target.shell_script_build_phases.select { |p| p.name == phase_name }
      if embeddable.include?(native_target.symbol_type)
        phase = existing.first || native_target.new_shell_script_build_phase(phase_name)
        phase.shell_script = script
        phase.run_only_for_deployment_postprocessing = '0'
      else
        existing.each { |p| native_target.build_phases.delete(p) }
      end
    end
    project.save
  end
end
