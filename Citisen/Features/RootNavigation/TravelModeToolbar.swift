import SwiftUI
import UIKit

/// Only the selector changes. The map stays in a single SwiftUI hierarchy.
struct TravelModeToolbar: UIViewRepresentable {
    @Environment(UserPreferencesService.self)
    private var prefs
    @Environment(AppRouter.self)
    private var router

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> UITabBar {
        let bar = UITabBar()
        bar.delegate = context.coordinator
        let press = UILongPressGestureRecognizer(
            target: context.coordinator, action: #selector(Coordinator.customize(_:))
        )
        press.delegate = context.coordinator
        bar.addGestureRecognizer(press)
        return bar
    }

    func updateUIView(_ bar: UITabBar, context: Context) {
        let modes = prefs.tabBarOrder
        if context.coordinator.modes != modes {
            context.coordinator.modes = modes
            bar.items = modes.enumerated().map { index, mode in
                UITabBarItem(title: mode.displayName, image: UIImage(systemName: mode.iconSymbol), tag: index)
            }
        }
        context.coordinator.select = { index in
            guard prefs.activeModeIndex != index else { return }
            if case .modePicker = router.presentedSheet { return }
            router.dismissSheet()
            prefs.activeModeIndex = index
        }
        context.coordinator.pick = { slot in
            router.present(.modePicker(slotIndex: slot))
        }
        bar.itemPositioning = .fill
        bar.tintColor = UIColor(prefs.activeMode.color)
        if let items = bar.items, items.indices.contains(prefs.activeModeIndex) {
            bar.selectedItem = items[prefs.activeModeIndex]
        }
    }

    final class Coordinator: NSObject, UITabBarDelegate, UIGestureRecognizerDelegate {
        var modes: [TravelMode] = []
        var select: ((Int) -> Void)?
        var pick: ((Int) -> Void)?

        func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
            select?(item.tag)
        }

        // The native selection gesture starts tracking before a hold is recognized.
        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            true
        }

        @objc
        func customize(_ gesture: UILongPressGestureRecognizer) {
            guard gesture.state == .began, let bar = gesture.view, bar.bounds.width > 0 else { return }
            let fraction = gesture.location(in: bar).x / bar.bounds.width
            let offset = Int(fraction * CGFloat(modes.count))
            let index = bar.effectiveUserInterfaceLayoutDirection == .rightToLeft ? modes.count - offset - 1 : offset
            if let slot = TabBarLayout.slotIndex(forOrderIndex: index) {
                pick?(slot)
            }
        }
    }
}

// MARK: - Pure layout helper (testable)

enum TabBarLayout {
    /// Maps a tab-bar order index (5 visual slots, middle one is the centerpiece) to a
    /// stored mode-picker slot index (0...3). Returns nil for the centerpiece slot.
    static func slotIndex(forOrderIndex orderIndex: Int) -> Int? {
        switch orderIndex {
        case 0, 1: return orderIndex
        case 3: return 2
        case 4: return 3
        default: return nil
        }
    }
}
