//
//  BachataBeatsApp.swift
//  BachataBeats
//
//  App entry point
//

import SwiftUI

@main
struct BachataBeatsApp: App {
    @StateObject private var container = DependencyContainer()

    var body: some Scene {
        WindowGroup {
            MainView(container: container)
        }
    }
}
