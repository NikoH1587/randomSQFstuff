/// get vehicle cfg name
copyToClipBoard typeOf this;

fnc_findNeighbors = {
	_rowCol = _this;
	_coords = [[0, 1],[1, 1],[1, 0],[1, -1],[0, -1],[-1, 0]];
	if ((_rowCol select 1) mod 2 == 0) then {_coords = [[0, 1],[1, 0],[0, -1],[-1, 0],[-1, -1],[-1, 1]]};
	_neighbors = [];
	{
		_rowCol2 = _x select 0;
		{
			_row = (_rowCol select 0) + (_x select 0);
			_col = (_rowCol select 1) + (_x select 1);
			
			if ((_rowCol2 select 0) == _row && (_rowCol2 select 1) == _col) then {
				_neighbors = _neighbors + [_rowCol2];
			};
		}forEach _coords;
	}forEach GRID;
	_neighbors
};

_test = [1,0] call fnc_findNeighbors;
hint str _test;

_rando = GRID select floor random count GRID;

{
	(str _x) setMarkerColor "ColorWhite";
}forEach (_rando select 3);

0 call BIS_fnc_configViewer

class HexWest
{
	class 1stGoy
	{
		icon = "b_inf";
		speed = 1; /// 0 = static, 1 = slow, 2 = fast, 3 = teleport
		isHq = false;
		canStun = false; /// Is artillery / aircraft
		spawn = [1, 0];
		spawnVehs = false; /// Spawn random vehicle when not in battle
		side = "West";
		faction = "BIS_US";
		type = "Infantry";
		groups = [
			"US_RifleSquad",
			"US_RifleSquad",
			"US_RifleSquad",
			"US_RifleSquad"
		];
		vehicles = [
			"MTVR_DES_EP1",
			"MTVR_DES_EP1"
		];
	};
};

for "_i" from 0 to 10 do {
	_randomPos = [getPos player, 0, 250, 25, 0, 0.25, 0, [], []] call BIS_fnc_findSafePos;
	_dynObj = [_randomPos, random 360, ["us_army"], 0] call BIS_fnc_objectsMapper;
	{
		_group = createGroup west;
		[_x, _group] call BIS_fnc_spawnCrew;
		if (count units _group == 0) then {deleteGroup _group};
		
		
	}forEach _dynObj;
};

[getPos player, 250, 1111, []] call BIS_fnc_destroyCity;

{
	_side = getText (_x >> "side");
	_icon = getText (_x >> "icon");
	_name = getText (_x >> "name");
	_spawnPos = getArray (_x >> "spawnPos");
	_spawnTurn = getNumber (_x >> "spawnTurn");
	
	_speed = getNumber (_x >> "speed");
	_spawn = getNumber (_x >> "spawn");
	_isHQ = getNumber (_x >> "isHQ");
	_stun = getNumber (_x >> "stun");
	
	_dynObj = getArray (_x >> "dynObj");
	_vehicles = getArray (_x >> "vehicles");
	_groups = getArray (_x >> "groups");	
}ForEach _configPath;

for "_i" from 0 to (count _configPath) do {
	_cfg = _configPath select _i;
	
	_cfgName = configName _x;
	hint str _cfg;

	_side = getText (_cfg >> "side");
	_icon = getText (_cfg >> "icon");
	_name = getText (_cfg >> "name");
	_spawnPos = getArray (_cfg >> "spawnPos");
	_spawnTurn = getNumber (_cfg >> "spawnTurn");
	
	_speed = getNumber (_cfg >> "speed");
	_spawn = getNumber (_cfg >> "spawn");
	_isHQ = getNumber (_cfg >> "isHQ");
	_stun = getNumber (_cfg >> "stun");
	
	_dynObj = getArray (_cfg >> "dynObj");
	_vehicles = getArray (_cfg >> "vehicles");
	_groups = getArray (_cfg >> "groups");	
};

for "_i" from 0 to ((count _configPath) -1) do {
	_cfg = _configPath select _i;
	
	_cfgName = configName _cfg;
	hint str _cfg;

	_side = getText (_cfg >> "side");
	_icon = getText (_cfg >> "icon");
	_name = getText (_cfg >> "name");
	_spawnPos = getArray (_cfg >> "spawnPos");
	_spawnPosX = _spawnPos select 0;
	_spawnPosY = _spawnPos select 1;
	_spawnTurn = getNumber (_cfg >> "spawnTurn");
	
	_speed = getNumber (_cfg >> "speed");
	_spawn = getNumber (_cfg >> "spawn");
	_isHQ = getNumber (_cfg >> "isHQ");
	_stun = getNumber (_cfg >> "stun");
	
	_dynObj = getArray (_cfg >> "dynObj");
	_vehicles = getArray (_cfg >> "vehicles");
	_groups = getArray (_cfg >> "groups");
	
	{
		if (((_x select 0) select 0) == _spawnPosX && ((_x select 0) select 1) == _spawnPosY) then {
			_orig = _x;
			_new = _orig set [4, [_cfgName]];
		};
	}forEach GRID;
};

{
	_idx = _forEachIndex;
	_rowCol = _x select 0;
	_pos = _x select 1;
	_mod = _x select 2;
	_coords = [[0, 1],[1, 1],[1, 0],[1, -1],[0, -1],[-1, 0]];
	if ((_rowCol select 1) mod 2 == 0) then {_coords = [[0, 1],[1, 0],[0, -1],[-1, 0],[-1, -1],[-1, 1]]};
	_nmb = [];
	{
		_rowCol2 = _x select 0;
		{
			_row = (_rowCol select 0) + (_x select 0);
			_col = (_rowCol select 1) + (_x select 1);
			
			if ((_rowCol2 select 0) == _row && (_rowCol2 select 1) == _col) then {
				_nmb = _nmb + [_rowCol2];
			};
		}forEach _coords;
	}forEach GRID;	
	GRID set [_idx, [_rowCol, _pos, _mod, _nmb, "NONE", 0]];
}forEach GRID;

/// Spawn counters on map

_configPath = (missionConfigFile >> "HexCounters");

for "_i" from 0 to ((count _configPath) -1) do {
	_cfg = _configPath select _i;
	
	_cfgName = configName _cfg;

	_side = getText (_cfg >> "side");
	_icon = getText (_cfg >> "icon");
	_name = getText (_cfg >> "name");
	_spawnPos = getArray (_cfg >> "spawnPos");
	_spawnPosX = _spawnPos select 0;
	_spawnPosY = _spawnPos select 1;
	_spawnTurn = getNumber (_cfg >> "spawnTurn");
	
	_speed = getNumber (_cfg >> "speed");
	_spawn = getNumber (_cfg >> "spawn");
	_isHQ = getNumber (_cfg >> "isHQ");
	_stun = getNumber (_cfg >> "stun");
	
	_dynObj = getArray (_cfg >> "dynObj");
	_vehicles = getArray (_cfg >> "vehicles");
	_groups = getArray (_cfg >> "groups");
	
	{
		_idx = _forEachIndex;
		_row = (_x select 0) select 0;
		_col = (_x select 0) select 1;
		
		if (_row == _spawnPosX &&_col == _spawnPosY) then {
			_x set [4, _cfgName];
		};
	}forEach GRID;
};

{
	_rowCol = _x select 0;
	_pos = _x select 1;
	_coy = _x select 4;
	
	_marker = createMarker [str _rowCol, _pos];
	_marker setMarkerShape "Ellipse";
	_marker setMarkerBrush "Border";
	_marker setMarkerSize [_width / 2, _width / 2];
	if (_coy != "NONE") then {
		_marker2 = createMarker [str _rowCol + "_2", _pos];
		_cfg = (missionConfigFile >> "HexCounters" >> _coy);
		_icon = getText (_cfg >> "icon");
		_name = getText (_cfg >> "name");
		_marker2 setMarkerType _icon;
		_marker2 setMarkerText _name;
		_marker2 setMarkerSize [2, 2];
	};
	
}forEach GRID;


HEX_fnc_range = {
	_pos = _this select 0;
	_range = (_this select 1) * 1000;
	_side = _this select 2;
	_result = [];
	{
		_row = _x select 0;
		_col = _x select 1;
		_pos2 = _x select 2;
		_side = _x select 6;
		
		if (_pos distance _pos2 <= _range) then {
			_result = _result + [[_row, _col]];
		};
	}forEach HEX_GRID;
	_result
};

sleep 1;
_tempPos = (HEX_GRID select 0) select 2;
systemchat str ([_tempPos, 1, 1] call HEX_fnc_range);

0 call HEX_fnc_drawCounters;

_test = [[5, 2, -7], 3] call HEX_fnc_area;
{
	_pos = _x select 1;
	_marker = createMarker [str _pos + "_3", _pos];
	_marker setMarkerType "hd_destroy";
}forEach _test;

_test2 = [[5, 2, -7], 3, 1] call HEX_fnc_path;
{
	_qrs = _x;
	{
		_qrs2 = _x select 0;
		if ([_qrs, _qrs2] call HEX_fnc_isEqualTo) then {
			_marker = createMarker [str (_x select 0) + "_4", _x select 1];
			_marker setMarkerType "hd_objective";	
		};
	}forEach HEX_GRID;
}forEach _test2;


HEX_fnc_fow = {
	_side = _this select 0;
	_qrs = _this select 1;
	_allSeen = [];
	
	{
		_qrs2 = _x select 0;
		_counter = _x select 3;
		_array = _x select 4;
		_side2 = _array select 0;
		
		if (_side == _side2) then {
			_radius = getNumber (missionConfigFile >> "HexCounters" >> _counter >> "recon");
			_seen = ([_qrs2, _radius] call HEX_fnc_area) select 0;
			_allSeen = _allSeen + [_seen];
		};
	}forEach HEX_GRID;
	
	systemChat str _allSeen;
	_result = false;
	{}forEach _allSeen;
	_result
};

/// Todo:
/// Action Points system
/// Move = 1ap
/// Attack = 1ap
///
/// Strike = -1ap
/// New turn = +1ap
/// 
/// Lose logi = -1ap / turn
/// Retreat = -1ap (stuck next turn, retreat point?)
///
/// Day cycle
/// Dawn
/// Day
/// Dusk
/// Night
///
/// weather cycle
/// random? + forecast?
///
/// side config:
/// -1 = no_side, 0 = east, 1 = west, 2 = resistance