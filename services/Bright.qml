pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
  id: root
  property int maxBright: 0
  property int actualBright: 0
  Process { id: setter }
 
  FileView {
    id: maxBright
    path: "/sys/class/backlight/amdgpu_bl1/max_brightness"
    blockLoading: true
    onLoaded: {
      try {
        root.maxBright = parseInt(text(), 10);
      } catch (e) {
        console.warn("error with max bright:", e);
      }
    }
  }

  FileView {
    id: actualBright
    path: "/sys/class/backlight/amdgpu_bl1/actual_brightness"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      try {
        root.actualBright = parseInt(text(), 10);
      } catch (e) {
        console.warn("error with actual bright:", e);
      }
    }
  }

  function getActualBright() {
    return root.actualBright / root.maxBright;
  }

  function getIcon() {
    let actualBright = getActualBright();

    if (actualBright <= 0.33) return "\u{f00de}"
    if (actualBright > 0.33 && actualBright <= 0.66) return "\u{f00df}"
    return "\u{f00e0}"
  }

  function setBrightByPercentaje(brightPercentaje) {
    setter.command = ["brightnessctl", "set", Math.round(brightPercentaje * 100) + "%"];
    setter.running = true
  }
}
