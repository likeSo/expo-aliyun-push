//
//  AppLifecycleDelegate.swift
//  ExpoAliyunPush
//
//  Created by Aron on 2025/3/21.
//

import ExpoModulesCore
import CloudPushSDK


public class ExpoAliyunPushAppLifecycleDelegate: ExpoAppDelegateSubscriber {
    
    public func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        if let launchOptions = launchOptions {
            CloudPushSDK.sendNotificationAck(launchOptions)
        }
        if let userInfo = launchOptions?[.remoteNotification] as? [AnyHashable: Any] {
            ExpoAliyunPushModule.initialLaunchingNotification = userInfo
        }
        return true
    }

    public func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        CloudPushSDK.registerDevice(deviceToken) { result in
            if result.success == true {
                // 没有结果就是最好的结果
            } else {
                if ExpoAliyunPushModule.logsEnabled {
                    ExpoAliyunPushModule.moduleInstance?.sendEvent("onLog", ["tag": "REGISTER_PUSH_DEVICE", "msg": result.error?.localizedDescription])
                }
            }
        }
    }
    
    public func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        if ExpoAliyunPushModule.logsEnabled {
            ExpoAliyunPushModule.moduleInstance?.sendEvent("onLog", ["tag": "REGISTER_REMOTE_NOTIFICATION", "msg": error.localizedDescription])
        }
    }
    
    public func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        CloudPushSDK.sendNotificationAck(userInfo)
        
        ExpoAliyunPushModule.moduleInstance?.sendEvent("onNotificationOpened", ["ext": userInfo])
        completionHandler(.noData)
    }
    
    
}
