import Flutter
import MessageUI
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, MFMessageComposeViewControllerDelegate {
  private var pendingComposeResult: FlutterResult?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: "com.seman.mobile/sms",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      switch call.method {
      case "hasSmsPermission", "requestSmsPermission":
        // iOS does not require a runtime permission to present the pre-filled Messages sheet.
        result(true)
      case "composeSms":
        guard
          let args = call.arguments as? [String: Any],
          let phones = args["phones"] as? [String],
          let message = args["message"] as? String
        else {
          result(FlutterError(code: "INVALID_ARGS", message: "phones and message required", details: nil))
          return
        }
        self.presentSmsComposer(phones: phones, body: message, result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func presentSmsComposer(phones: [String], body: String, result: @escaping FlutterResult) {
    DispatchQueue.main.async {
      if MFMessageComposeViewController.canSendText(),
         let rootController = self.window?.rootViewController {
        let composer = MFMessageComposeViewController()
        composer.messageComposeDelegate = self
        composer.recipients = phones
        composer.body = body
        self.pendingComposeResult = result
        rootController.present(composer, animated: true)
      } else {
        // Fallback to sms: URL scheme (pre-fills body and primary recipient)
        let encodedBody = body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let recipientList = phones.joined(separator: ",")
        if let url = URL(string: "sms:\(recipientList)&body=\(encodedBody)") {
          UIApplication.shared.open(url, options: [:]) { success in
            result(["opened": success])
          }
        } else {
          result(FlutterError(code: "SMS_UNAVAILABLE", message: "Cannot open Messages", details: nil))
        }
      }
    }
  }

  func messageComposeViewController(
    _ controller: MFMessageComposeViewController,
    didFinishWith result: MessageComposeResult
  ) {
    controller.dismiss(animated: true) {
      self.pendingComposeResult?(["composerResult": result.rawValue])
      self.pendingComposeResult = nil
    }
  }
}
