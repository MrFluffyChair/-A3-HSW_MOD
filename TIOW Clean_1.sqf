// ═══════════════════════════════════════════════════════════════════════════
//  TIOW SPAWNER — Main Script
// ═══════════════════════════════════════════════════════════════════════════

if (!isNil "TIOW_initialized") exitWith {};
TIOW_initialized = true;

// ── GLOBAL STATE ──────────────────────────────────────────────────────────
TIOW_spawnerRunning  = false;
TIOW_activeGroups    = [];
TIOW_selectedPack    = "";
TIOW_stackingEnabled = false;
TIOW_activePackNames = [];

// ── DEFAULT SETTINGS ──────────────────────────────────────────────────────
TIOW_fnc_resetSettings = {
    TIOW_set_groupCount     = 5;
    TIOW_set_respawnDelay   = 120;
    TIOW_set_spawnDelayMin  = 15;
    TIOW_set_spawnDelayMax  = 35;
    TIOW_set_distGroups     = 3000;
    TIOW_set_distUnits      = 1500;
    TIOW_set_distGndTrans   = 3000;
    TIOW_set_distGndCombat  = 3000;
    TIOW_set_distAA         = 4000;
    TIOW_set_distHeloTrans  = 9000;
    TIOW_set_distHeloCombat = 12000;
    TIOW_set_distJet        = 15000;
    TIOW_set_wGroups        = 1;
    TIOW_set_wUnits         = 1;
    TIOW_set_wGndCombat     = 1;
    TIOW_set_wGndTrans      = 1;
    TIOW_set_wHeloTrans     = 1;
    TIOW_set_wHeloCombat    = 1;
    TIOW_set_wAA            = 1;
    TIOW_set_wJet           = 1;
};
[] call TIOW_fnc_resetSettings;

// ── SETTINGS DISPLAY INIT ─────────────────────────────────────────────────
TIOW_fnc_initSettingsDisplay = {
    private _d = uiNamespace getVariable ["TIOW_settingsDisplay", displayNull];
    if (isNull _d) exitWith {};
    (_d displayCtrl 7001) ctrlSetText str TIOW_set_groupCount;
    (_d displayCtrl 7002) ctrlSetText str TIOW_set_respawnDelay;
    (_d displayCtrl 7003) ctrlSetText str TIOW_set_spawnDelayMin;
    (_d displayCtrl 7004) ctrlSetText str TIOW_set_spawnDelayMax;
    (_d displayCtrl 7005) ctrlSetText str TIOW_set_distGroups;
    (_d displayCtrl 7006) ctrlSetText str TIOW_set_distUnits;
    (_d displayCtrl 7007) ctrlSetText str TIOW_set_distGndTrans;
    (_d displayCtrl 7008) ctrlSetText str TIOW_set_distGndCombat;
    (_d displayCtrl 7009) ctrlSetText str TIOW_set_distAA;
    (_d displayCtrl 7010) ctrlSetText str TIOW_set_distHeloTrans;
    (_d displayCtrl 7011) ctrlSetText str TIOW_set_distHeloCombat;
    (_d displayCtrl 7012) ctrlSetText str TIOW_set_distJet;
    (_d displayCtrl 7019) ctrlSetText str TIOW_set_wGroups;
    (_d displayCtrl 7020) ctrlSetText str TIOW_set_wUnits;
    (_d displayCtrl 7013) ctrlSetText str TIOW_set_wGndCombat;
    (_d displayCtrl 7014) ctrlSetText str TIOW_set_wGndTrans;
    (_d displayCtrl 7015) ctrlSetText str TIOW_set_wHeloTrans;
    (_d displayCtrl 7016) ctrlSetText str TIOW_set_wHeloCombat;
    (_d displayCtrl 7017) ctrlSetText str TIOW_set_wAA;
    (_d displayCtrl 7018) ctrlSetText str TIOW_set_wJet;
};

// ── APPLY SETTINGS ────────────────────────────────────────────────────────
TIOW_fnc_applySettings = {
    private _d = uiNamespace getVariable ["TIOW_settingsDisplay", displayNull];
    if (isNull _d) exitWith {};
    TIOW_set_groupCount     = (parseNumber ctrlText (_d displayCtrl 7001)) max 1;
    TIOW_set_respawnDelay   = (parseNumber ctrlText (_d displayCtrl 7002)) max 0;
    TIOW_set_spawnDelayMin  = (parseNumber ctrlText (_d displayCtrl 7003)) max 0;
    TIOW_set_spawnDelayMax  = (parseNumber ctrlText (_d displayCtrl 7004)) max 0;
    TIOW_set_distGroups     = (parseNumber ctrlText (_d displayCtrl 7005)) max 0;
    TIOW_set_distUnits      = (parseNumber ctrlText (_d displayCtrl 7006)) max 0;
    TIOW_set_distGndTrans   = (parseNumber ctrlText (_d displayCtrl 7007)) max 0;
    TIOW_set_distGndCombat  = (parseNumber ctrlText (_d displayCtrl 7008)) max 0;
    TIOW_set_distAA         = (parseNumber ctrlText (_d displayCtrl 7009)) max 0;
    TIOW_set_distHeloTrans  = (parseNumber ctrlText (_d displayCtrl 7010)) max 0;
    TIOW_set_distHeloCombat = (parseNumber ctrlText (_d displayCtrl 7011)) max 0;
    TIOW_set_distJet        = (parseNumber ctrlText (_d displayCtrl 7012)) max 0;
    TIOW_set_wGroups        = (parseNumber ctrlText (_d displayCtrl 7019)) max 0;
    TIOW_set_wUnits         = (parseNumber ctrlText (_d displayCtrl 7020)) max 0;
    TIOW_set_wGndCombat     = (parseNumber ctrlText (_d displayCtrl 7013)) max 0;
    TIOW_set_wGndTrans      = (parseNumber ctrlText (_d displayCtrl 7014)) max 0;
    TIOW_set_wHeloTrans     = (parseNumber ctrlText (_d displayCtrl 7015)) max 0;
    TIOW_set_wHeloCombat    = (parseNumber ctrlText (_d displayCtrl 7016)) max 0;
    TIOW_set_wAA            = (parseNumber ctrlText (_d displayCtrl 7017)) max 0;
    TIOW_set_wJet           = (parseNumber ctrlText (_d displayCtrl 7018)) max 0;
    hint "Settings applied.";
};

// ── FACTION GUI ───────────────────────────────────────────────────────────
TIOW_fnc_openGUI = {
    createDialog "TIOW_FactionPackDialog";
    if (TIOW_selectedPack != "") then {
        private _d = uiNamespace getVariable ["TIOW_display", displayNull];
        if (!isNull _d) then {
            (_d displayCtrl 2001) ctrlSetText format ["Selected: %1", TIOW_selectedPack];
        };
    };
};

TIOW_fnc_selectPack40K = {
    TIOW_selectedPack = "STARWARS";
    private _d = uiNamespace getVariable ["TIOW_display", displayNull];
    if (!isNull _d) then { (_d displayCtrl 2001) ctrlSetText "Selected: STARWARS"; };
};

TIOW_fnc_selectPackHALO = {
    TIOW_selectedPack = "HALO";
    private _d = uiNamespace getVariable ["TIOW_display", displayNull];
    if (!isNull _d) then { (_d displayCtrl 2001) ctrlSetText "Selected: HALO"; };
};

TIOW_fnc_toggleStacking = {
    TIOW_stackingEnabled = !TIOW_stackingEnabled;
    private _d = uiNamespace getVariable ["TIOW_display", displayNull];
    if (!isNull _d) then {
        private _btn = _d displayCtrl 3001;
        if (TIOW_stackingEnabled) then {
            _btn ctrlSetText "ON";
            _btn ctrlSetBackgroundColor [0.1, 0.5, 0.1, 1];
        } else {
            _btn ctrlSetText "OFF";
            _btn ctrlSetBackgroundColor [0.2, 0.2, 0.2, 1];
        };
    };
};

// ── LOAD SELECTED PACK ────────────────────────────────────────────────────
// Calls setup data immediately so faction picker works before Randomize
TIOW_fnc_loadSelectedPack = {
    if (TIOW_selectedPack == "") exitWith {
        hint "Please select a faction pack first.";
        closeDialog 0;
    };
    if (!TIOW_stackingEnabled) then { [] call TIOW_fnc_stopAll; };
    if (TIOW_selectedPack in TIOW_activePackNames) exitWith {
        hint format ["%1 is already running!", TIOW_selectedPack];
        closeDialog 0;
    };
    closeDialog 0;
    switch (TIOW_selectedPack) do {
        case "STARWARS": {
            [] call TIOW_fnc_setupSTARWARSData;  // load data immediately
            player addAction ["[TIOW] Randomize STARWARS Pack", { [] call TIOW_fnc_startSTARWARS; }];
            hint "STARWARS pack loaded! Use 'Pick Factions' to customize or 'Randomize STARWARS Pack' to start random.";
        };
        case "HALO": {
            [] call TIOW_fnc_setupHALOData;      // load data immediately
            player addAction ["[TIOW] Randomize HALO Pack", { [] call TIOW_fnc_startHALO; }];
            hint "HALO pack loaded! Use 'Pick Factions' to customize or 'Randomize HALO Pack' to start random.";
        };
    };
};

// ── ENTITY MANAGEMENT ─────────────────────────────────────────────────────
TIOW_fnc_deleteEntities = {
    {
        { if (vehicle _x != _x) then { deleteVehicle (vehicle _x); }; deleteVehicle _x; } forEach units _x;
        deleteGroup _x;
    } forEach TIOW_activeGroups;
    TIOW_activeGroups = [];
    TIOW_customFactionList = [];
    TIOW_usingCustomList = false;
    hint "All entities deleted and faction selection reset.";
};

TIOW_fnc_stopAll = {
    TIOW_spawnerRunning = false;
    TIOW_activePackNames = [];
    [] call TIOW_fnc_deleteEntities;
    [] call TIOW_fnc_resetSettings;
};

TIOW_fnc_endSpawner = {
    [] call TIOW_fnc_stopAll;
    hint "All spawners stopped and settings reset.";
};

// ── SPAWNER CORE ──────────────────────────────────────────────────────────
TIOW_fnc_runSpawner = {
    params ["_packName", "_allFactions"];
    TIOW_activePackNames pushBackUnique _packName;
    TIOW_spawnerRunning = true;

    [_packName, _allFactions] spawn {
        params ["_packName", "_allFactions"];

        while { TIOW_spawnerRunning } do {

            private _activeFaction       = selectRandom _allFactions;
            private _cfgGroundTransport  = _activeFaction select 0;
            private _cfgGroundCombat     = _activeFaction select 1;
            private _cfgHeloAirTransport = _activeFaction select 2;
            private _cfgHeloAirCombat    = _activeFaction select 3;
            private _cfgAA               = _activeFaction select 4;
            private _cfgJetCombat        = _activeFaction select 5;
            private _activeUnitPool      = [];
            { _activeUnitPool append _x; } forEach (_activeFaction select 6);
            private _activeGroupPool     = _activeFaction select 7;
            private _vehiclesEnabled     = _activeFaction select 8;
            private _side                = east;

            private _groupCount      = TIOW_set_groupCount;
            private _respawnDelay    = TIOW_set_respawnDelay;
            private _spawnDelayMin   = TIOW_set_spawnDelayMin;
            private _spawnDelayMax   = TIOW_set_spawnDelayMax;
            private _distGroups      = TIOW_set_distGroups;
            private _distUnits       = TIOW_set_distUnits;
            private _distGndTrans    = TIOW_set_distGndTrans;
            private _distGndCombat   = TIOW_set_distGndCombat;
            private _distAA          = TIOW_set_distAA;
            private _distHeloTrans   = TIOW_set_distHeloTrans;
            private _distHeloCombat  = TIOW_set_distHeloCombat;
            private _distJet         = TIOW_set_distJet;

            private _fnc_safePos = {
                params ["_dist", ["_alt", 0]];
                private _pos = [0, 0, _alt];
                private _attempts = 0;
                while { (surfaceIsWater _pos) && (_attempts < 20) } do {
                    private _angle = random 360;
                    _pos = [(getPos player select 0) + (_dist * sin _angle), (getPos player select 1) + (_dist * cos _angle), _alt];
                    _attempts = _attempts + 1;
                };
                _pos
            };

            private _fnc_randomRoadPos = {
                private _roadPos = [];
                private _attempts = 0;
                while { _roadPos isEqualTo [] && _attempts < 20 } do {
                    private _angle = random 360;
                    private _dist = 500 + random 2000;
                    private _testPos = [
                        (getPos player select 0) + (_dist * sin _angle),
                        (getPos player select 1) + (_dist * cos _angle), 0
                    ];
                    private _roads = _testPos nearRoads 200;
                    if (count _roads > 0) then { _roadPos = getPos (selectRandom _roads); };
                    _attempts = _attempts + 1;
                };
                if (_roadPos isEqualTo []) then { _roadPos = getPos player; };
                _roadPos
            };

            private _fnc_huntPlayer = {
                private _grp = _this;
                _grp spawn {
                    private _g = _this;
                    while { { alive _x } count units _g > 0 } do {
                        while { count waypoints _g > 0 } do { deleteWaypoint [_g, 0]; };
                        private _wp = _g addWaypoint [getPos player, 0];
                        _wp setWaypointType "SAD"; _wp setWaypointBehaviour "AWARE";
                        _wp setWaypointCombatMode "RED"; _wp setWaypointSpeed "FULL";
                        _g setCurrentWaypoint _wp;
                        sleep 120;
                        if ((leader _g) distance2D (getPos player) < 75) then {
                            while { count waypoints _g > 0 } do { deleteWaypoint [_g, 0]; };
                            private _loiterAngle = random 360;
                            private _loiterPos = [
                                (getPos player select 0) + (250 * sin _loiterAngle),
                                (getPos player select 1) + (250 * cos _loiterAngle), 0
                            ];
                            private _lwp = _g addWaypoint [_loiterPos, 0];
                            _lwp setWaypointType "MOVE"; _lwp setWaypointBehaviour "SAFE";
                            _lwp setWaypointCombatMode "BLUE"; _lwp setWaypointSpeed "LIMITED";
                            sleep 240;
                            _g setBehaviour "SAFE"; _g setCombatMode "BLUE"; _g setSpeedMode "LIMITED";
                            _g setBehaviour "COMBAT"; _g setCombatMode "RED"; _g setSpeedMode "FULL";
                        };
                    };
                };
            };

            private _fnc_patrolNearPlayer = {
                private _grp = _this;
                _grp spawn {
                    private _g = _this;
                    _g setBehaviour "SAFE"; _g setCombatMode "BLUE"; _g setSpeedMode "LIMITED";
                    while { { alive _x } count units _g > 0 } do {
                        while { count waypoints _g > 0 } do { deleteWaypoint [_g, 0]; };
                        private _patrolAngle = random 360;
                        private _patrolDist  = 200 + random 600;
                        private _patrolPos   = [
                            (getPos player select 0) + (_patrolDist * sin _patrolAngle),
                            (getPos player select 1) + (_patrolDist * cos _patrolAngle), 0
                        ];
                        private _attempts = 0;
                        while { surfaceIsWater _patrolPos && _attempts < 10 } do {
                            _patrolAngle = random 360; _patrolDist = 200 + random 600;
                            _patrolPos = [
                                (getPos player select 0) + (_patrolDist * sin _patrolAngle),
                                (getPos player select 1) + (_patrolDist * cos _patrolAngle), 0
                            ];
                            _attempts = _attempts + 1;
                        };
                        private _wp = _g addWaypoint [_patrolPos, 0];
                        _wp setWaypointType "MOVE"; _wp setWaypointBehaviour "SAFE";
                        _wp setWaypointCombatMode "BLUE"; _wp setWaypointSpeed "LIMITED";
                        _g setCurrentWaypoint _wp;
                        waitUntil { sleep 5; ({ alive _x } count units _g == 0) || ((leader _g) distance2D _patrolPos < 50) };
                        sleep (10 + random 20);
                    };
                };
            };

            private _fnc_reconHold = {
                private _grp      = _this select 0;
                private _spawnPos = _this select 1;
                [_grp, _spawnPos] spawn {
                    params ["_grp", "_spawnPos"];
                    private _reconPos = [_spawnPos, 500, 1500, 5, 0, 50, 0] call BIS_fnc_findSafePos;
                    if (isNil "_reconPos" || { _reconPos isEqualTo [0,0,0] }) then { _reconPos = _spawnPos; };
                    _grp setCombatMode "BLUE"; _grp setBehaviour "SAFE"; _grp setSpeedMode "LIMITED";
                    while { count waypoints _grp > 0 } do { deleteWaypoint [_grp, 0]; };
                    private _wp = _grp addWaypoint [_reconPos, 0];
                    _wp setWaypointType "MOVE"; _wp setWaypointBehaviour "SAFE";
                    _wp setWaypointCombatMode "BLUE"; _wp setWaypointSpeed "LIMITED";
                    _grp setCurrentWaypoint _wp;
                    waitUntil { sleep 5; ({ alive _x } count units _grp == 0) || ((leader _grp) distance2D _reconPos < 50) };
                    { _x setUnitPos "DOWN"; } forEach units _grp;
                    _grp setBehaviour "AWARE"; _grp setCombatMode "RED";
                };
            };

            private _activeGroups = [];

            for "_i" from 1 to _groupCount do {
                if (!TIOW_spawnerRunning) exitWith {};
                private _grp = grpNull;

                private _weightTable = [
                    [0, if (count _activeGroupPool > 0) then {TIOW_set_wGroups} else {0}],
                    [1, if (count _activeUnitPool > 0) then {TIOW_set_wUnits} else {0}],
                    [2, if (_vehiclesEnabled && count _cfgGroundTransport > 0) then {TIOW_set_wGndTrans} else {0}],
                    [3, if (_vehiclesEnabled && count _cfgGroundCombat > 0) then {TIOW_set_wGndCombat} else {0}],
                    [4, if (_vehiclesEnabled && count _cfgAA > 0) then {TIOW_set_wAA} else {0}],
                    [5, if (_vehiclesEnabled && count _cfgHeloAirTransport > 0) then {TIOW_set_wHeloTrans} else {0}],
                    [6, if (_vehiclesEnabled && count _cfgHeloAirCombat > 0) then {TIOW_set_wHeloCombat} else {0}],
                    [7, if (_vehiclesEnabled && count _cfgJetCombat > 0) then {TIOW_set_wJet} else {0}]
                ];

                private _weightedPool = [];
                {
                    private _case = _x select 0;
                    private _weight = _x select 1;
                    for "_w" from 1 to _weight do { _weightedPool pushBack _case; };
                } forEach _weightTable;

                if (count _weightedPool == 0) exitWith { diag_log "[TIOW] No valid cases."; };
                private _roll = selectRandom _weightedPool;

                switch _roll do {
                    case 0: {
                        private _spawnPos = [_distGroups] call _fnc_safePos;
                        _grp = [_spawnPos, _side, selectRandom _activeGroupPool] call BIS_fnc_spawnGroup;
                        _grp setCombatMode "RED"; _grp setBehaviour "COMBAT"; _grp setSpeedMode "FULL";
                        private _b = floor (random 3);
                        if (_b == 0) then { _grp call _fnc_huntPlayer; }
                        else { if (_b == 1) then { _grp call _fnc_patrolNearPlayer; }
                        else { [_grp, _spawnPos] call _fnc_reconHold; }; };
                    };
                    case 1: {
                        private _spawnPos = [_distUnits] call _fnc_safePos;
                        _grp = createGroup [_side, true];
                        _grp createUnit [selectRandom _activeUnitPool, _spawnPos, [], 5, "FORM"];
                        _grp setCombatMode "RED"; _grp setBehaviour "COMBAT"; _grp setSpeedMode "FULL";
                        if (random 1 > 0.5) then { _grp call _fnc_huntPlayer; } else { _grp call _fnc_patrolNearPlayer; };
                    };
                    case 2: {
                        private _spawnPos = [_distGndTrans] call _fnc_safePos;
                        _grp = createGroup [_side, true];
                        private _deployGrp = createGroup [_side, true];
                        private _veh = createVehicle [selectRandom _cfgGroundTransport, _spawnPos, [], 0, "NONE"];
                        createVehicleCrew _veh; (crew _veh) joinSilent _grp;
                        private _cargoCount = _veh emptyPositions "cargo";
                        for "_c" from 0 to (_cargoCount - 1) do {
                            private _unit = _deployGrp createUnit [selectRandom _activeUnitPool, _spawnPos, [], 0, "NONE"];
                            [_unit] joinSilent _deployGrp; _unit moveInCargo [_veh, _c];
                        };
                        sleep 2;
                        _grp setCombatMode "RED"; _grp setBehaviour "COMBAT"; _grp setSpeedMode "FULL";
                        private _destPos = [] call _fnc_randomRoadPos;
                        while { count waypoints _grp > 0 } do { deleteWaypoint [_grp, 0]; };
                        private _driveWp = _grp addWaypoint [_destPos, 0];
                        _driveWp setWaypointType "MOVE"; _driveWp setWaypointBehaviour "COMBAT";
                        _driveWp setWaypointCombatMode "RED"; _driveWp setWaypointSpeed "FULL";
                        _grp setCurrentWaypoint _driveWp;
                        [_veh, _grp, _deployGrp, _fnc_huntPlayer, _fnc_randomRoadPos, _activeGroups, _side] spawn {
                            params ["_veh","_grp","_deployGrp","_fnc_huntPlayer","_fnc_randomRoadPos","_activeGroups","_side"];
                            waitUntil { sleep 3; !alive _veh || (getPos _veh distance2D (getPos player) < 2000) };
                            if (!alive _veh) exitWith {
                                { moveOut _x; } forEach units _deployGrp;
                                waitUntil { sleep 1; (units _deployGrp) findIf { vehicle _x == _veh } == -1 };
                                _deployGrp setCombatMode "RED"; _deployGrp setBehaviour "COMBAT"; _deployGrp setSpeedMode "FULL";
                                _deployGrp call _fnc_huntPlayer; _activeGroups pushBack _deployGrp;
                            };
                            while { count waypoints _grp > 0 } do { deleteWaypoint [_grp, 0]; };
                            private _stopWp = _grp addWaypoint [getPos _veh, 0];
                            _stopWp setWaypointType "HOLD"; _grp setCurrentWaypoint _stopWp;
                            _veh setVelocity [0,0,0]; sleep 8;
                            private _exitPos = getPos _veh; private _footUnits = units _deployGrp;
                            private _angleStep = 360 / ((count _footUnits) max 1); private _idx = 0;
                            { private _angle = _angleStep * _idx; private _spread = _exitPos getPos [20, _angle];
                              unassignVehicle _x; moveOut _x; sleep 1.5; _x doMove _spread; _idx = _idx + 1; } forEach _footUnits;
                            waitUntil { sleep 1; (units _deployGrp) findIf { vehicle _x == _veh } == -1 };
                            _deployGrp setCombatMode "RED"; _deployGrp setBehaviour "COMBAT"; _deployGrp setSpeedMode "FULL";
                            _deployGrp call _fnc_huntPlayer; _activeGroups pushBack _deployGrp;
                            [_grp, _fnc_randomRoadPos] spawn {
                                params ["_g","_fnc_randomRoadPos"];
                                while { { alive _x } count units _g > 0 } do {
                                    while { count waypoints _g > 0 } do { deleteWaypoint [_g, 0]; };
                                    private _nextPos = [] call _fnc_randomRoadPos;
                                    private _wp = _g addWaypoint [_nextPos, 0];
                                    _wp setWaypointType "MOVE"; _wp setWaypointBehaviour "COMBAT";
                                    _wp setWaypointCombatMode "RED"; _wp setWaypointSpeed "FULL";
                                    _g setCurrentWaypoint _wp;
                                    waitUntil { sleep 5; ({ alive _x } count units _g == 0) || (vehicle (leader _g) distance2D _nextPos < 100) };
                                };
                            };
                        };
                        _activeGroups pushBack _deployGrp;
                    };
                    case 3: {
                        private _spawnPos = [_distGndCombat] call _fnc_safePos;
                        _grp = createGroup [_side, true];
                        private _veh = createVehicle [selectRandom _cfgGroundCombat, _spawnPos, [], 0, "NONE"];
                        createVehicleCrew _veh; (crew _veh) joinSilent _grp;
                        private _cargoCount = _veh emptyPositions "cargo";
                        for "_c" from 0 to (_cargoCount - 1) do {
                            private _unit = _grp createUnit [selectRandom _activeUnitPool, _spawnPos, [], 0, "NONE"];
                            [_unit] joinSilent _grp; _unit moveInCargo [_veh, _c];
                        };
                        _grp setCombatMode "RED"; _grp setBehaviour "COMBAT"; _grp setSpeedMode "FULL";
                        if (random 1 > 0.8) then { _grp call _fnc_huntPlayer; } else {
                            _grp spawn {
                                private _g = _this;
                                while { { alive _x } count units _g > 0 } do {
                                    while { count waypoints _g > 0 } do { deleteWaypoint [_g, 0]; };
                                    private _mapSize = worldSize;
                                    private _loiterPos = [random _mapSize, random _mapSize, 0];
                                    private _attempts = 0;
                                    while { surfaceIsWater _loiterPos && _attempts < 20 } do {
                                        _loiterPos = [random _mapSize, random _mapSize, 0]; _attempts = _attempts + 1;
                                    };
                                    private _wp = _g addWaypoint [_loiterPos, 0];
                                    _wp setWaypointType "MOVE"; _wp setWaypointBehaviour "SAFE";
                                    _wp setWaypointCombatMode "BLUE"; _wp setWaypointSpeed "LIMITED";
                                    _g setCurrentWaypoint _wp; _g setBehaviour "SAFE"; _g setCombatMode "BLUE"; _g setSpeedMode "LIMITED";
                                    waitUntil { sleep 5; ({ alive _x } count units _g == 0) || (vehicle (leader _g) distance2D _loiterPos < 200) };
                                };
                            };
                        };
                    };
                    case 4: {
                        private _spawnPos = [_distAA] call _fnc_safePos;
                        _grp = createGroup [_side, true];
                        private _veh = createVehicle [selectRandom _cfgAA, _spawnPos, [], 0, "NONE"];
                        createVehicleCrew _veh; (crew _veh) joinSilent _grp;
                        _grp setCombatMode "RED"; _grp setBehaviour "COMBAT";
                    };
                    case 5: {
                        private _spawnPos = [_distHeloTrans, 150] call _fnc_safePos;
                        _grp = createGroup [_side, true];
                        private _deployGrp = createGroup [_side, true];
                        private _veh = createVehicle [selectRandom _cfgHeloAirTransport, _spawnPos, [], 0, "FLY"];
                        createVehicleCrew _veh; (crew _veh) joinSilent _grp;
                        _veh flyInHeight 100; _grp setCombatMode "BLUE"; _grp setBehaviour "CARELESS";
                        private _cargoCount = _veh emptyPositions "cargo";
                        for "_c" from 0 to (_cargoCount - 1) do {
                            private _unit = _deployGrp createUnit [selectRandom _activeUnitPool, _spawnPos, [], 0, "NONE"];
                            [_unit] joinSilent _deployGrp; _unit moveInCargo [_veh, _c];
                        };
                        private _dropPos = [getPos player, 500, 1500, 10, 0, 0.3, 0] call BIS_fnc_findSafePos;
                        if (isNil "_dropPos" || { _dropPos isEqualTo [0,0,0] }) then {
                            private _dropAngle = random 360;
                            _dropPos = [(getPos player select 0) + (1500 * sin _dropAngle), (getPos player select 1) + (1500 * cos _dropAngle), 0];
                        };
                        private _wpApproach = _grp addWaypoint [_dropPos, 0];
                        _wpApproach setWaypointType "MOVE"; _wpApproach setWaypointBehaviour "CARELESS";
                        _wpApproach setWaypointCombatMode "BLUE"; _wpApproach setWaypointSpeed "FULL";
                        _grp setCurrentWaypoint _wpApproach;
                        [_veh, _dropPos, _grp, _deployGrp, _fnc_huntPlayer, _fnc_patrolNearPlayer, _activeGroups, _side] spawn {
                            params ["_veh","_dropPos","_grp","_deployGrp","_fnc_huntPlayer","_fnc_patrolNearPlayer","_activeGroups","_side"];
                            waitUntil { sleep 3; !alive _veh || (getPos _veh distance2D _dropPos < 100) };
                            if (!alive _veh) exitWith {
                                { moveOut _x; } forEach units _deployGrp;
                                waitUntil { sleep 1; (units _deployGrp) findIf { vehicle _x == _veh } == -1 };
                                _deployGrp setCombatMode "RED"; _deployGrp setBehaviour "COMBAT"; _deployGrp setSpeedMode "FULL";
                                _deployGrp call _fnc_huntPlayer; _activeGroups pushBack _deployGrp;
                            };
                            _veh flyInHeight 0; _veh land "LAND";
                            while { count waypoints _grp > 0 } do { deleteWaypoint [_grp, 0]; };
                            private _landWp = _grp addWaypoint [_dropPos, 0];
                            _landWp setWaypointType "MOVE"; _landWp setWaypointBehaviour "CARELESS";
                            _landWp setWaypointCombatMode "BLUE"; _landWp setWaypointSpeed "FULL";
                            _grp setCurrentWaypoint _landWp;
                            private _timer = 0;
                            waitUntil { sleep 2; _timer = _timer + 2; ((getPos _veh select 2) < 2 && speed _veh < 2) || _timer > 60 };
                            sleep 3;
                            private _exitPos = getPos _veh; private _footUnits = units _deployGrp;
                            private _angleStep = 360 / ((count _footUnits) max 1); private _idx = 0;
                            {
                                private _angle = _angleStep * _idx; private _spread = _exitPos getPos [25, _angle];
                                unassignVehicle _x; _x action ["GetOut", _veh]; sleep 1.5; _x doMove _spread; _idx = _idx + 1;
                            } forEach _footUnits;
                            waitUntil { sleep 1; (units _deployGrp) findIf { vehicle _x == _veh } == -1 };
                            _deployGrp setCombatMode "RED"; _deployGrp setBehaviour "COMBAT"; _deployGrp setSpeedMode "FULL";
                            if (random 1 > 0.5) then { _deployGrp call _fnc_huntPlayer; } else { _deployGrp call _fnc_patrolNearPlayer; };
                            _activeGroups pushBack _deployGrp;
                            _veh flyInHeight 150; sleep 4;
                            while { count waypoints _grp > 0 } do { deleteWaypoint [_grp, 0]; };
                            private _exitAngle = random 360;
                            private _exitPos = [(getPos _veh select 0) + (9000 * sin _exitAngle), (getPos _veh select 1) + (9000 * cos _exitAngle), 150];
                            private _exitWp = _grp addWaypoint [_exitPos, 0];
                            _exitWp setWaypointType "MOVE"; _exitWp setWaypointBehaviour "CARELESS";
                            _exitWp setWaypointCombatMode "BLUE"; _exitWp setWaypointSpeed "FULL";
                            _grp setCurrentWaypoint _exitWp; _veh move _exitPos;
                        };
                        _activeGroups pushBack _deployGrp;
                    };
                    case 6: {
                        private _spawnPos = [_distHeloCombat, 200] call _fnc_safePos;
                        _grp = createGroup [_side, true];
                        private _veh = createVehicle [selectRandom _cfgHeloAirCombat, _spawnPos, [], 0, "FLY"];
                        createVehicleCrew _veh; (crew _veh) joinSilent _grp;
                        _veh flyInHeight 150;
                        private _cargoCount = _veh emptyPositions "cargo";
                        for "_c" from 0 to (_cargoCount - 1) do {
                            private _unit = _grp createUnit [selectRandom _activeUnitPool, _spawnPos, [], 0, "NONE"];
                            [_unit] joinSilent _grp; _unit moveInCargo [_veh, _c];
                        };
                        _grp setCombatMode "RED"; _grp setBehaviour "COMBAT"; _grp setSpeedMode "FULL";
                        _grp spawn {
                            private _g = _this;
                            while { { alive _x } count units _g > 0 } do {
                                while { count waypoints _g > 0 } do { deleteWaypoint [_g, 0]; };
                                private _attackAngle = random 360;
                                private _approachPos = [
                                    (getPos player select 0) + (2000 * sin _attackAngle),
                                    (getPos player select 1) + (2000 * cos _attackAngle), 150
                                ];
                                private _wp = _g addWaypoint [_approachPos, 0];
                                _wp setWaypointType "MOVE"; _wp setWaypointBehaviour "COMBAT";
                                _wp setWaypointCombatMode "RED"; _wp setWaypointSpeed "FULL";
                                _g setCurrentWaypoint _wp; sleep 20;
                            };
                        };
                    };
                    case 7: {
                        private _spawnPos = [_distJet, 1000] call _fnc_safePos;
                        _grp = createGroup [_side, true];
                        private _veh = createVehicle [selectRandom _cfgJetCombat, _spawnPos, [], 0, "FLY"];
                        createVehicleCrew _veh; (crew _veh) joinSilent _grp;
                        _veh flyInHeight 500; _veh setVelocity [50, 50, 0];
                        _grp setCombatMode "RED"; _grp setBehaviour "COMBAT"; _grp setSpeedMode "FULL";
                        _grp spawn {
                            private _g = _this;
                            private _startTime = time;
                            while { { alive _x } count units _g > 0 && (time - _startTime) < 300 } do {
                                while { count waypoints _g > 0 } do { deleteWaypoint [_g, 0]; };
                                private _mapSize = worldSize;
                                private _roamPos = [random _mapSize, random _mapSize, 1000];
                                private _wp = _g addWaypoint [_roamPos, 0];
                                _wp setWaypointType "SAD"; _wp setWaypointBehaviour "COMBAT";
                                _wp setWaypointCombatMode "RED"; _wp setWaypointSpeed "FULL";
                                _g setCurrentWaypoint _wp; sleep 45;
                            };
                            if ({ alive _x } count units _g > 0) then {
                                while { count waypoints _g > 0 } do { deleteWaypoint [_g, 0]; };
                                private _exitAngle = random 360;
                                private _exitPos = [
                                    (getPos player select 0) + (15000 * sin _exitAngle),
                                    (getPos player select 1) + (15000 * cos _exitAngle), 1000
                                ];
                                private _exitWp = _g addWaypoint [_exitPos, 0];
                                _exitWp setWaypointType "MOVE"; _exitWp setWaypointBehaviour "CARELESS";
                                _exitWp setWaypointCombatMode "BLUE"; _exitWp setWaypointSpeed "FULL";
                                _g setCurrentWaypoint _exitWp;
                                private _jetVeh = vehicle (leader _g);
                                waitUntil { sleep 3; !alive _jetVeh || (getPos _jetVeh distance2D _exitPos < 500) };
                                if (alive _jetVeh) then {
                                    { deleteVehicle _x; } forEach crew _jetVeh;
                                    deleteVehicle _jetVeh;
                                };
                                deleteGroup _g;
                            };
                        };
                    };
                    default { diag_log "[TIOW] WARNING: unhandled roll value"; };
                };

                if !(isNull _grp) then {
                    _activeGroups pushBack _grp;
                    TIOW_activeGroups pushBack _grp;
                };
                sleep (_spawnDelayMin + random (_spawnDelayMax - _spawnDelayMin));
            };

            waitUntil {
                sleep 3;
                !TIOW_spawnerRunning ||
                { { alive _x } count units _x == 0 } count _activeGroups == count _activeGroups
            };
            if (TIOW_spawnerRunning) then { sleep _respawnDelay; };
        };
    };
};

// ═══════════════════════════════════════════════════════════════════════════
//  PACK: STARWARS
//  TIOW_fnc_setupSTARWARSData  — defines all cfg arrays + faction list
//                                called on LOAD so picker works immediately
//  TIOW_fnc_startSTARWARS      — calls setup then starts spawner
// ═══════════════════════════════════════════════════════════════════════════

TIOW_fnc_setupSTARWARSData = {

    // ── PASTE YOUR CFG ARRAYS HERE ────────────────────────────────────────
    // Example structure — replace with your actual classnames:

    // private _cfgGroups_YourFaction = [(configfile >> ...),...];
    // private _cfgUnits_YourFaction  = ["classname1","classname2",...];
    // private _cfgGroundCombat_YourFaction  = ["classname",...];
    // private _cfgGroundTransport_YourFaction = ["classname",...];
    // private _cfgHeloAirTransport_YourFaction = ["classname",...];
    // private _cfgHeloAirCombat_YourFaction = ["classname",...];
    // private _cfgJetCombat_YourFaction = ["classname",...];
    // private _cfgAA_YourFaction = ["classname",...];

    // ── BUILD FACTION LIST ────────────────────────────────────────────────
    // Each row: [groundTransport, groundCombat, heloTrans, heloCombat, AA, jet, [unitArrays], groupArray, vehiclesEnabled]

    private _allFactions = [
        // [_cfgGroundTransport_X, _cfgGroundCombat_X, _cfgHeloTrans_X, _cfgHeloCombat_X, _cfgAA_X, _cfgJet_X, [_cfgUnits_X], _cfgGroups_X, true],
    ];

    // ── STORE GLOBALLY ────────────────────────────────────────────────────
    TIOW_loadedPackFactions  = _allFactions;
    TIOW_loadedPackName      = "STARWARS";

    // ── DISPLAY NAMES — must match faction order in _allFactions above ────
    TIOW_factionDisplayNames = [
        // "Faction Name 1",
        // "Faction Name 2",
    ];
};

TIOW_fnc_startSTARWARS = {
    [] call TIOW_fnc_setupSTARWARSData;
    ["STARWARS", TIOW_loadedPackFactions] call TIOW_fnc_runSpawner;
    hint "STARWARS Spawner started!";
};

// ═══════════════════════════════════════════════════════════════════════════
//  PACK: HALO
// ═══════════════════════════════════════════════════════════════════════════

TIOW_fnc_setupHALOData = {
    private _allFactions = [];
    TIOW_loadedPackFactions  = _allFactions;
    TIOW_loadedPackName      = "HALO";
    TIOW_factionDisplayNames = [];
};

TIOW_fnc_startHALO = {
    [] call TIOW_fnc_setupHALOData;
    ["HALO", TIOW_loadedPackFactions] call TIOW_fnc_runSpawner;
    hint "HALO Spawner started!";
};

// ═══════════════════════════════════════════════════════════════════════════
//  FACTION PICKER STATE
// ═══════════════════════════════════════════════════════════════════════════

TIOW_customFactionList   = [];
TIOW_usingCustomList     = false;
TIOW_loadedPackName      = "";
TIOW_loadedPackFactions  = [];
TIOW_factionDisplayNames = [];
TIOW_pickerSelected      = [];

// ── OPEN FACTION PICKER ───────────────────────────────────────────────────
TIOW_fnc_openFactionPicker = {
    if (TIOW_loadedPackName == "") exitWith { hint "Load a faction pack first."; };
    createDialog "TIOW_FactionPickerDialog";
};

// ── INIT FACTION PICKER ───────────────────────────────────────────────────
TIOW_fnc_initFactionPicker = {
    private _d = uiNamespace getVariable ["TIOW_pickerDisplay", displayNull];
    if (isNull _d) exitWith {};
    (_d displayCtrl 8001) ctrlSetText format ["Pack: %1  |  %2 factions available", TIOW_loadedPackName, count TIOW_loadedPackFactions];
    private _lb = _d displayCtrl 8002;
    lbClear _lb;
    TIOW_pickerSelected = [];
    {
        private _isSelected = (!TIOW_usingCustomList || { _foreachindex in TIOW_customFactionList });
        TIOW_pickerSelected pushBack _isSelected;
        private _idx = lbAdd [_lb, if (_isSelected) then {"[X]  " + _x} else {"[ ]  " + _x}];
        if (_isSelected) then {
            _lb lbSetColor [_idx, [1, 0.8, 0.2, 1]];
        } else {
            _lb lbSetColor [_idx, [0.5, 0.5, 0.5, 1]];
        };
    } forEach TIOW_factionDisplayNames;
    [] call TIOW_fnc_updatePickerInfo;
};

// ── TOGGLE ON CLICK ───────────────────────────────────────────────────────
TIOW_fnc_pickerToggle = {
    private _d = uiNamespace getVariable ["TIOW_pickerDisplay", displayNull];
    if (isNull _d) exitWith {};
    private _lb = _d displayCtrl 8002;
    private _idx = lbCurSel _lb;
    if (_idx < 0) exitWith {};
    private _cur = TIOW_pickerSelected select _idx;
    TIOW_pickerSelected set [_idx, !_cur];
    private _name = TIOW_factionDisplayNames select _idx;
    if (!_cur) then {
        lbSetText [_lb, _idx, "[X]  " + _name];
        _lb lbSetColor [_idx, [1, 0.8, 0.2, 1]];
    } else {
        lbSetText [_lb, _idx, "[ ]  " + _name];
        _lb lbSetColor [_idx, [0.5, 0.5, 0.5, 1]];
    };
    [] call TIOW_fnc_updatePickerInfo;
};

// ── UPDATE INFO LABEL ─────────────────────────────────────────────────────
TIOW_fnc_updatePickerInfo = {
    private _d = uiNamespace getVariable ["TIOW_pickerDisplay", displayNull];
    if (isNull _d) exitWith {};
    private _count = { _x } count TIOW_pickerSelected;
    (_d displayCtrl 8003) ctrlSetText format ["%1 / %2 factions selected  (click row to toggle)", _count, count TIOW_pickerSelected];
};

// ── SELECT ALL ────────────────────────────────────────────────────────────
TIOW_fnc_pickerSelectAll = {
    private _d = uiNamespace getVariable ["TIOW_pickerDisplay", displayNull];
    if (isNull _d) exitWith {};
    private _lb = _d displayCtrl 8002;
    for "_i" from 0 to (count TIOW_pickerSelected - 1) do {
        TIOW_pickerSelected set [_i, true];
        lbSetText [_lb, _i, "[X]  " + (TIOW_factionDisplayNames select _i)];
        _lb lbSetColor [_i, [1, 0.8, 0.2, 1]];
    };
    [] call TIOW_fnc_updatePickerInfo;
};

// ── DESELECT ALL ──────────────────────────────────────────────────────────
TIOW_fnc_pickerDeselectAll = {
    private _d = uiNamespace getVariable ["TIOW_pickerDisplay", displayNull];
    if (isNull _d) exitWith {};
    private _lb = _d displayCtrl 8002;
    for "_i" from 0 to (count TIOW_pickerSelected - 1) do {
        TIOW_pickerSelected set [_i, false];
        lbSetText [_lb, _i, "[ ]  " + (TIOW_factionDisplayNames select _i)];
        _lb lbSetColor [_i, [0.5, 0.5, 0.5, 1]];
    };
    [] call TIOW_fnc_updatePickerInfo;
};

// ── RESET TO RANDOM ───────────────────────────────────────────────────────
TIOW_fnc_pickerResetRandom = {
    TIOW_customFactionList = [];
    TIOW_usingCustomList = false;
    closeDialog 0;
    hint "Reset to random faction selection.";
};

// ── START WITH SELECTED ───────────────────────────────────────────────────
TIOW_fnc_startPickedFactions = {
    private _selected = [];
    for "_i" from 0 to (count TIOW_pickerSelected - 1) do {
        if (TIOW_pickerSelected select _i) then { _selected pushBack _i; };
    };
    if (count _selected == 0) exitWith { hint "Select at least one faction."; };
    TIOW_customFactionList = _selected;
    TIOW_usingCustomList = true;
    closeDialog 0;
    [] call TIOW_fnc_stopAll;
    [] call TIOW_fnc_startCustomPack;
    hint format ["Starting with %1 selected faction(s).", count _selected];
};

// ── START CUSTOM PACK ─────────────────────────────────────────────────────
TIOW_fnc_startCustomPack = {
    if (count TIOW_customFactionList == 0 || !TIOW_usingCustomList) exitWith { hint "No custom faction list set."; };
    private _customFactions = [];
    {
        if (_x >= 0 && _x < count TIOW_loadedPackFactions) then {
            _customFactions pushBack (TIOW_loadedPackFactions select _x);
        };
    } forEach TIOW_customFactionList;
    if (count _customFactions == 0) exitWith { hint "No valid factions in selection."; };
    [format ["%1 (Custom)", TIOW_loadedPackName], _customFactions] call TIOW_fnc_runSpawner;
};

// ── PLAYER ACTIONS ────────────────────────────────────────────────────────
player addAction ["[TIOW] Load Faction Pack",   { [] call TIOW_fnc_openGUI; }];
player addAction ["[TIOW] Settings",            { createDialog "TIOW_SettingsDialog"; }];
player addAction ["[TIOW] Pick Factions",       { [] call TIOW_fnc_openFactionPicker; }];
player addAction ["[TIOW] Delete All Entities", { [] call TIOW_fnc_deleteEntities; }];
player addAction ["[TIOW] Stop All Spawners",   { [] call TIOW_fnc_endSpawner; }];
