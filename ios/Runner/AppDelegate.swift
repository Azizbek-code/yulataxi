import UIKit
import Flutter
import YandexMapsMobile // 🔥 Muhim: Yandex kutubxonasini import qilish kerak

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    YMKMapKit.setLocale("ru_RU") // Your preferred language. Not required, defaults to system language
    YMKMapKit.setApiKey("99b5e0f1-401c-4f9b-bcf0-95d7a6f841ee")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
