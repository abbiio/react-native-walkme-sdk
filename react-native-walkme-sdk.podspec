
require 'json'

package = JSON.parse(File.read(File.join(__dir__, 'package.json')))

Pod::Spec.new do |s|
  s.name         = package['name']
  s.version      = package['version']
  s.summary      = package['description']
  s.license      = package['license']

  s.authors      = package['author']
  s.homepage     = package['homepage']
  s.platform     = :ios, "11.0"

  s.source       = { :git => "https://github.com/Homeisapp/react-native-walkme.git", :tag => "master" }
  s.source_files  = "ios/**/*.{h,m,mm}"

  s.dependency 'abbi'

  # New Architecture support: install_modules_dependencies handles React-Core
  # and sets up codegen for TurboModules when RCT_NEW_ARCH_ENABLED is set.
  if respond_to?(:install_modules_dependencies, true)
    install_modules_dependencies(s)
  else
    s.dependency 'React-Core'
  end
end
