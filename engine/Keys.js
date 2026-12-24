.pragma library

// The toggle shortcut, bound for this session through `hyprctl eval`, and
// only when nothing else uses the keys.

var DEFAULT = "SUPER + ALT + P"
var TAG = "OmaPeg:"

function luaBind(keys) {
    return 'hl.bind("' + keys + '", hl.dsp.global("omapeg:toggle"), { description = "OmaPeg: open or minimize the game" })'
}
function luaUnbind(keys) { return 'hl.unbind("' + keys + '")' }

var MODS = { SHIFT: 1, CAPS: 2, CTRL: 4, CONTROL: 4, ALT: 8, MOD2: 16, MOD3: 32, SUPER: 64, MOD4: 64, WIN: 64, MOD5: 128 }
function hyprKey(keys) {
    var parts = String(keys).split("+").map(function (s) { return s.trim().toUpperCase() }).filter(function (s) { return s })
    var key = parts.pop() || ""
    var mask = 0
    for (var i = 0; i < parts.length; i++) mask |= (MODS[parts[i]] || 0)
    return { mask: mask, key: key }
}

function same(b, want) {
    return (b.submap || "") === "" && b.modmask === want.mask && String(b.key).toUpperCase() === want.key
}

// an OmaPeg bind on these keys that this shell did not make (a previous shell died)
function ours(binds, keys) {
    var want = hyprKey(keys)
    for (var i = 0; i < binds.length; i++)
        if (same(binds[i], want) && String(binds[i].description || "").indexOf(TAG) === 0) return true
    return false
}

function taken(binds, keys) {
    var want = hyprKey(keys)
    for (var i = 0; i < binds.length; i++)
        if (same(binds[i], want) && String(binds[i].description || "").indexOf(TAG) !== 0) return true
    return false
}
