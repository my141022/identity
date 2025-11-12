# Uncomment the next line to define a global platform for your project
# platform :iOS, '14.0'

target 'identity' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  # Pods for identity

  target 'identityTests' do
    inherit! :search_paths
    # Pods for testing
  end

  target 'identityUITests' do
    # Pods for testing
  end
  pod 'Firebase/Analytics'
  pod 'Firebase/Firestore'
  pod 'Firebase/Storage'
  pod 'Firebase/Auth'
  pod 'CropViewController'
  pod 'DKImagePickerController'
  pod 'PKHUD'
  pod 'SwipeMenuViewController'
  pod 'Kronos'
  pod 'DSF_QRCode', '~> 17.0.0'
  pod 'SwiftQRScanner', :git => 'https://github.com/vinodiOS/SwiftQRScanner'

end


post_install do |installer|
    installer.generated_projects.each do |project|
        project.targets.each do |target|
            target.build_configurations.each do |config|
                config.build_settings['IPHONES_DEPLOYMENT_TARGET'] = '15.0'
            end
        end
    end
end
