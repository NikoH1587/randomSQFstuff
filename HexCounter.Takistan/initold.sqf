/// source used: 
/// https://www.redblobgames.com/grids/hexagons/

sleep 1;
HEX_SIZE = 250;
_width = 2 * HEX_SIZE;
_height = (sqrt 3) * HEX_SIZE;

HEX_TURN = 0;

HEX_DEBUG = true;

0 call BIS_fnc_configViewer;

HEX_GRID = [];

/// sizes:
/// 0 = Platoon - 1-4 groups
/// 1 = Company - 3-4 Platoons - 12 groups

/// 2 = Batallion - 12 groups+

/// Selecting units that participate in battle:
/// 1 Coy + 1 Plt
/// 1 Btn

/// 1 counter / cell

/// Non-player side commanded by hetman?

/// Storage container for Counters:

for "_col" from 0 to 15 do {
	for "_row" from 0 to 15 do {
		_pos = [_width * _row, _height * _col];
		/// hex magic
		if (_col mod 2 == 0) then {_pos = [(_width * _row) - (_width / 2), _height * _col]};

		_roads = _pos nearRoads HEX_SIZE;
		if (count _roads > 0) then {	
			HEX_GRID = HEX_GRID + [[_row, _col, _pos, [], "NONE", [], -1]];
			
			_marker = createMarker ["HEX_G_" + (str _row) + (str _col), _pos];
			_marker setMarkerShape "Ellipse";
			_marker setMarkerBrush "Border";
			_marker setMarkerSize [HEX_SIZE, HEX_SIZE];
			
			if (HEX_DEBUG) then {
				_marker2 = createMarker ["HEX_D_" + (str _row) + (str _col), _pos];	
				_marker2 setMarkerType "hd_dot";
				_marker2 setMarkerText ((str _row) + str _col);
			};
		};
	};
};

/// place counters on grid
_configPath = (missionConfigFile >> "HexCounters");

for "_i" from 0 to ((count _configPath) -1) do {
	_cfg = _configPath select _i;
	
	_cfgName = configName _cfg;

	_spawnX = getNumber (_cfg >> "spawnX");
	_spawnY = getNumber (_cfg >> "spawnY");
	_cfgSide = getNumber (_cfg >> "side");
	{
		_row = _x select 0;
		_col = _x select 1;
		
		if (_row == _spawnX &&_col == _spawnY) then {
			_x set [4, _cfgName];
			_x set [6, _cfgSide];			
		};
	}forEach HEX_GRID;
};

/// get hex neighbors

{
	_idx = _forEachIndex;
	_row = _x select 0;
	_col = _x select 1;
	_pos = _x select 2;

	_coords = [[0, 1],[1, 1],[1, 0],[1, -1],[0, -1],[-1, 0]];
	if (_col mod 2 == 0) then {_coords = [[0, 1],[1, 0],[0, -1],[-1, 0],[-1, -1],[-1, 1]]};
	_nmb = [];
	{
		_row2 = _row + (_x select 0);
		_col2 = _col + (_x select 1);
		
		{
			if ((_x select 0) == _row2 && (_x select 1) == _col2) then {
				_nmb = _nmb + [[_row2, _col2]];
			};
		}forEach HEX_GRID;
	}forEach _coords;
	_x set [3, _nmb];
}forEach HEX_GRID;

HEX_fnc_drawCounters = {
	/// remove old markers
	{
		_row = str (_x select 0);
		_col = str (_x select 1);
		deleteMarker ("HEX_C_" + _row + _col);
		deleteMarker ("HEX_C2_" + _row + _col);
	}ForEach HEX_GRID;
	
	{
		_row = str (_x select 0);
		_col = str (_x select 1);
		_pos = _x select 2;
		_nbm = _x select 3;
		_counter = _x select 4;
		_status = _x select 5;
		
		if (_counter != "NONE") then {
			_cfg = (missionConfigFile >> "HexCounters" >> _counter);
			_icon = getText (_cfg >> "icon");
			_name = getText (_cfg >> "name");
			_size = getNumber (_cfg >> "size");
			_size2 = "group_0";
			if (_size == 0) then {_size2 = "group_3"};
			if (_size == 1) then {_size2 = "group_4"};
			if (_size == 2) then {_size2 = "group_5"};
			
			_marker = createMarker ["HEX_C_" + _row + _col, _pos];
			_marker setMarkerType _icon;
			_marker setMarkerText _name;
			_marker setMarkerSize [1.5, 1.5];
			///if (_stun) then {_marker setMarkerAlpha 0.5};
			
			_marker2 = createMarker ["HEX_C2_" + _row + _col, _pos];
			_marker2 setMarkerType _size2;
			_marker2 setMarkerSize [1.5, 1.5];
		};
	}forEach HEX_GRID;
};
/// function to find nearest x cells (pathfind)?

HEX_fnc_path = {
	
	_fnc_getNmb = {
		_row = _this select 0;
		_col = _this select 1;

		_nmb = [];
		{
			if (_x select 0 == _row && _x select 1 == _col) then {
				_nmb = _x select 3;
			};
		}forEach HEX_GRID;
		_nmb
	};
	
	_row0 = _this select 0;
	_col0 = _this select 1;
	_rng = _this select 2;
	_side = _this select 3;
	_old = [[_row0, _col0]];
	
	for "_i" from 1 to _rng do {
		_new = [];
		{
			_new = _new + ([_x select 0, _x select 1] call _fnc_getNmb);
		}forEach _old;
		
		{
			_found = false;
			_row = _x select 0;
			_col = _x select 1;
			
			{
				if (_x select 0 == _row && _x select 1 == _col) then {_found = true};
			}ForEach _old;
			
			_obstacle = false;
			
			{
				if (_row == _x select 0 && _col == _x select 1 && _x select 6 != -1 && _x select 6 != _side) then {
					_obstacle = true;
				};
			}forEach HEX_GRID;
			
			if (!_found && !_obstacle) then {_old = _old + [_x]};
		}forEach _new;
	};
	
	/// remove origin cell
	
	_result = [];
	for "_i" from 1 to ((count _old) -1) do {
		_result = _result + [_old select _i];
	};
	
	_result;
};

HEX_fnc_range = {
	_fnc_distance = {
		_row1 = _this select 0;
		_col1 = _this select 1;
		_row2 = _this select 2;
		_col2 = _this select 3;
		
		_x1 = _col1;
		_z1 = _row1 - (( _col1 - (_col1 mod 2))/ 2);
		_y1 = -_x1 - _z1;
		
		_x2 = _col2;
		_z2 = _row2 - (( _col2 - (_col2 mod 2))/ 2);
		_y = -_x2 - _z2;
		
		(abs (_x1 - _x2) + abs (_y1 - _y2) + abs (_z1 - _z2)) / 2
	};
};

sleep 1;
_tempPos = (HEX_GRID select 0) select 2;
systemchat str ([_tempPos, 1, 1] call HEX_fnc_range);

0 call HEX_fnc_drawCounters;
