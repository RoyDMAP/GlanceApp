//
//  GlanceAppApp.swift
//  GlanceApp Watch App
//
//  Created by Roy Dimapilis on 10/18/25.
//

import SwiftUI

@main
struct GlanceApp: App {
    var body: some Scene {
        WindowGroup {
            GlanceView(vm: GlanceVM())
        }
    }
}
