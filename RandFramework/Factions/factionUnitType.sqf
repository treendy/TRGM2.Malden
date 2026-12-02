// Faction auto-detection for TRGM2.
// Adapted from TRGMRedux by Chase (theace0296) - https://github.com/theace0296/TRGMRedux - GPL-3.0.
// Changes from the original: adds "officers" and "ammobearers" (TRGM2 has an ammo bearer role);
// short codes (ar, at, gl, tl ...) only match a whole "_" separated part of the class name, so
// "rhsusf_army_..." is not taken for an autorifleman; assistants count as ammo bearers.
//
// Sorts a soldier into one TRGM role from its config: icon first, then the engineer/medic/explosive/UAV
// flags, then its callout name, then words in its role/class/display name. Falls back to "riflemen".
// Returns one of: riflemen, leaders, officers, atsoldiers, aasoldiers, engineers, grenadiers, medics,
// autoriflemen, snipers, explosivespecs, pilots, uavops, ammobearers
params [["_cfg", configNull, [configNull]]];
if (isNull _cfg) exitWith { "riflemen" };

private _class = toLower configName _cfg;
private _disp = toLower getText (_cfg >> "displayName");
private _role = toLower getText (_cfg >> "role");
private _icon = toLower getText (_cfg >> "icon");
private _callout = toLower getText (_cfg >> "textSingular");
private _texts = [_role, _class, _disp];
private _tokens = _class splitString "_";

//true if any of the words appears anywhere in the role, class name or display name
private _fnc_has = {
	private _words = _this; //the array of words itself (params would unpack it)
	(({ private _t = _x; ({_x in _t} count _words) > 0 } count _texts) > 0)
};
//true if any of the short codes is a whole part of the class name (o_soldier_ar_f -> "ar")
private _fnc_token = {
	(({_x in _tokens} count _this) > 0)
};
private _fnc_atOrAA = {
	if ((["anti-air","stinger","igla","strela","titan_aa"] call _fnc_has || {["aa"] call _fnc_token}) && {!(["anti-tank","rpg","javelin","titan_at","maaws","smaw"] call _fnc_has) && {!(["at","lat","hat","mat"] call _fnc_token)}}) then {"aasoldiers"} else {"atsoldiers"}
};

//assistants (asst. gunner, RPG assistant, MG assistant) carry spare ammo - TRGM's ammo bearer
if (["assist","asst","ammo bearer","ammobearer","ammo_bearer"] call _fnc_has || {["a"] call _fnc_token}) exitWith { "ammobearers" };
//pilots first: some mods give pilots a leader icon
if (_callout == "pilot" || {["pilot"] call _fnc_has}) exitWith { "pilots" };

switch (_icon) do {
	case "iconmanengineer": { "engineers" };
	case "iconmanmedic": { "medics" };
	case "iconmanexplosive": { "explosivespecs" };
	case "iconmanleader": { "leaders" };
	case "iconmanofficer": { "officers" };
	case "iconmanmg": { "autoriflemen" };
	case "iconmanat": { call _fnc_atOrAA };
	default {
		call {
			if (getNumber (_cfg >> "engineer") == 1) exitWith { "engineers" };
			if (getNumber (_cfg >> "attendant") == 1) exitWith { "medics" };
			if (getNumber (_cfg >> "canDeactivateMines") == 1) exitWith { "explosivespecs" };
			if (getNumber (_cfg >> "uavHacker") == 1) exitWith { "uavops" };
			if (_callout == "pilot" || {["pilot"] call _fnc_has}) exitWith { "pilots" };
			if (_callout == "sniper") exitWith { "snipers" };
			if (_callout == "at soldier") exitWith { call _fnc_atOrAA };
			if (_callout == "machinegunner") exitWith { "autoriflemen" };
			if (_callout == "officer") exitWith { "officers" };
			//the standard role (CfgRoles) as a tie-breaker - only reached when the icon is the plain soldier
			//icon, because many mod units just inherit "Rifleman" (idea from Darren's 2024 prototype)
			if (_role == "combatlifesaver") exitWith { "medics" };
			if (_role == "sapper") exitWith { "explosivespecs" };
			if (_role == "marksman") exitWith { "snipers" };
			if (_role == "machinegunner") exitWith { "autoriflemen" };
			if (_role == "grenadier") exitWith { "grenadiers" };
			if (_role == "missilespecialist") exitWith { call _fnc_atOrAA };
			if (["anti-tank","rpg","launcher","javelin","maaws","smaw"] call _fnc_has || {["at","lat","hat","mat"] call _fnc_token}) exitWith { "atsoldiers" };
			if (["anti-air","stinger","igla","strela"] call _fnc_has || {["aa"] call _fnc_token}) exitWith { "aasoldiers" };
			if (["grenadier"] call _fnc_has || {["gl"] call _fnc_token}) exitWith { "grenadiers" };
			if (["scout","sniper","spotter","marksman","ghillie","sharpshooter"] call _fnc_has) exitWith { "snipers" };
			if (["machinegunner","machine gunner","autorifleman","automatic rifleman"] call _fnc_has || {["ar","mg"] call _fnc_token}) exitWith { "autoriflemen" };
			if (["squad leader","squadleader","team leader","teamleader","commander"] call _fnc_has || {["tl","sl"] call _fnc_token}) exitWith { "leaders" };
			"riflemen"
		};
	};
};
