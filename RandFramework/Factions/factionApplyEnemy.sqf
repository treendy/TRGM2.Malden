// Faction auto-detection for TRGM2.
// Adapted from TRGMRedux by Chase (theace0296) - https://github.com/theace0296/TRGMRedux - GPL-3.0.
// Changes from the original: fills TRGM2's own enemy variables (sRifleman, sTank2APC ...) instead of
// new ones, so every existing mission script works unchanged. From Darren's 2024 prototype: soldiers
// come from one uniform variant (editor sub-category) per mission, the rifleman is the plain
// "Rifleman" role, and vehicles a faction lacks are borrowed from another faction on the same side
// (weakest first) before falling back to vanilla.
//
// Server only. Called from TRGMSetEnemyUnitGlobalVars.sqf when the Enemy Faction setting holds a
// faction class name (the auto-detected entries) instead of one of the numbered built-in factions.
// Anything neither the faction nor a same-side faction has keeps the default set above it (vanilla).
params [["_faction", "", [""]]];

private _data = [_faction] call TRGM_Faction_fnc_Data;
if (count _data == 0) exitWith { diag_log format ["TRGM2 factions: %1 has no usable units, keeping defaults", _faction]; };
private _meta = _data getOrDefault ["_meta", createHashMap];

//--- uniform variant: the editor sub-category most of the faction's fighting soldiers are in
//    (e.g. CSAT "Men" rather than "Men (Urban)" / "Men (Viper)"), so a patrol doesn't mix camo
private _infKeys = ["riflemen","leaders","atsoldiers","aasoldiers","grenadiers","medics","autoriflemen","ammobearers","snipers","engineers","explosivespecs"];
private _subCounts = createHashMap;
{ { private _s = (_meta getOrDefault [_x, [""]]) select 0; _subCounts set [_s, (_subCounts getOrDefault [_s, 0]) + 1]; } forEach (_data getOrDefault [_x, []]); } forEach _infKeys;
private _mainSub = "";
private _best = 0;
{ if (_y > _best) then { _best = _y; _mainSub = _x; }; } forEach _subCounts;

//classes of the main variant if there are any, else the list unchanged (vehicles have no variant)
private _fnc_variant = {
	private _same = _this select { ((_meta getOrDefault [_x, [""]]) select 0) == _mainSub };
	[_this, _same] select (count _same > 0)
};
//first role in the list that the faction has, as an array of class names ([] if none)
private _fnc_list = {
	private _found = [];
	{ if (count (_data getOrDefault [_x, []]) > 0) exitWith { _found = _data get _x; }; } forEach _this;
	_found call _fnc_variant
};
//one random class from the first role it has, or the current value if it has none
private _fnc_one = {
	params ["_keys", "_current"];
	private _list = _keys call _fnc_list;
	if (count _list > 0) then { selectRandom _list } else { _current }
};
private _fnc_many = {
	params ["_keys", "_current"];
	private _list = _keys call _fnc_list;
	if (count _list > 0) then { _list } else { _current }
};

//--- same-side factions to borrow vehicles from: same mod first (class prefix), at most 8 looked at
private _entry = (missionNamespace getVariable ["TRGM_AutoFactionList", []]) select { (_x select 0) == _faction };
private _side = if (count _entry > 0) then { (_entry select 0) select 2 } else { -1 };
private _prefix = (toLower _faction splitString "_") select 0;
private _donors = ((missionNamespace getVariable ["TRGM_AutoFactionList", []]) select { (_x select 2) == _side && {(_x select 0) != _faction} }) apply { _x select 0 };
_donors = ([_donors, [], { [1, 0] select (((toLower _x splitString "_") select 0) == _prefix) }, "ASCEND"] call BIS_fnc_sortBy) select [0, 8];
private _borrowed = [];
//own vehicles from the first role it has; if it has none, the first donor that has any of the
//roles, trying the roles in the order given (callers list the weakest first); else the current value
private _fnc_vehOrBorrow = {
	params ["_ownKeys", "_borrowKeys", "_current", ["_many", false]];
	private _list = _ownKeys call _fnc_list;
	if (count _list == 0) then {
		{
			private _donor = _x;
			private _dd = [_donor] call TRGM_Faction_fnc_Data;
			{ private _l = _dd getOrDefault [_x, []]; if (count _l > 0) exitWith { _list = _l; }; } forEach _borrowKeys;
			if (count _list > 0) exitWith { _borrowed pushBack [_borrowKeys select 0, _donor]; };
		} forEach _donors;
	};
	if (count _list == 0) exitWith { _current };
	if (_many) then { _list } else { selectRandom _list }
};

//--- soldiers
private _r = ["riflemen"] call _fnc_list;
if (count _r == 0) then { _r = ["leaders","autoriflemen","grenadiers","atsoldiers","medics"] call _fnc_list; };
if (count _r == 0) exitWith { diag_log format ["TRGM2 factions: %1 has no riflemen, keeping defaults", _faction]; };
//patrols are mostly sRifleman: the plain rifleman (role Rifleman + plain soldier icon), else one called rifleman
private _plain = _r select { private _m = _meta getOrDefault [_x, ["","",""]]; (_m select 1) == "rifleman" && {(_m select 2) == "iconman"} };
if (count _plain == 0) then { _plain = _r select {"rifleman" in toLower _x}; };
sRifleman = selectRandom ([_r, _plain] select (count _plain > 0));
private _tl = ["leaders","officers","riflemen"] call _fnc_list;
private _tlNamed = _tl select { private _c = toLower _x; ({_x in _c} count ["squadleader","teamleader","_sl","_tl","sergeant","leader"]) > 0 };
if (count _tl > 0) then { sTeamleader = selectRandom ([_tl, _tlNamed] select (count _tlNamed > 0)); };
sATMan = [["atsoldiers","riflemen"], sATMan] call _fnc_one;
sAAMan = [["aasoldiers","atsoldiers","riflemen"], sAAMan] call _fnc_one;
sAmmobearer = [["ammobearers","riflemen"], sAmmobearer] call _fnc_one;
sGrenadier = [["grenadiers","riflemen"], sGrenadier] call _fnc_one;
sMedic = [["medics","riflemen"], sMedic] call _fnc_one;
sMachineGunMan = [["autoriflemen","riflemen"], sMachineGunMan] call _fnc_one;
sSniper = [["snipers","riflemen"], sSniper] call _fnc_one;
sExpSpec = [["explosivespecs","engineers","riflemen"], sExpSpec] call _fnc_one;
sEnemyHeliPilot = [["pilots","riflemen"], sEnemyHeliPilot] call _fnc_one;

//--- vehicles (own first; borrowed weakest first: armed car before APC before tank)
sTank1ArmedCar = [["armedcars","apcs","tanks"], ["armedcars"], sTank1ArmedCar] call _fnc_vehOrBorrow;
sTank2APC = [["apcs","armedcars","tanks"], ["armedcars","apcs"], sTank2APC] call _fnc_vehOrBorrow;
sTank3Tank = [["tanks","apcs","armedcars"], ["armedcars","apcs","tanks"], sTank3Tank] call _fnc_vehOrBorrow;
sAAAVeh = [["antiair","staticaa"], ["staticaa","antiair"], sAAAVeh] call _fnc_vehOrBorrow;
sArtilleryVeh = [["artillery"], ["artillery"], sArtilleryVeh] call _fnc_vehOrBorrow;
sBoatUnit = [["boats"], ["boats"], sBoatUnit] call _fnc_vehOrBorrow;
sMortar = [["mortars"], ["mortars"], sMortar, true] call _fnc_vehOrBorrow;

//militia: same soldiers, lighter vehicles
sTeamleaderMilitia = sTeamleader;
sRiflemanMilitia = sRifleman;
sATManMilitia = sATMan;
sAAManMilitia = sAAMan;
sAmmobearerMilitia = sAmmobearer;
sGrenadierMilitia = sGrenadier;
sMedicMilitia = sMedic;
sMachineGunManMilitia = sMachineGunMan;
sTank1ArmedCarMilitia = [["armedcars","apcs"], ["armedcars"], sTank1ArmedCarMilitia] call _fnc_vehOrBorrow;
sTank2APCMilitia = [["armedcars","apcs"], ["armedcars"], sTank2APCMilitia] call _fnc_vehOrBorrow;
sTank3TankMilitia = [["apcs","armedcars"], ["armedcars","apcs"], sTank3TankMilitia] call _fnc_vehOrBorrow;
sAAAVehMilitia = [["antiair","staticaa"], ["staticaa"], sAAAVehMilitia] call _fnc_vehOrBorrow;
sMortarMilitia = sMortar;

InterogateOfficerClasses = [["officers","leaders"], InterogateOfficerClasses] call _fnc_many;
sideAmmoTruck = [["ammotrucks"], ["ammotrucks"], sideAmmoTruck, true] call _fnc_vehOrBorrow;
DestroyAAAVeh = [["antiair","staticaa"], ["antiair","staticaa"], DestroyAAAVeh, true] call _fnc_vehOrBorrow;

private _transportHelos = (["unarmedhelos"] call _fnc_list) select { getNumber (configFile >> "CfgVehicles" >> _x >> "transportSoldier") >= 6 };
if (count _transportHelos > 0) then { ReinforceVehicle = selectRandom _transportHelos; };
EnemyAirToAirSupports = [["planes"], EnemyAirToAirSupports] call _fnc_many;
EnemyAirToGroundSupports = [["armedhelos","planes"], EnemyAirToGroundSupports] call _fnc_many;
EnemyAirScout = [["uavs","armedhelos"], EnemyAirScout] call _fnc_many;
UnarmedScoutVehicles = [["unarmedcars","trucks"], UnarmedScoutVehicles] call _fnc_many;
EnemyBaseChoppers = [["unarmedhelos","armedhelos"], EnemyBaseChoppers] call _fnc_many;
CheckPointTurret = [["turrets"], ["turrets"], CheckPointTurret, true] call _fnc_vehOrBorrow;

diag_log format ["TRGM2 factions: enemy = %1 (variant %2) | TL %3 R %4 AT %5 AA %6 MG %7 | car %8 APC %9 tank %10 AA %11 arty %12 mortar %13 | borrowed %14",
	_faction, _mainSub, sTeamleader, sRifleman, sATMan, sAAMan, sMachineGunMan, sTank1ArmedCar, sTank2APC, sTank3Tank, sAAAVeh, sArtilleryVeh, sMortar, _borrowed];
