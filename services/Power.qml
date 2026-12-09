pragma Singleton

import Quickshell
import Quickshell.Services.UPower
import qs.config

Singleton {
  property bool hasBattery: UPower.displayDevice.isPresent
  property bool isCharging: UPower.displayDevice.state === UPowerDeviceState.Charging
  property real powerPercentage: UPower.displayDevice.percentage

  function getColor() {
    if (powerPercentage <= 0.15) {
      return "red";
    }
    if (powerPercentage <= 0.25) {
      return "orange";
    }
    return Theme.ui.fg;
  }

  readonly property var battIdle: ["\uDB80\uDC8E",
                                   "\uDB80\uDC7A",
                                   "\uDB80\uDC7B",
                                   "\uDB80\uDC7C",
                                   "\uDB80\uDC7D",
                                   "\uDB80\uDC7E",
                                   "\uDB80\uDC7F",
                                   "\uDB80\uDC80",
                                   "\uDB80\uDC81",
                                   "\uDB80\uDC82",
                                   "\uDB80\uDC79"]
  readonly property var battCharging: ["\uDB82\uDC9F",
                                       "\uDB82\uDC9C",
                                       "\uDB80\uDC86",
                                       "\uDB80\uDC87",
                                       "\uDB80\uDC88",
                                       "\uDB82\uDC9D",
                                       "\uDB80\uDC89",
                                       "\uDB82\uDC9E",
                                       "\uDB80\uDC8A",
                                       "\uDB80\uDC8B",
                                       "\uDB80\uDC85"]

  function getIcon() {
    const i = Math.max(0, Math.min(10, Math.round(powerPercentage * 10)));
    return (isCharging ? battCharging : battIdle)[i];
  }
}
