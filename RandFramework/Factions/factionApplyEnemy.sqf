// Faction auto-detection for TRGM2.
// Adapted from TRGMRedux by Chase (theace0296) - https://github.com/theace0296/TRGMRedux - GPL-3.0.
// Changes from the original: fills TRGM2's own enemy variables (sRifleman, sTank2APC ...) instead of
// new ones, so every existing mission script works unchanged.
//
// Server only. Called from TRGMSetEnemyUnitGlobalVars.sqf when the Enemy Faction setting holds a
// faction class name (the auto-detected entries) instead of one of the numbered built-in factions.
// Anything the faction doesn't have keeps the default already set above it (vanilla CSAT/FIA).
params [["_faction", "", [""]]];

private _data = [_faction] call TRGM_Faction_fnc_Data;
if (count _data == 0) exitWith { diag_log format ["TRGM2 factions: %1 has no usable units, keeping defaults", _faction]; };

//first role in the list that the faction has, as an array of class names ([] if none)
private _fnc_list = {
	private _found = [];
	{ if (count (_data getOrDefault [_x, []]) > 0) exitWith { _found = _data get _x; }; } forEach _this;
	_found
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

private _r = ["riflemen"] call _fnc_list;
if (count _r == 0) then { _r = ["leaders","autoriflemen","grenadiers","atsoldiers","medics"] call _fnc_list; };
if (count _r == 0) exitWith { diag_log format ["TRGM2 factions: %1 has no riflemen, keeping defaults", _faction]; };
_data set ["riflemen", _r];

//prefer a class actually called rifleman (patrols are mostly made of sRifleman), otherwise leave out
//special forces / JTAC / recon variants so the basic patrol is regular troops
private _plain = _r select {"rifleman" in toLower _x};
if (count _plain == 0) then { _plain = _r select { private _c = toLower _x; ({_x in _c} count ["jtac","_v_","recon","_sf","ctrg","viper","urban","soldieru"]) == 0 }; };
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

sTank1ArmedCar = [["armedcars","apcs","tanks"], sTank1ArmedCar] call _fnc_one;
sTank2APC = [["apcs","armedcars","tanks"], sTank2APC] call _fnc_one;
sTank3Tank = [["tanks","apcs","armedcars"], sTank3Tank] call _fnc_one;
sAAAVeh = [["antiair","staticaa"], sAAAVeh] call _fnc_one;
sArtilleryVeh = [["artillery"], sArtilleryVeh] call _fnc_one;
sBoatUnit = [["boats"], sBoatUnit] call _fnc_one;
sMortar = [["mortars"], sMortar] call _fnc_many;

//militia: same soldiers, lighter vehicles
sTeamleaderMilitia = sTeamleader;
sRiflemanMilitia = sRifleman;
sATManMilitia = sATMan;
sAAManMilitia = sAAMan;
sAmmobearerMilitia = sAmmobearer;
sGrenadierMilitia = sGrenadier;
sMedicMilitia = sMedic;
sMachineGunManMilitia = sMachineGunMan;
sTank1ArmedCarMilitia = [["armedcars","apcs"], sTank1ArmedCarMilitia] call _fnc_one;
sTank2APCMilitia = [["armedcars","apcs"], sTank2APCMilitia] call _fnc_one;
sTank3TankMilitia = [["apcs","armedcars"], sTank3TankMilitia] call _fnc_one;
sAAAVehMilitia = [["antiair","staticaa"], sAAAVehMilitia] call _fnc_one;
sMortarMilitia = sMortar;

InterogateOfficerClasses = [["officers","leaders"], InterogateOfficerClasses] call _fnc_many;
sideAmmoTruck = [["ammotrucks"], sideAmmoTruck] call _fnc_many;
DestroyAAAVeh = [["antiair","staticaa"], DestroyAAAVeh] call _fnc_many;

private _transportHelos = (["unarmedhelos"] call _fnc_list) select { getNumber (configFile >> "CfgVehicles" >> _x >> "transportSoldier") >= 6 };
if (count _transportHelos > 0) then { ReinforceVehicle = selectRandom _transportHelos; };
EnemyAirToAirSupports = [["planes"], EnemyAirToAirSupports] call _fnc_many;
EnemyAirToGroundSupports = [["armedhelos","planes"], EnemyAirToGroundSupports] call _fnc_many;
EnemyAirScout = [["uavs","armedhelos"], EnemyAirScout] call _fnc_many;
UnarmedScoutVehicles = [["unarmedcars","trucks"], UnarmedScoutVehicles] call _fnc_many;
EnemyBaseChoppers = [["unarmedhelos","armedhelos"], EnemyBaseChoppers] call _fnc_many;
CheckPointTurret = [["turrets"], CheckPointTurret] call _fnc_many;

diag_log format ["TRGM2 factions: enemy = %1 | TL %2 R %3 AT %4 AA %5 MG %6 | car %7 APC %8 tank %9 AA %10 arty %11 mortar %12",
	_faction, sTeamleader, sRifleman, sATMan, sAAMan, sMachineGunMan, sTank1ArmedCar, sTank2APC, sTank3Tank, sAAAVeh, sArtilleryVeh, sMortar];
