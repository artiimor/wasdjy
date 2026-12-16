-- Swaps left Alt and Super with keyd when Hyprland starts (/etc/keyd follows the Mac style).
-- Only if keyd and /etc/keyd/thinkpad.conf exist; needs the keyd group.
-- `keyd bind reset` goes back to /etc/keyd.
local binds = {
	"main.leftalt=layer(meta)",
	"main.leftmeta=layer(alt)",
	-- Rebound with Alt held (A-<key>): a key bound inside a layer loses that layer's modifier
	"alt.left=A-left", "alt.right=A-right", "alt.backspace=A-backspace",
	"alt.c=A-c", "alt.v=A-v", "alt.w=A-w", "alt.f=A-f",
	"alt.space=A-space", "alt.enter=A-enter",
}
for i = 1, 5 do
	table.insert(binds, "alt." .. i .. "=A-" .. i)
	table.insert(binds, "alt+shift." .. i .. "=A-S-" .. i)
end
-- HHKB: no swap (aliases from /etc/keyd/hhkb.conf); last, to override the swap above
table.insert(binds, "main.hhdiamond=layer(meta)")
table.insert(binds, "main.hhalt=layer(alt)")

hl.on("hyprland.start", function()
	hl.exec_cmd("[ -e /etc/keyd/thinkpad.conf ] && command -v keyd >/dev/null && keyd bind reset '"
		.. table.concat(binds, "' '") .. "'")
end)
