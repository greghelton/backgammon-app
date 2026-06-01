//
//  BackgammonAppApp.swift
//  BackgammonApp
//
//  Created by Gregory Helton on 5/11/26.
//

import SwiftUI
import UIKit

@main
struct BackgammonAppApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        return .landscape
    }
}
