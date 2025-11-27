//
//  AppDelegate.swift
//  ColorSphere
//
//  Created by Andrew Zheng (github.com/aheze) on 7/9/24.
//  Copyright © 2024 Andrew Zheng. All rights reserved.
//

import Cocoa
import Combine

class AppDelegate: NSObject, NSApplicationDelegate {
    let globalViewModel = GlobalViewModel()

    var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        globalViewModel.backingWindow = BackingWindow(kind: .backing)
        globalViewModel.backingWindow.makeKeyAndOrderFront(nil)

        let frame = NSScreen.main?.frame ?? NSRect(x: 0, y: 0, width: 1920, height: 1080)

        globalViewModel.addInstance(instance: Instance(frame: NSRect(x: frame.maxX - Constants.defaultWindowSize.width - 40, y: frame.midY - Constants.defaultWindowSize.height, width: Constants.defaultWindowSize.width, height: Constants.defaultWindowSize.height)))
        globalViewModel.addInstance(instance: Instance(frame: NSRect(x: frame.maxX - Constants.defaultWindowSize.width - 320, y: frame.midY - 60, width: Constants.defaultWindowSize.width, height: Constants.defaultWindowSize.height)))
        
        globalViewModel.addInstance(instance: Instance(frame: NSRect(x: frame.maxX - Constants.defaultWindowSize.width - 20, y: frame.midY + 60, width: Constants.defaultWindowSize.width, height: Constants.defaultWindowSize.height)))

        globalViewModel.overlayWindow = BackingWindow(kind: .overlay)
        globalViewModel.overlayWindow.makeKeyAndOrderFront(nil)
        globalViewModel.overlayWindow.level = .floating

        if let menu = NSApplication.shared.mainMenu {
            let item = NSMenuItem(title: "Quit ColorSphere", action: #selector(quit), keyEquivalent: "q")
            menu.items[0].submenu?.addItem(item)
        }
    }

    func applicationWillTerminate(_ aNotification: Notification) {
        // Insert code here to tear down your application
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }
}

extension AppDelegate {
    @objc func quit() {
        NSApplication.shared.terminate(nil)
    }
}
