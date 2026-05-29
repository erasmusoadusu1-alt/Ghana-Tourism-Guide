import Flutter
import UIKit
import GoogleMaps // 1. IMPORT GOOGLE MAPS HERE

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    
    // 2. PROVIDE YOUR API KEY HERE
    GMSServices.provideAPIKey("YOUR_API_KEY") 
      
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}