// Faction auto-detection for TRGM2.
// Adapted from TRGMRedux by Chase (theace0296) - https://github.com/theace0296/TRGMRedux - GPL-3.0.
// Changes from the original: one pass over CfgVehicles for every side, cached for the game session.
//
// Returns every faction (any side) that has at least one placeable soldier and one placeable car:
// [[factionClass, displayName, sideNumber], ...]   sideNumber: 0 OPFOR, 1 BLUFOR, 2 Independent
// Use: private _list = call TRGM_Faction_fnc_List;

private _cacheKey = format ["%1|%2", count (configFile >> "CfgPatches"), count (configFile >> "CfgVehicles")];
private _cached = uiNamespace getVariable ["TRGM_FactionListCache", []];
if (count _cached == 2 && {(_cached select 0) isEqualTo _cacheKey}) exitWith { +(_cached select 1) };

private _hasMan = createHashMap;
private _hasCar = createHashMap;
{
	private _faction = getText (_x >> "faction");
	if (_faction != "") then {
		private _class = configName _x;
		if (_class isKindOf "CAManBase") then {
			_hasMan set [_faction, true];
		} else {
			if (_class isKindOf "Car") then { _hasCar set [_faction, true]; };
		};
	};
} forEach ("getNumber (_x >> 'scope') == 2" configClasses (configFile >> "CfgVehicles"));

private _factions = [];
{
	private _class = configName _x;
	private _side = getNumber (_x >> "side");
	if (_side in [0,1,2] && {_hasMan getOrDefault [_class, false]} && {_hasCar getOrDefault [_class, false]}) then {
		_factions pushBack [_class, getText (_x >> "displayName"), _side];
	};
} forEach ("isClass _x" configClasses (configFile >> "CfgFactionClasses"));

uiNamespace setVariable ["TRGM_FactionListCache", [_cacheKey, _factions]];
+_factions
