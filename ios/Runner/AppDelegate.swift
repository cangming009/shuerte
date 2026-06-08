import Flutter
import StoreKit
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let supportChannelName = "me.cangming.shuerte/support"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    registerSupportChannel()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func registerSupportChannel() {
    guard let controller = window?.rootViewController as? FlutterViewController else {
      return
    }
    let channel = FlutterMethodChannel(
      name: supportChannelName,
      binaryMessenger: controller.binaryMessenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "requestReview":
        self?.requestReview()
        result(true)
      case "openFeedbackEmail":
        guard
          let arguments = call.arguments as? [String: Any],
          let email = arguments["email"] as? String,
          let subject = arguments["subject"] as? String,
          let body = arguments["body"] as? String
        else {
          result(false)
          return
        }
        self?.openFeedbackEmail(
          email: email,
          subject: subject,
          body: body,
          result: result
        )
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func requestReview() {
    if #available(iOS 14.0, *) {
      if let scene = UIApplication.shared.connectedScenes
        .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
        SKStoreReviewController.requestReview(in: scene)
        return
      }
    }
    SKStoreReviewController.requestReview()
  }

  private func openFeedbackEmail(
    email: String,
    subject: String,
    body: String,
    result: @escaping FlutterResult
  ) {
    var components = URLComponents()
    components.scheme = "mailto"
    components.path = email
    components.queryItems = [
      URLQueryItem(name: "subject", value: subject),
      URLQueryItem(name: "body", value: body),
    ]
    guard let url = components.url else {
      result(false)
      return
    }
    UIApplication.shared.open(url, options: [:]) { success in
      result(success)
    }
  }
}
