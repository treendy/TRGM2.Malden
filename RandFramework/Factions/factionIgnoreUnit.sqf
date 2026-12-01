// Faction auto-detection for TRGM2.
// Adapted from TRGMRedux by Chase (theace0296) - https://github.com/theace0296/TRGMRedux - GPL-3.0.
// true = leave this soldier out (unarmed, virtual, crew, support/assistant roles).
params [["_cfg", configNull, [configNull]]];
if (isNull _cfg) exitWith { true };

private _class = toLower configName _cfg;
private _role = toLower getText (_cfg >> "role");
private _icon = toLower getText (_cfg >> "icon");

if ((getArray (_cfg >> "weapons") - ["Throw","Put"]) isEqualTo []) exitWith { true };
if (_icon == "iconmanvirtual") exitWith { true };
if (({_x in _role} count ["unarmed","assistant"]) > 0) exitWith { true };
if (({_x in _class} count ["support","crew","unarmed","_vr_","virtual"]) > 0) exitWith { true };
false
