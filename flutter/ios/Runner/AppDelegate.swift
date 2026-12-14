import CoreMotion
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var platformBridge: PlatformBridge?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let messenger = engineBridge.applicationRegistrar.messenger()
    platformBridge = PlatformBridge(messenger: messenger)
  }
}

/// iOS side of the platform channel: CoreMotion step counting (app-open scope),
/// local notification reminders and system settings links. No location APIs.
private final class PlatformBridge: NSObject, FlutterStreamHandler, UNUserNotificationCenterDelegate {
  private let pedometer = CMPedometer()
  private let channel: FlutterMethodChannel
  private let events: FlutterEventChannel
  private let reminderId = "motionfit_daily_reminder"
  private let testId = "motionfit_test_notification"
  private var eventSink: FlutterEventSink?

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(
      name: "io.github.praneetx.motionfit/platform",
      binaryMessenger: messenger
    )
    events = FlutterEventChannel(
      name: "io.github.praneetx.motionfit/events",
      binaryMessenger: messenger
    )
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result)
    }
    events.setStreamHandler(self)
    UNUserNotificationCenter.current().delegate = self
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    eventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    completionHandler([.banner, .sound, .list])
  }

  private func reply(_ result: @escaping FlutterResult, _ value: Any?) {
    if Thread.isMainThread {
      result(value)
    } else {
      DispatchQueue.main.async {
        result(value)
      }
    }
  }

  private func isAuthorized(_ settings: UNNotificationSettings) -> Bool {
    let status = settings.authorizationStatus
    return status == .authorized || status == .provisional || status == .ephemeral
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "getDatabasePath":
      let manager = FileManager.default
      guard let base = manager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
        reply(result, nil)
        return
      }
      try? manager.createDirectory(at: base, withIntermediateDirectories: true)
      reply(result, base.appendingPathComponent("fitness_tracker.db").path)

    case "getTrackingStatus":
      let sensorAvailable = CMPedometer.isStepCountingAvailable()
      let permissionGranted = CMPedometer.authorizationStatus() == .authorized
      UNUserNotificationCenter.current().getNotificationSettings { settings in
        self.reply(result, [
          "mode": "off",
          "sensorAvailable": sensorAvailable,
          "activityPermissionGranted": permissionGranted,
          "notificationsAllowed": self.isAuthorized(settings),
          "lastStartResult": "notAttempted",
        ])
      }

    case "notificationsEnabled":
      UNUserNotificationCenter.current().getNotificationSettings { settings in
        self.reply(result, self.isAuthorized(settings))
      }

    case "refreshTracking", "stopTracking", "stopForDataReset", "cancelReminder":
      if call.method == "cancelReminder" {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [reminderId])
      }
      reply(result, nil)

    case "requestTrackingPermissions":
      guard CMPedometer.isStepCountingAvailable() else {
        reply(result, "denied")
        return
      }
      let center = UNUserNotificationCenter.current()
      center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
        center.getNotificationSettings { settings in
          let notificationsOk = self.isAuthorized(settings)
          let start = Calendar.current.startOfDay(for: Date())
          self.pedometer.queryPedometerData(from: start, to: Date()) { _, _ in
            let motionOk = CMPedometer.authorizationStatus() == .authorized
            self.reply(result, (notificationsOk && motionOk) ? "granted" : "denied")
          }
        }
      }

    case "requestOrOpenActivityPermission":
      if CMPedometer.authorizationStatus() == .authorized {
        reply(result, true)
      } else {
        openAppSettings(result)
      }

    case "openNotificationSettings":
      openAppSettings(result)

    case "openBatterySettings":
      reply(result, false)

    case "requestNotificationPermission":
      let center = UNUserNotificationCenter.current()
      center.getNotificationSettings { settings in
        if self.isAuthorized(settings) {
          self.reply(result, true)
          return
        }
        if settings.authorizationStatus == .denied {
          self.reply(result, false)
          return
        }
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
          self.reply(result, granted)
        }
      }

    case "scheduleReminder":
      let args = call.arguments as? [String: Any]
      let hour = (args?["hour"] as? NSNumber)?.intValue ?? 0
      let minute = (args?["minute"] as? NSNumber)?.intValue ?? 0
      let content = UNMutableNotificationContent()
      content.title = "Time to get active!"
      content.body = "Open Motionfit and log today\u{2019}s activity."
      content.sound = .default
      var components = DateComponents()
      components.hour = hour
      components.minute = minute
      let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
      let request = UNNotificationRequest(identifier: reminderId, content: content, trigger: trigger)
      let center = UNUserNotificationCenter.current()
      center.removePendingNotificationRequests(withIdentifiers: [reminderId])
      center.add(request) { _ in
        self.reply(result, nil)
      }

    case "showTestNotification":
      let center = UNUserNotificationCenter.current()
      center.getNotificationSettings { settings in
        guard self.isAuthorized(settings) else {
          self.reply(result, false)
          return
        }
        let content = UNMutableNotificationContent()
        content.title = "Test reminder"
        content.body = "If you can see this, local notifications work on this device."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: self.testId, content: content, trigger: trigger)
        center.removePendingNotificationRequests(withIdentifiers: [self.testId])
        center.add(request) { error in
          self.reply(result, error == nil)
        }
      }

    case "setKeepScreenOn":
      let args = call.arguments as? [String: Any]
      let enabled = args?["enabled"] as? Bool ?? false
      DispatchQueue.main.async {
        UIApplication.shared.isIdleTimerDisabled = enabled
        self.reply(result, nil)
      }

    case "pedometerStepsToday":
      guard CMPedometer.isStepCountingAvailable() else {
        reply(result, nil)
        return
      }
      let start = Calendar.current.startOfDay(for: Date())
      pedometer.queryPedometerData(from: start, to: Date()) { data, _ in
        if let data = data {
          self.reply(result, data.numberOfSteps.intValue)
        } else {
          self.reply(result, nil)
        }
      }

    case "calibrateSteps":
      reply(result, FlutterMethodNotImplemented)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func openAppSettings(_ result: @escaping FlutterResult) {
    DispatchQueue.main.async {
      guard let url = URL(string: UIApplication.openSettingsURLString),
            UIApplication.shared.canOpenURL(url)
      else {
        self.reply(result, false)
        return
      }
      UIApplication.shared.open(url, options: [:]) { success in
        self.reply(result, success)
      }
    }
  }
}
