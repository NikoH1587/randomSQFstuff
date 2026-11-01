/// source used: 
/// https://www.redblobgames.com/grids/hexagons/

sleep 1;
_size = 1500;
_width = 2 * _size;
_height = (sqrt 3) * _size;

HEX_TURN = 0;

0 call BIS_fnc_configViewer;

GRID = [];

for "_col" from 0 to 9 do {
	for "_row" from 0 to 9 do {
		_pos = [_width * _row, _height * _col];
		/// hex magic
		if (_col mod 2 == 0) then {_pos = [(_width * _row) - (_width / 2), _height * _col]};
		
		/// filter out invalid cells
		_locs = nearestLocations [_pos, ["NameCityCapital", "NameCity", "NameVillage", "NameLocal"], _size];
		
		_mod = "NAN";
		/// Possible mods:
		/// "DST" - bombed/destroyed (BIS_fnc_destroyCity)

		_roads = _pos nearRoads _size;
		if (count _roads > 0) then {
			/// "_rowCol", _pos, _mod, _neighbors
			GRID = GRID + ["_row" + "_col", _pos, _mod, []]];
		};
	};
};

{
	_rowCol = _x select 0;
	_pos = _x select 1;
	_mod = _x select 2;
	_nmb = _x select 3;
	
	_marker = createMarker [_rowCol, _pos];
	_marker setMarkerShape "Ellipse";
	_marker setMarkerBrush "Border";
	_marker setMarkerSize [_width / 2, _width / 2];
	_marker2 = createMarker [_rowCol + "_2", _pos];
	_marker2 setMarkerType "hd_dot";
	_marker2 setMarkerText (_rowCol);	
}forEach GRID;

{
	_idx = _forEachIndex;
	_rowCol = _x select 0;
	_row = parseNumber (_rowCol select 0);
	_col = parseNumber (_rowCol select 1);
	_pos = _x select 1;
	_mod = _x select 2;
	_coords = [[0, 1],[1, 1],[1, 0],[1, -1],[0, -1],[-1, 0]];
	if (_col mod 2 == 0) then {_coords = [[0, 1],[1, 0],[0, -1],[-1, 0],[-1, -1],[-1, 1]]};
	_nmb = [];
	{
		_rowCol2 = _x select 0;
		_row2 = parseNumber (_rowCol2 select 0);
		_col2 = parseNumber (_rowCol2 select 1);
		{
			_row3 = _row2 + (_x select 0);
			_col3 = _col2 + (_x select 1);
			
			if (_row3 == _row && _col3 == _col) then {
				_nmb = _nmb + [_rowCol2];
			};
		}forEach _coords;
	}forEach GRID;	
	GRID set [_idx, [_rowCol, _pos, _mod, _nmb, [], 0]];
}forEach GRID;

/// Spawn counters on map
hint str GRID;
_configPath = (missionConfigFile >> "HexCounters");

/// Status of counter:
/// 0 - placeholder (spawns later)
/// 1 - stunned
/// 2 - ready

/// Todo: automatic orbat in diary?

for "_i" from 0 to ((count _configPath) -1) do {
	_cfg = _configPath select _i;
	
	_cfgName = configName _cfg;
	///hint str _cfg;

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
