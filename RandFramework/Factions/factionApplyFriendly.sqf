// Faction auto-detection for TRGM2.
// Adapted from TRGMRedux by Chase (theace0296) - https://github.com/theace0296/TRGMRedux - GPL-3.0.
// Changes from the original: player loadouts are copied from the matching soldier of the faction
// (setUnitLoadout), and base vehicles go through TRGM2's own "OtherObjects" loadout text.
//
// Server only. Called from TRGMSetFriendlyLoutoutsGlobalVars.sqf when the Friendly Faction setting
// holds a faction class name (the auto-detected entries).
// Sets:
//   TRGM_AutoFriendlyRoleClasses - [[UnitRole, soldier class], ...], read by RandFramework\setLoadout.sqf
//   LoadoutDataDefault           - "OtherObjects:" text for setFriendlyObjects.sqf (only the vehicles the
//                                  faction has; anything else keeps the base's editor-placed default)
params [["_faction", "", [""]]];

TRGM_AutoFriendlyRoleClasses = [];
LoadoutDataDefault = "";

private _data = [_faction] call TRGM_Faction_fnc_Data;
if (count _data == 0) exitWith {
	diag_log format ["TRGM2 factions: %1 has no usable units, keeping default loadouts", _faction];
	publicVariable "TRGM_AutoFriendlyRoleClasses";
};

//one uniform variant (editor sub-category) for the whole team, the one most of the faction's soldiers are in
private _meta = _data getOrDefault ["_meta", createHashMap];
private _subCounts = createHashMap;
{ private _s = (_y select 0); _subCounts set [_s, (_subCounts getOrDefault [_s, 0]) + 1]; } forEach _meta;
private _mainSub = "";
private _best = 0;
{ if (_y > _best) then { _best = _y; _mainSub = _x; }; } forEach _subCounts;
private _fnc_variant = {
	private _same = _this select { ((_meta getOrDefault [_x, [""]]) select 0) == _mainSub };
	[_this, _same] select (count _same > 0)
};
private _fnc_list = {
	private _found = [];
	{ if (count (_data getOrDefault [_x, []]) > 0) exitWith { _found = _data get _x; }; } forEach _this;
	_found call _fnc_variant
};

//UnitRole names used in mission.sqm / recruits ("Recon" roles use the same soldier as the plain role):
//[UnitRole, roles to take the soldier from (first one the faction has), words the best match has in its class name]
private _roleKeys = [
	["Teamleader", ["leaders","officers","riflemen"], ["squadleader","teamleader","_sl","_tl","leader"]],
	["Rifleman", ["riflemen"], ["rifleman"]],
	["ATSpecialist", ["atsoldiers","riflemen"], ["riflemanat","_lat","_at","rpg","smaw","maaws"]],
	["AASpecialist", ["aasoldiers","atsoldiers","riflemen"], ["_aa","stinger","igla"]],
	["Autorifleman", ["autoriflemen","riflemen"], ["autorifleman","_ar","machinegunner"]],
	["Engineer", ["engineers","explosivespecs","riflemen"], ["engineer"]],
	["ExplosiveSpecialist", ["explosivespecs","engineers","riflemen"], ["explosive","demo","sapper"]],
	["Medic", ["medics","riflemen"], ["medic","corpsman","rifleman"]],
	["Pilot", ["pilots","riflemen"], ["helipilot","pilot"]],
	["Sniper", ["snipers","riflemen"], ["sniper","marksman"]],
	["Spotter", ["snipers","riflemen"], ["spotter","marksman","sniper"]],
	["UAVOperator", ["uavops","riflemen"], ["uav"]],
	["Grenadier", ["grenadiers","riflemen"], ["grenadier","_gl"]]
];
{
	_x params ["_role", "_keys", "_words"];
	private _list = _keys call _fnc_list;
	if (count _list > 0) then {
		//prefer a class whose name says the role, then the shortest name (usually the plain version,
		//..._autorifleman rather than ..._autorifleman_1stcav). Not random, so every player with the
		//same role gets the same kit.
		private _named = [];
		if (_role == "Rifleman") then { _named = _list select { private _m = _meta getOrDefault [_x, ["","",""]]; (_m select 1) == "rifleman" && {(_m select 2) == "iconman"} }; };
		if (count _named == 0) then { { private _w = _x; _named = _list select { _w in toLower _x }; if (count _named > 0) exitWith {}; } forEach _words; };
		if (count _named == 0) then { _named = _list; };
		private _pick = ([_named, [], {count _x}, "ASCEND"] call BIS_fnc_sortBy) select 0;
		TRGM_AutoFriendlyRoleClasses pushBack [_role, _pick];
		TRGM_AutoFriendlyRoleClasses pushBack ["Recon" + _role, _pick];
	};
} forEach _roleKeys;
publicVariable "TRGM_AutoFriendlyRoleClasses";

//vehicles, written in the same text format as the hand-made loadouts in TRGMSetFriendlyLoutoutsGlobalVars.sqf
private _transportHelos = (["unarmedhelos"] call _fnc_list) select { getNumber (configFile >> "CfgVehicles" >> _x >> "transportSoldier") >= 8 };
private _lines = [];
private _fnc_one = {
	params ["_name", "_list"];
	if (count _list > 0) then { _lines pushBack format ["%1=%2;", _name, _list select 0]; };
};
private _fnc_many = {
	params ["_name", "_list"];
	if (count _list > 0) then { _lines pushBack format ["%1=[%2];", _name, (_list apply { """" + _x + """" }) joinString ","]; };
};
["AirSupport1", ["armedhelos"] call _fnc_list] call _fnc_one;
["AirSupport2", ["armedhelos"] call _fnc_list] call _fnc_one;
["ArmoredCar", ["armedcars","apcs"] call _fnc_list] call _fnc_one;
["TankorAPC", ["apcs","tanks"] call _fnc_list] call _fnc_one;
["UnarmedCar", ["unarmedcars"] call _fnc_list] call _fnc_one;
["MedicalTruck", ["medicaltrucks"] call _fnc_list] call _fnc_one;
["FuelTruck", ["fueltrucks"] call _fnc_list] call _fnc_one;
["RepairTruck", ["repairtrucks"] call _fnc_list] call _fnc_one;
["AmmoTruck", ["ammotrucks"] call _fnc_list] call _fnc_one;
["MedicalChopper", _transportHelos] call _fnc_one;
["LargeTransportChopper", _transportHelos] call _fnc_one;
["AITransportChopper", _transportHelos] call _fnc_one;
["AIExtractSupuportChopper", _transportHelos] call _fnc_one;
["SmallHeli", ["unarmedhelos"] call _fnc_list] call _fnc_one;
["FriendlyScoutVehicles", ["unarmedcars"] call _fnc_list] call _fnc_many;
["FriendlyCheckpointUnits", ["riflemen"] call _fnc_list] call _fnc_many;
["FriendlyFastResponseVehicles", ["armedcars","unarmedcars"] call _fnc_list] call _fnc_many;
["SupplySupportChopperOptions", _transportHelos] call _fnc_many;
//the CAS support module flies a bombing run, so it needs an armed plane (a helicopter never turns up);
//a faction without one keeps the default plane
["AirSupportOptions", (["planes"] call _fnc_list) select { [_x] call TRGM_Faction_fnc_IsArmed }] call _fnc_many;
["ArtiSupportOptions", ["artillery"] call _fnc_list] call _fnc_many;
["FriendlyUnarmedCar", ["unarmedcars"] call _fnc_list] call _fnc_many;
["FriendlyMedicalTruck", ["medicaltrucks"] call _fnc_list] call _fnc_many;
["FriendlyArmoredCar", ["armedcars","apcs"] call _fnc_list] call _fnc_many;
["FriendlyFuelTruck", ["fueltrucks"] call _fnc_list] call _fnc_many;
["FriendlyJet", ["planes"] call _fnc_list] call _fnc_many;
["FriendlyChopper", (["unarmedhelos"] call _fnc_list) + (["armedhelos"] call _fnc_list)] call _fnc_many;

if (count _lines > 0) then {
	LoadoutDataDefault = "OtherObjects:" + (_lines joinString "");
};

diag_log format ["TRGM2 factions: friendly = %1 | roles %2", _faction, TRGM_AutoFriendlyRoleClasses select {!("Recon" in (_x select 0))}];
diag_log format ["TRGM2 factions: friendly vehicles %1", LoadoutDataDefault];
