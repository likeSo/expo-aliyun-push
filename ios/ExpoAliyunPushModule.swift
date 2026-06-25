import ExpoModulesCore
import CloudPushSDK
import UserNotifications

public class ExpoAliyunPushModule: Module {
    static weak var moduleInstance: ExpoAliyunPushModule?
    static var notificationOptions: UNNotificationPresentationOptions = [.sound]
    let proxy = ExpoAliyunPushModuleDelegateProxy()
    static var initialLaunchingNotification: [AnyHashable: Any]?
    static var logsEnabled = false
    
    
  public func definition() -> ModuleDefinition {
    Name("ExpoAliyunPush")
      OnCreate {
          Self.moduleInstance = self
      }

      Events(
          "onNotification",
          "onNotificationReceivedInApp",
          "onNotificationOpened",
          "onMessage",
          "onNotificationClickedWithNoAction",
          "onNotificationRemoved",
          "onLog"
      )
      
      OnDestroy {
          NotificationCenter.default.removeObserver(proxy)
      }
      
      OnStartObserving("onLog") {
          ExpoAliyunPushModule.logsEnabled = true
      }
      
      OnStopObserving("onLog") {
          ExpoAliyunPushModule.logsEnabled = false
      }
      
      AsyncFunction("initAliyunPush") { (promise: Promise) in
          if let appKey = Bundle.main.object(forInfoDictionaryKey: "ALIYUN_PUSH_APP_KEY") as? String,
                let appSecret = Bundle.main.object(forInfoDictionaryKey: "ALIYUN_PUSH_APP_SECRET") as? String {
              CloudPushSDK.start(withAppkey: appKey, appSecret: appSecret) { result in
                  if let error = result.error {
                      promise.reject(error)
                  } else {
                      promise.resolve(result.data)
                  }
              }
              let notificationCenter = UNUserNotificationCenter.current()
              notificationCenter.delegate = proxy
              notificationCenter.getNotificationSettings { settings in
                  
              }
              notificationCenter.requestAuthorization(options: [.alert, .badge, .sound,]) { [weak self] granted, error in
                  if granted {
                      DispatchQueue.main.async {
                          UIApplication.shared.registerForRemoteNotifications()
                      }
                  } else {
                      if ExpoAliyunPushModule.logsEnabled {
                          self?.sendEvent("onLog", ["tag": "REQUEST_NOTIFICATION_PERMISSION", "msg": "用户未授权推送权限。"])
                      }
                  }
              }
              NotificationCenter.default.removeObserver(proxy,
                                                        name: NSNotification.Name("CCPDidReceiveMessageNotification"),
                                                        object: nil)
              NotificationCenter.default.addObserver(proxy,
                                                     selector: #selector(proxy.onReceiveAliyunMessage),
                                                     name: NSNotification.Name("CCPDidReceiveMessageNotification"),
                                                     object: nil)
          } else {
              promise.reject("-1", "请在app.json正确配置iosAliyunAppKey和iosAliyunAppSecret")
          }
      }
      
      AsyncFunction("initThirdPush") {
          return true
      }
      
      AsyncFunction("getInitialNotification") {
          return ExpoAliyunPushModule.initialLaunchingNotification
      }
      
      AsyncFunction("getDeviceId") {
          return CloudPushSDK.getDeviceId()
      }
      
      AsyncFunction("setAliyunLogLevel") { (logLevel: String) in
          switch logLevel {
          case "error":
              CloudPushSDK.setLogLevel(.error)
          case "info":
              CloudPushSDK.setLogLevel(.info)
          case "debug":
              CloudPushSDK.setLogLevel(.debug)
          default:
              CloudPushSDK.setLogLevel(.none)
          }
      }
      
      AsyncFunction("bindAccount") { (account: String, promise: Promise) in
          CloudPushSDK.bindAccount(account) { result in
              if let error = result.error {
                  promise.reject(error)
              } else {
                  promise.resolve(result.data)
              }
          }
      }
      
      AsyncFunction("unbindAccount") { (promise: Promise) in
          CloudPushSDK.unbindAccount { result in
              if let error = result.error {
                  promise.reject(error)
              } else {
                  promise.resolve(result.data)
              }
          }
      }
      
      /// 阿里云iOS不支持绑定手机号
      AsyncFunction("bindPhoneNumber") { (account: String) in
         return true
      }
      
      AsyncFunction("unbindPhoneNumber") {
          return true
      }
      
      AsyncFunction("bindTag") { (target: String,
                                  tags: [String],
                                  alias: String?,
                                  promise: Promise) in
          //export type AliyunTagTarget = 'device' | 'account' | 'alias'
          // *    @param     target      目标类型，1：本设备  2：本设备绑定账号  3：别名
          let targetValue: Int32
          switch (target) {
          case "account":
              targetValue = 2
          case "alias":
              targetValue = 3
          default:
              targetValue = 1
          }
          CloudPushSDK.bindTag(targetValue, 
                               withTags: tags,
                               withAlias: alias) { result in
              if let error = result.error {
                  promise.reject(error)
              } else {
                  promise.resolve(result.data)
              }
          }
      }
      
      AsyncFunction("unbindTag") { (target: String,
                                            tags: [String],
                                            alias: String?,
                                            promise: Promise) in
          let targetValue: Int32
          switch (target) {
          case "account":
              targetValue = 2
          case "alias":
              targetValue = 3
          default:
              targetValue = 1
          }
          CloudPushSDK.unbindTag(targetValue,
                               withTags: tags,
                               withAlias: alias) { result in
              if let error = result.error {
                  promise.reject(error)
              } else {
                  promise.resolve(result.data)
              }
          }
      }
      
      AsyncFunction("listTags") { (target: String,
                                            promise: Promise) in
          let targetValue: Int32
          switch (target) {
          case "account":
              targetValue = 2
          case "alias":
              targetValue = 3
          default:
              targetValue = 1
          }
          CloudPushSDK.listTags(targetValue) { result in
              if let error = result.error {
                  promise.reject(error)
              } else {
                  promise.resolve(result.data)
              }
          }
      }
      
      
      AsyncFunction("addAlias") { (alias: String,
                                            promise: Promise) in
          
          CloudPushSDK.addAlias(alias) { result in
              if let error = result.error {
                  promise.reject(error)
              } else {
                  promise.resolve(result.data)
              }
          }
      }
      
      
      AsyncFunction("removeAlias") { (alias: String,
                                            promise: Promise) in
          CloudPushSDK.removeAlias(alias) { result in
              if let error = result.error {
                  promise.reject(error)
              } else {
                  promise.resolve(result.data)
              }
          }
      }
      
      AsyncFunction("listAlias") { (promise: Promise) in
          CloudPushSDK.listAliases { result in
              if let error = result.error {
                  promise.reject(error)
              } else {
                  promise.resolve(result.data)
              }
          }
      }
      
      
      AsyncFunction("setBadgeNumber") { (badgeNumber: Int) in
          DispatchQueue.main.async {
              if #available(iOS 16.0, *) {
                  UNUserNotificationCenter.current().setBadgeCount(badgeNumber)
              } else {
                  UIApplication.shared.applicationIconBadgeNumber = badgeNumber
              }
          }
      }
      
      AsyncFunction("setIOSForegroundNotificationOptions") { (optionList: [String]) in
          var options: UNNotificationPresentationOptions = []
          optionList.forEach { element in
              switch (element) {
              case "sound":
                  options.insert(.sound)
              case "badge":
                  options.insert(.badge)
              case "alert":
                  options.insert(.alert)
              case "list":
                  options.insert(.list)
              case "banner":
                  options.insert(.banner)
              default: break;
              }
          }
          Self.notificationOptions = options
      }
      
      
      AsyncFunction("getNotificationPermissionStatus") { (promise: Promise) in
          let center = UNUserNotificationCenter.current()
          center.getNotificationSettings { settings in
              switch settings.authorizationStatus {
              case .notDetermined:
                  promise.resolve("undetermined")
              case .denied:
                  promise.resolve("denied")
              case .authorized:
                  promise.resolve("granted")
              case .provisional:
                  promise.resolve("provisional")
              case .ephemeral:
                  promise.resolve("ephemeral")
              @unknown default:
                  promise.resolve("unknown")
              }
          }
      }
      
      AsyncFunction("jumpToNotificationSettings") {
          DispatchQueue.main.async {
              if let url = URL(string: UIApplication.openSettingsURLString) {
                  UIApplication.shared.open(url)
              }
          }
      }
  }
}


class ExpoAliyunPushModuleDelegateProxy: NSObject, UNUserNotificationCenterDelegate {
    
    @objc func onReceiveAliyunMessage(_ note: Notification) {
        if let message = note.object as? [String: Any] {
            ExpoAliyunPushModule.moduleInstance?.sendEvent("onMessage", message)
        }
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        
        let userAction = response.actionIdentifier
        if userAction == UNNotificationDefaultActionIdentifier {
            CloudPushSDK.sendNotificationAck(response.notification.request.content.userInfo)
            ExpoAliyunPushModule.moduleInstance?.sendEvent("onNotificationOpened", ["ext": userInfo])
        } else if userAction == UNNotificationDismissActionIdentifier {
            CloudPushSDK.sendDeleteNotificationAck(response.notification.request.content.userInfo)
        }
        completionHandler()
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let userInfo = notification.request.content.userInfo
        let title = notification.request.content.title
        let body = notification.request.content.body

        // 同时发送两个事件，兼容安卓和iOS
        ExpoAliyunPushModule.moduleInstance?.sendEvent("onNotification",
                                                       ["ext": userInfo,
                                                        "title": title,
                                                        "summary": body])
        
        ExpoAliyunPushModule.moduleInstance?.sendEvent("onNotificationReceivedInApp",
                                                       ["ext": userInfo,
                                                        "title": title,
                                                        "summary": body])
        
        completionHandler(ExpoAliyunPushModule.notificationOptions)
    }
}
