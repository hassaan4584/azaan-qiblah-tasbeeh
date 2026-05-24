//
//  AzaanQiblaTasbeehApp.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import SwiftUI
import SwiftData
import UIKit
import UserNotifications

final class PrayerNotificationDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        Task {
            await PrayerNotificationManager.shared.removeDeliveredPrayerNotifications()
        }
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        Task {
            await PrayerNotificationManager.shared.removeDeliveredPrayerNotifications(
                keeping: notification.request.identifier
            )
        }
        completionHandler([.banner, .list, .sound])
    }
}

@main
struct AzaanQiblaTasbeehApp: App {
    @UIApplicationDelegateAdaptor(PrayerNotificationDelegate.self) private var notificationDelegate
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
