// Faction auto-detection for TRGM2.
// Adapted from TRGMRedux by Chase (theace0296) - https://github.com/theace0296/TRGMRedux - GPL-3.0.
// Changes from the original: one hash map of role -> class names for soldiers and vehicles together,
// cached for the game session.
//
// Returns a hash map for one faction class, e.g. "rhs_faction_msv":
//   soldier keys: see TRGM_Faction_fnc_UnitType     vehicle keys: see TRGM_Faction_fnc_VehicleType
//   each value is an array of class names (missing key = the faction has none of that kind)
//   plus "_meta": hash map of soldier class -> [editor sub-category, role, icon] (lower case), used to
//   keep one uniform variant per mission and to find the plain rifleman (idea from Darren's 2024 prototype)
// Use: private _data = ["rhs_faction_msv"] call TRGM_Faction_fnc_Data;
params [["_faction", "", [""]]];

private _cache = uiNamespace getVariable "TRGM_FactionDataCache";
if (isNil "_cache") then {
	_cache = createHashMap;
	uiNamespace setVariable ["TRGM_FactionDataCache", _cache];
};
if (_faction in _cache) exitWith { _cache get _faction };

private _data = createHashMap;
private _meta = createHashMap;
_data set ["_meta", _meta];
private _fnc_add = {
	params ["_key", "_class"];
	if (_key == "") exitWith {};
	private _list = _data getOrDefault [_key, []];
	_list pushBackUnique _class;
	_data set [_key, _list];
};

{
	private _class = configName _x;
	if (_class isKindOf "CAManBase") then {
		if !([_x] call TRGM_Faction_fnc_IgnoreUnit) then {
			[[_x] call TRGM_Faction_fnc_UnitType, _class] call _fnc_add;
			_meta set [_class, [toLower getText (_x >> "editorSubcategory"), toLower getText (_x >> "role"), toLower getText (_x >> "icon")]];
		};
	} else {
		if (_class isKindOf "AllVehicles" || {_class isKindOf "StaticWeapon"}) then {
			[[_class] call TRGM_Faction_fnc_VehicleType, _class] call _fnc_add;
		};
	};
} forEach (format ["getNumber (_x >> 'scope') == 2 && {getText (_x >> 'faction') == '%1'}", _faction] configClasses (configFile >> "CfgVehicles"));

_cache set [_faction, _data];
diag_log format ["TRGM2 factions: %1 -> %2", _faction, ((keys _data) - ["_meta"]) apply {[_x, count (_data get _x)]}];
_data
