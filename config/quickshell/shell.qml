import Quickshell
import "./bar"
import "./services"

ShellRoot {
    // ── バー（各スクリーンに1つ）───────────────────────────────
    Variants {
        model: Quickshell.screens
        delegate: Bar {
            required property var modelData
            screen: modelData
        }
    }

    // ── カレンダーポップアップ（各スクリーンに1つ）───────────────
    Variants {
        model: Quickshell.screens
        delegate: Calendar {
            required property var modelData
            screen: modelData
        }
    }

    // ── FileDropウィジェット（各スクリーンに1つ）────────────────
    Variants {
        model: Quickshell.screens
        delegate: FileDropWidget {
            required property var modelData
            screen: modelData
        }
    }

    // ── 通知トースト（プライマリスクリーンに1つ）──────────────────
    NotificationPopup {
        screen: Quickshell.screens[0]
    }
}
