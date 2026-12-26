-- Default apps

-- true in the uwsm-managed session
UWSM = os.getenv("UWSM_FINALIZE_VARNAMES") ~= nil

TERMINAL = "ghostty"
FILE_MANAGER = "dolphin" -- TERMINAL .. " -e yazi"
EDITOR = "gnome-text-editor --new-window"
CALCULATOR = "gnome-calculator"

-- Monitors
MONITOR1 = ""
PRIMARY_MONITOR = MONITOR1

-- Workspaces
NUM_WPM = 10 -- Number of workspaces per monitor (Max 10)
