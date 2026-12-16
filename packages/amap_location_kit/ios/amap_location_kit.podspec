Pod::Spec.new do |s|
  s.name             = 'amap_location_kit'
  s.version          = '0.1.0'
  s.summary          = 'Lightweight native AMap location plugin for Flutter.'
  s.description      = <<-DESC
Lightweight Flutter plugin wrapping the official AMap Android/iOS location SDKs.
                       DESC
  s.homepage         = 'https://github.com/your-org/flutter_amap_kit'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Flutter AMap Kit contributors' => 'dev@example.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.dependency 'AMapLocation', '2.11.0'
  s.dependency 'AMapFoundation', '1.8.2'
  s.static_framework = true
  s.platform = :ios, '12.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.resource_bundles = { 'amap_location_kit_privacy' => ['Resources/PrivacyInfo.xcprivacy'] }
end
