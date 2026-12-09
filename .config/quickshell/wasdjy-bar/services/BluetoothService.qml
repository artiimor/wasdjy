pragma Singleton

import Quickshell
import Quickshell.Bluetooth

Singleton {
  property bool active: Bluetooth.defaultAdapter?.enabled ?? false
  property var paired_devices: Bluetooth.defaultAdapter?.devices.values.filter(d => d.paired) ?? []

  function on_off_bluetooth() {
    const adapter = Bluetooth.defaultAdapter
    if (adapter) adapter.enabled = !adapter.enabled
  }

  function toggleDevice(device) {
    if (device.connected) {
      device.disconnect()
    } else {
      device.connect()
    }
  }
}
