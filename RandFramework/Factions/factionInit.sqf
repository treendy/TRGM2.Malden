// Faction auto-detection for TRGM2.
// Adapted from TRGMRedux by Chase (theace0296) - https://github.com/theace0296/TRGMRedux - GPL-3.0.
//
// Compiles the faction functions (TRGM_Faction_fnc_*). Run once per machine before they are used;
// TRGMSetUnitGlobalVars.sqf does this. Loaded with compile rather than CfgFunctions so the files can be
// edited while Arma is open (CfgFunctions keeps its files locked for the whole game session).
if (!isNil "TRGM_Faction_fnc_List") exitWith {};
uiNamespace setVariable ["TRGM_FactionDataCache", nil]; //rebuilt per mission, so a code change can't leave stale data behind
{
	missionNamespace setVariable ["TRGM_Faction_fnc_" + _x, compileFinal preprocessFileLineNumbers format ["RandFramework\Factions\faction%1.sqf", _x]];
} forEach ["List", "IgnoreUnit", "UnitType", "IsArmed", "VehicleType", "Data", "ApplyEnemy", "ApplyFriendly"];
