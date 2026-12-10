pragma Singleton

import Quickshell
import Quickshell.Networking

Singleton {
  // TODO maybe in the future check every posibility of devices. Now i use the first only

  property bool wifi_enabled: Networking.wifiEnabled
  // Wifi adaptator
  property var wifi_device: Networking.devices.values.filter(n => n.type === DeviceType.Wifi)[0]
  // The wifi i'm connected
  property var wifi_connected_network: wifi_device?.networks.values.find(n => n.connected)
  // scanning devices or not. Can change with below function
  property var scannerEnabled: wifi_device?.scannerEnabled

  function onOffWifi() {
    Networking.wifiEnabled = !Networking.wifiEnabled
  }

  function scan_networks() {
    Networking.checkConnectivity();
  }

  function list_available_networks() {
    wifi_device.networks.values
  }

  function change_scanning_state() {
    Wifi.wifi_device.scannerEnabled = !Wifi.wifi_device.scannerEnabled;
  }

  function requirePsk(network) {
    if (network.known || network.connected) {
      return false;
    }

    switch(network.security) {
      case (WifiSecurityType.Open):
        return true;
      case (WifiSecurityType.WpaPsk):
        return true;
      case (WifiSecurityType.Wpa2Psk):
        return true;
      case (WifiSecurityType.Sae):
        return true;
    }
    return false;
  }

  function connectToNetwork(network, psk) {
    // TODO separate in two functions
    if (requirePsk(network)) {
      // TODO if it fails dont store password!
      network.connectWithPsk(psk);
      return;
    }

    if (network.connected) {
      network.disconnect();
      return;
    }

    if (network.known) {
      network.connect();
      return;
    }
  }

  function getNetworkSecurityType(network) {
    return WifiSecurityType.toString(network.security);
  }
}
