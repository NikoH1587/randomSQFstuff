/// source used: 
/// https://www.redblobgames.com/grids/hexagons/

sleep 0.1;

HEX_TURN = 0;
HEX_DEBUG = true;
0 call BIS_fnc_configViewer;

HEX_SIZE = 750;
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
/// [_qrs, _pos, _nextCells];
HEX_GRID = [];
/// [_gridID, _cfg, _ap, _hp]
HEX_COUNTERS = [];


for "_q" from -HEX_COUNT to HEX_COUNT do {
	for "_r" from -HEX_COUNT to HEX_COUNT do {
		_s = -_q - _r;
		
		if (abs _s <= HEX_COUNT) then {
			_posX = HEX_SIZE * sqrt(3) * (_q + _r * 0.5);
			_posY = HEX_SIZE * 1.5 * _r;
			_pos = [_posX, _posY];
			_roads = _pos nearRoads HEX_RADIUS;
			if (count _roads > 0) then {
				/// [[_coords], _pos, [_nextCells]];
				HEX_GRID = HEX_GRID + [[[_q, _r, _s], _pos, []]];			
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

/// create counters

_cfgPath = (missionConfigFile >> "HexCounters");
for "_i" from 0 to ((count _cfgPath) - 1) do {
	_cfg = _cfgPath select _i;
	_cfgName = configName _cfg;
	_spawn = getArray (_cfg >> "spawn");

	{
		_hexID = _forEachIndex;
		if ([_x select 0, _spawn] call HEX_fnc_isEqualTo) then {
			HEX_COUNTERS = HEX_COUNTERS + [[_hexID, _cfgName, 1, 1]];
		};
	}forEach HEX_GRID;
};

HEX_fnc_drawGrid = {
	{
		_marker = createMarker ["HEX_" + str _forEachIndex, _x select 1];
		_marker setMarkerShape "Ellipse";
		_marker setMarkerBrush "Border";
		_marker setMarkerSize [HEX_RADIUS, HEX_RADIUS];
		_marker setMarkerAlpha 0.25;
		
		if (HEX_DEBUG) then {
			_marker2 = createMarker ["HEXD_" + str _forEachIndex, _x select 1];
			_marker2 setMarkerType "hd_dot";
			_marker2 setMarkerText str (_x select 0);
		};
	}forEach HEX_GRID;
};

0 call HEX_fnc_drawGrid;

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
			_result = _result + [_forEachIndex];
		};
	}forEach HEX_GRID;
	_result
};

_debugAP = HEX_COUNTERS select 1;
_debugAP set [2, 0];

HEX_fnc_drawCounters = {
	_side = _this;
	_seen = [];
	
	{
		_hexID = _x select 0;
		_cfgName = _x select 1;
		_ap = _x select 2;
		_hp = _x select 3;
		
		_cfg = (missionConfigFile >> "HexCounters" >> _cfgName);
		_side2 = getNumber (_cfg >> "side");
		_recon = getNumber (_cfg >> "recon");
		
		_hex = HEX_GRID select _hexID;
		_qrs = _hex select 0;
		_pos = _hex select 1;
		
		if (_side == _side2) then {
			_seen = _seen + ([_qrs, _recon] call HEX_fnc_area);
		};
	}forEach HEX_COUNTERS;
	
	{
		_marker = "HEX_" + str _x;
		_marker setMarkerAlpha 1;
	}forEach _seen;
	
	{
		_hexID = _x select 0;
		_pos = (HEX_GRID select _hexID) select 1;
		_cfgName = _x select 1;
		_ap = _x select 2;
		_hp = _x select 3;
		
		_cfg = (missionConfigFile >> "HexCounters" >> _cfgName);
		_icon = getText (_cfg >> "icon");
		_name = getText (_cfg >> "name");
		_size = getNumber (_cfg >> "size");
		
		if (_hexID in _seen) then {
		
			_alpha = 1;
			if (_ap == 0) then {_alpha = 0.5};
		
			_marker = createMarker ["HEXC_" + (str _forEachIndex), _pos];
			_marker setMarkerAlpha _alpha;
			_marker setMarkerType _icon;
			_marker setMarkerSize [1.25, 1.25];
			_marker setMarkerText _name;
			
			_indicator = "group_3";
			if (_size == 2) then {_indicator = "group_4"};
			if (_size == 3) then {_indicator = "group_5"};
			_marker2 = createMarker ["HEXC2_" + (str _hexID), _pos];
			_marker2 setMarkerAlpha _alpha;
			_marker2 setMarkerType _indicator;
			_marker2 setMarkerSize [1.75, 1.75];
		}
	}forEach HEX_COUNTERS;
};

1 call HEX_fnc_drawCounters;