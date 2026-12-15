pragma Singleton

import QtQuick
import Quickshell.Bluetooth

// BlueZ からの通知で更新する (ポーリング・bluetoothctl 起動なし)
QtObject {
    id: root

    readonly property var _adapter: Bluetooth.defaultAdapter

    readonly property bool powered: _adapter?.enabled ?? false

    readonly property string connectedDevice: {
        if (!_adapter) return ""
        for (const d of _adapter.devices.values)
            if (d.connected) return d.name || d.deviceName || ""
        return ""
    }

    readonly property string icon: !powered         ? "󰂲"
                                 : connectedDevice  ? "󰂱"
                                 :                    "󰂯"

    function toggle() { if (_adapter) _adapter.enabled = !_adapter.enabled }
}
