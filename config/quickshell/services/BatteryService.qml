pragma Singleton

import QtQuick
import Quickshell.Services.UPower

// UPower の通知で更新する (ポーリング・プロセス起動なし)
QtObject {
    id: root

    readonly property var _dev: UPower.displayDevice

    readonly property int percent: _dev.isPresent ? Math.round(_dev.percentage * 100) : 100

    // 従来の sysfs の status 文字列と同じ表記に揃える
    readonly property string status: {
        switch (_dev.state) {
            case UPowerDeviceState.Charging:      return "Charging"
            case UPowerDeviceState.Discharging:   return "Discharging"
            case UPowerDeviceState.FullyCharged:  return "Full"
            case UPowerDeviceState.PendingCharge: return "Not charging"
            default:                              return "Full"
        }
    }

    readonly property bool acOnline: !UPower.onBattery

    readonly property string timeLeft: {
        const secs = status === "Charging" ? _dev.timeToFull : _dev.timeToEmpty
        if (!(secs > 0)) return ""
        const h = Math.floor(secs / 3600)
        const m = Math.floor((secs % 3600) / 60)
        return h + ":" + String(m).padStart(2, "0")
    }

    readonly property string icon: {
        const dischargeIcons = ["󰁺","󰁻","󰁼","󰁽","󰁾","󰁿","󰂀","󰂁","󰂂","󰁹"]
        const chargeIcons    = ["󰢜","󰂆","󰂇","󰂈","󰢝","󰂉","󰢞","󰂊","󰂋","󰂅"]
        const idx = Math.min(9, Math.floor(percent / 10))
        return status === "Charging" ? chargeIcons[idx] : dischargeIcons[idx]
    }
}
