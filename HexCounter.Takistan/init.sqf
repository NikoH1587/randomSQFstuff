/// source used: 
/// https://www.redblobgames.com/grids/hexagons/

sleep 0.1;

HEX_TURN = 0;
HEX_DEBUG = true;
0 call BIS_fnc_configViewer;

HEX_SIZE = 1000;
HEX_RADIUS = HEX_SIZE / 2 * sqrt(3);
HEX_DIRS = [
		[1,-1,0],
		[1,0,-1],
		[0,1,-1],
		[-1,1,0],
		[-1,0,1],
		[0,-1,1]
];
HEX_COUNT = 20;
HEX_GRID = [];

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

/// Create hex grid
for "_q" from -HEX_COUNT to HEX_COUNT do {
	for "_r" from -HEX_COUNT to HEX_COUNT do {
		_s = -_q - _r;
		
		if (abs _s <= HEX_COUNT) then {
			_posX = HEX_SIZE * sqrt(3) * (_q + _r * 0.5);
			_posY = HEX_SIZE * 1.5 * _r;
			_pos = [_posX, _posY];
			_roads = _pos nearRoads HEX_RADIUS;
			if (count _roads > 0) then {
				/// [[_coords], _pos, [_nextCells], _counter, [_side, _ap, _hp]];
				HEX_GRID = HEX_GRID + [[[_q, _r, _s], _pos, [], "NAN", [-1, 0, 0]]];			
			};
		};
	};
};

HEX_fnc_isEqualTo = {
	_qrsA = _this select 0;
	_qrsB = _this select 1;
	_result = false;
	if (
		(_qrsA select 0) == (_qrsB select 0) && 
		(_qrsA select 1) == (_qrsB select 1) && 
		(_qrsA select 2) == (_qrsB select 2)			
	) then {_result = true};
	_result
};

/// add neighboring cells
{
	_qrs = _x select 0;
	
	_nco = []; /// nco = next cell over
	
	{
		_qrs2 = [
			(_qrs select 0) + (_x select 0),
			(_qrs select 1) + (_x select 1),
			(_qrs select 2) + (_x select 2)
		];
		
		{
			_qrs3 = _x select 0;
			if ([_qrs2, _qrs3] call HEX_fnc_isEqualTo) then {_nco = _nco + [_qrs2]};
		}forEach HEX_GRID;
	}forEach HEX_DIRS;
	
	_x set [2, _nco];
}forEach HEX_GRID;

/// place counters

_cfgPath = (missionConfigFile >> "HexCounters");
for "_i" from 0 to ((count _cfgPath) - 1) do {
	_cfg = _cfgPath select _i;
	_cfgName = configName _cfg;
	
	_spawn = getArray (_cfg >> "spawn");
	_side = getNumber (_cfg >> "side");
	{
		if ([_x select 0, _spawn] call HEX_fnc_isEqualTo) then {
			_x set [3, _cfgName];
			_x set [4, [_side, 2, 1]];
		};
	}forEach HEX_GRID;
};

HEX_fnc_drawGrid = {
	{
		_marker = createMarker [str (_x select 0), _x select 1];
		_marker setMarkerShape "Ellipse";
		_marker setMarkerBrush "Border";
		_marker setMarkerSize [HEX_RADIUS, HEX_RADIUS];
		
		if (HEX_DEBUG) then {
			_marker2 = createMarker [str (_x select 0) + "_2", _x select 1];
			_marker2 setMarkerType "hd_dot";
			_marker2 setMarkerText str (_x select 0);
		};
	}forEach HEX_GRID;
};

0 call HEX_fnc_drawGrid;

HEX_fnc_drawCounters = {
	{
		///deleteMarker ();
		if (_x select 3 != "NAN") then {
			
		};
	}forEach HEX_GRID;
};

0 call HEX_fnc_drawCounters;

HEX_fnc_area = {
	
	_qrs = _this select 0;
	_radius = _this select 1;
	_result = [];
	
	{
		_qrs2 = _x select 0;
		_q = abs ((_qrs2 select 0) - (_qrs select 0));
		_r = abs ((_qrs2 select 1) - (_qrs select 1));
		_s = abs ((_qrs2 select 2) - (_qrs select 2));
		
		if ((_q + _r + _s) / 2 <= _radius) then {
			_result = _result + [_x];
		};
	}forEach HEX_GRID;
	_result
};

HEX_fnc_path = {
	_fnc_getNco = {
		_qrs = _this;
		_nco = [];
		{
			_qrs2 = _x select 0;
			if ([_qrs, _qrs2] call HEX_fnc_isEqualTo) then {_nco = _x select 2};
		}forEach HEX_GRID;
		_nco
	};
	
	_origin = _this select 0;
	_range = _this select 1;
	_side = _this select 2;
	_old = [_origin];
	
	for "_i" from 1 to _range do {
		_new = [];
		{
			_new = _new + (_x call _fnc_getNco);
		}forEach _old;
		
		{
			_current = _x;
			_found = false;
			
			{
				if ([_x, _current] call HEX_fnc_isEqualTo) then {_found = true};
			}forEach _old;
			
			_obstacle = false;
			
			{
				_info = _x select 4;
				_side2 = _info select 0;
				if (
					[_x select 0, _current] call HEX_fnc_isEqualTo &&
					_side2 != -1 &&
					_side2 != _side
				) then {_obstacle = true};
			}forEach HEX_GRID;
			
			if (!_found && !_obstacle) then {_old = _old + [_x]};
		}forEach _new;
	};
	
	/// remove origin cell
	_result = [];
	
	for "_i" from 1 to ((count _old) - 1) do {
		_result = _result + [_old select _i];
	};
	
	_result
};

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
