# Rejestry Modbus – Filler CL200 (FL1 / FL2)

Mapa nazw rejestrów holding Modbus nadanych w FIL-20. HMI adresuje rejestry przez %MW, więc zmiana nazw w PLC nie wpływa na komunikację.
Adres Modbus = numer %MW + 40001 (dla obszaru zbiornika %MW3000+ stara nazwa miała 6 cyfr: %MW3049 → 403050).

Konwencja nazw (słowa WORD, bity mają już własne zmienne BOOL o tym samym przedrostku):

| Przedrostek | Znaczenie |
|---|---|
| `wMB_State…`, `wMB_TankState…` | stan PLC → HMI |
| `wMBStr_…` | komendy HMI → PLC (bit kasowany przez PLC po wykonaniu) |
| `wMBRun_…` / `wMBStop_…` | para słów załącz / wyłącz tej samej funkcji (ten sam numer bitu) |
| `wMBPar_…` | parametry z HMI |
| `wMBErr…`, `g_W_Tank_MBErr…` | słowa alarmów (nazwy istniejące wcześniej) |
| `wMBDos_…` | dozowanie: błędy, statystyki dysz, ręczne otwieranie dysz, parametry |

Kolumna FL: rejestr używany w kodzie FL1, FL2 lub obu. Rejestry, których kod nie używał, usunięto z GVL (adres %MW dalej istnieje, HMI może go czytać).

## Stan nalewaka (PLC → HMI)

| Modbus | %MW | Nazwa | Opis | FL |
|---|---|---|---|---|
| 40001 | 0 | `wMB_StateMachine` | machine state: work, start, stop, doors, power, queue | oba |
| 40002 | 1 | `wMB_StateSafety` | pressure, CPU comm, e-stop, guards, format change | oba |
| 40008 | 7 | `wMB_StateManual1` | manual functions: manual, venting, separators, conveyor, init | oba |
| 40009 | 8 | `wMB_StateManual2` | nozzle positions, main valves, drive reset | oba |
| 40010 | 9 | `wMB_StateManual3` | homing, conveyor, cleaning, centring, door disable, pump 1 | oba |
| 40014 | 13 | `wMB_StateOptions` | suction, external device, rotator zero, dry run block, filler test | oba |
| 40015 | 14 | `wMB_StatePopups` | popups: container confirm, UNS block, venting request, first cycle | oba |
| 40016 | 15 | `wMB_StateNozzleValves` | nozzle valves 1-6, DV test / venting cycles, sanitization | oba |
| 40017 | 16 | `wMB_StateDV1` | vacuum cleaner, DV1 venting / washing / homing | oba |
| 40018 | 17 | `wMB_StateDV2` | DV2 venting / washing / homing, package blow | oba |
| 40019 | 18 | `wMB_StateSealing` | heating / sealing valves, pump 2, end of tank | oba |
| 40022 | 21 | `wMB_StateHoldUp` | hold-up reasons | oba |
| 40023 | 22 | `wMB_StateProduction` | end of production, start of production | oba |
| 40024 | 23 | `wMB_StateValves` | dosing / distributor / inlet valves, MC simulation, cancel order | oba |
| 40025 | 24 | `wMB_StateDoorsEstop` | doors and e-stop switches, PAX feeder, traversing | oba |
| 40045 | 44 | `wMB_StateCleaning` | cleaning sequences running | oba |
| 40046 | 45 | `wMB_StateCleaningInLoop` | cleaning in loop | oba |
| 40501 | 500 | `wMB_StateZx1` | capper Zx state 1 | oba |
| 40502 | 501 | `wMB_StateZx2` | capper Zx state 2 | oba |
| 41233 | 1232 | `wMB_StateSealingCleanValve` | nozzle sealing clean valve | oba |
| 41235 | 1234 | `wMB_StateAtex` | ATEX ready / fault | oba |

## Komendy nalewaka (HMI → PLC)

| Modbus | %MW | Nazwa | Opis | FL |
|---|---|---|---|---|
| 40050 | 49 | `wMBStr_ClearAck` | clear counters / errors, PLC enable, HMI OK | oba |
| 40051 | 50 | `wMBStr_Production` | start / end production, cancel order, transparent mode | oba |
| 40052 | 51 | `wMBStr_Misc` | pipe emptying after finish, main counter clear, e-stop popup | oba |
| 40053 | 52 | `wMBRun_StartReset` | start / reset (filler, rotator, global), MC simulation - set | oba |
| 40054 | 53 | `wMBStop_StartReset` | start / reset (filler, rotator, global), MC simulation - reset | oba |
| 40055 | 54 | `wMBRun_Manual` | manual functions - set | oba |
| 40056 | 55 | `wMBStop_Manual` | manual functions - reset | oba |
| 40057 | 56 | `wMBRun_NozzleAxis` | nozzle axis positions, main valve, test dosing - set | oba |
| 40058 | 57 | `wMBStop_NozzleAxis` | nozzle axis positions, main valve, test dosing - reset | oba |
| 40059 | 58 | `wMBRun_Disable` | dry run disable, door disable - set | oba |
| 40060 | 59 | `wMBStop_Disable` | dry run disable, door disable - reset | oba |
| 40061 | 60 | `wMBRun_Confirm` | popup confirm / skip (UNS, centring, venting, first cycle) | oba |
| 40063 | 62 | `wMBRun_NozzleValves` | nozzle valves 1-6, DV test cycles - set | oba |
| 40064 | 63 | `wMBStop_NozzleValves` | nozzle valves 1-6, DV test cycles - reset | oba |
| 40065 | 64 | `wMBStr_PositionerSet1` | set position of positioner valve 1-16 (bit = valve) | oba |
| 40066 | 65 | `wMBStr_PositionerSet2` | set position of positioner valve 17-32 (bit = valve) | oba |
| 40067 | 66 | `wMBStr_PositionerAll` | all positioners: close, open, setpoint | oba |
| 40068 | 67 | `wMBRun_Valves` | dosing / distributor / inlet valves - set | oba |
| 40069 | 68 | `wMBStop_Valves` | dosing / distributor / inlet valves - reset | oba |
| 40074 | 73 | `wMBRun_RotatorZero` | set zero of rotators - set | FL1 |
| 40075 | 74 | `wMBStop_RotatorZero` | set zero of rotators - reset | FL1 |
| 40079 | 78 | `wMBRun_StepMove` | step move nozzles / centring up / down - set | oba |
| 40080 | 79 | `wMBStop_StepMove` | step move nozzles / centring up / down - reset | oba |
| 40081 | 80 | `wMBRun_Cleaning` | cleaning sequences, oil flush, slow conveyors, push, filler test - set | oba |
| 40082 | 81 | `wMBStop_Cleaning` | cleaning sequences, oil flush, slow conveyors, push, filler test - reset | oba |
| 40083 | 82 | `wMBStr_SealingCleanValve` | nozzle sealing clean valve (bit 2 set, bit 3 reset) | oba |
| 40490 | 489 | `wMBRun_CentrStep` | centring device PSE step up / down - set | FL1 |
| 40491 | 490 | `wMBStop_CentrStep` | centring device PSE step up / down - reset | FL1 |
| 40492 | 491 | `wMBRun_CentrMove` | centring device PSE / rotator cam move to target position - set | FL1 |
| 40493 | 492 | `wMBStop_CentrMove` | centring device PSE / rotator cam move to target position - reset | FL1 |
| 40550 | 549 | `wMBStr_ClearAckZx` | capper Zx: clear counters, PLC enable | oba |
| 40551 | 550 | `wMBStr_ClearErrZx` | capper Zx: clear errors | oba |

## Parametry nalewaka

| Modbus | %MW | Nazwa | Opis | FL |
|---|---|---|---|---|
| 40100 | 99 | `wMBPar_Filler` | filler, nozzle, tray, cycle, pump, dosing, leak options | oba |
| 40150 | 149 | `wMBPar_Options1` | capper, external pump, centring device, pump type, overflow | oba |
| 40170 | 169 | `wMBPar_Options2` | main valve start/stop, collector, DV external pump, vacuum, package blow | oba |
| 40171 | 170 | `wMBPar_Options3` | suction, PAX check, external device, Burkert correction, cleaning by 8, dry run | oba |
| 40264 | 263 | `wMBPar_Dosing` | dosing during nozzle move, correction by tank level, stop during refill | oba |
| 40350 | 349 | `wMBPar_Verification` | clean on work, cap verification, platine verification | oba |
| 40416 | 415 | `wMBPar_Venting` | test cycles only venting | oba |
| 40441 | 440 | `wMBPar_Sealing2` | heating / sealing 2 | oba |
| 40460 | 459 | `wMBPar_Caps` | cap applying / pressing 1 | oba |

## Alarmy

| Modbus | %MW | Nazwa | Opis | FL |
|---|---|---|---|---|
| 41003 | 1002 | `wMBErr0` | filler alarms word 0 | oba |
| 41004 | 1003 | `wMBErr1` | filler alarms word 1 | oba |
| 41005 | 1004 | `wMBErr2` | filler alarms word 2 | oba |
| 41006 | 1005 | `wMBErr3` | filler alarms word 3 | oba |
| 41007 | 1006 | `wMBErr4` | filler alarms word 4 | oba |
| 41008 | 1007 | `wMBErr5` | filler alarms word 5 | oba |
| 41009 | 1008 | `wMBErr6` | filler alarms word 6 | oba |
| 41010 | 1009 | `wMBErr7` | filler alarms word 7 | oba |
| 41011 | 1010 | `wMBErr8` | filler alarms word 8 | oba |
| 41012 | 1011 | `wMBErr9` | filler alarms word 9 | oba |
| 403003 | 3002 | `g_W_Tank_MBErr0` | tank alarms word 0 | oba |
| 403004 | 3003 | `g_W_Tank_MBErr1` | tank alarms word 1 | oba |
| 403005 | 3004 | `g_W_Tank_MBErr2` | tank alarms word 2 | oba |
| 403006 | 3005 | `g_W_Tank_MBErr3` | tank alarms word 3 | oba |
| 403007 | 3006 | `g_W_Tank_MBErr4` | tank alarms word 4 | oba |
| 45003 | 5002 | `wMBErrRot0` | rotator alarms word 0 | FL1 |
| 45004 | 5003 | `wMBErrRot1` | rotator alarms word 1 | FL1 |

## Wejścia

| Modbus | %MW | Nazwa | Opis | FL |
|---|---|---|---|---|
| 41236 | 1235 | `wMB_IN0` | inputs word 0 | oba |
| 41237 | 1236 | `wMB_IN1` | inputs word 1 | oba |

## Zbiornik

| Modbus | %MW | Nazwa | Opis | FL |
|---|---|---|---|---|
| 403001 | 3000 | `wMB_TankState` | tank state: work, start, auto/manual, stop, power, low level | oba |
| 403008 | 3007 | `wMB_TankStateManual` | tank manual functions, water / buffer tank air, pumps | oba |
| 403009 | 3008 | `wMB_TankStateOptions` | tank options and forced functions, confirm step window | oba |
| 403010 | 3009 | `wMB_TankStateContainer` | container empty, buffer tank pressure control valve | oba |
| 403014 | 3013 | `wMB_TankStateAuxValves` | dosing speed, refill pump, washing, prop cleaning, sprayball valves | oba |
| 403029 | 3028 | `wMB_TankStatePumps` | high max level, pump leak / feedback | oba |
| 403030 | 3029 | `wMB_TankStateBufferValvesOpen` | buffer tank valves open | oba |
| 403031 | 3030 | `wMB_TankStateBufferValvesClosed` | buffer tank valves closed | oba |
| 403032 | 3031 | `wMB_TankStateReserved` | reserved (all bits FALSE) | oba |
| 403033 | 3032 | `wMB_TankStateRinseValves` | rinse valves X / Y / Z, CIP valve T | oba |
| 403042 | 3041 | `wMB_TankStateValves` | tank valves A ... S | oba |
| 403050 | 3049 | `wMBStr_TankClearAck` | tank: clear counters, PLC enable, start / stop | oba |
| 403055 | 3054 | `wMBRun_TankManual` | tank manual functions, pumps - set | oba |
| 403056 | 3055 | `wMBStop_TankManual` | tank manual functions, pumps - reset | oba |
| 403057 | 3056 | `wMBRun_TankOptions` | tank options and forced functions - set | oba |
| 403058 | 3057 | `wMBStop_TankOptions` | tank options and forced functions - reset | oba |
| 403070 | 3069 | `wMBRun_BufferValves` | buffer tank valves, rinsing, CIP valve T - set | oba |
| 403071 | 3070 | `wMBStop_BufferValves` | buffer tank valves, rinsing, CIP valve T - reset | oba |
| 403072 | 3071 | `wMBRun_TankValves` | tank valves A ... S - set | oba |
| 403073 | 3072 | `wMBStop_TankValves` | tank valves A ... S - reset | oba |
| 403074 | 3073 | `wMBRun_Container` | container add / clear - set | oba |
| 403075 | 3074 | `wMBStop_Container` | container add / clear - reset | oba |
| 403076 | 3075 | `wMBRun_TankAuxValves` | refill pump, washing, prop cleaning valves - set | oba |
| 403077 | 3076 | `wMBStop_TankAuxValves` | refill pump, washing, prop cleaning valves - reset | oba |
| 403100 | 3099 | `wMBPar_Tank` | tank parameters: fast flow, water for cleaning, clean in loop | oba |

## Dozowanie (obszar Modbus master, bloki po 6 dysz co 200 słów od %MW6000)

| Modbus | %MW | Nazwa | Opis | FL |
|---|---|---|---|---|
| 46003 | 6002 | `wMBDos_Err1_N01_06` | dosing errors nozzles 1-6: flowmeter count, dosing cycle | oba |
| 46004 | 6003 | `wMBDos_Err2_N01_06` | dosing errors nozzles 1-6: correction calculation | oba |
| 46009 | 6008 | `wMBDos_NozzleOut01_16` | nozzle outputs 1-16 | oba |
| 46010 | 6009 | `wMBDos_NozzleOut17_32` | nozzle outputs 17-32 | oba |
| 46013 | 6012 | `wMBDos_N01_ActDose_L` | nozzle 1: actual dose x10, low word | oba |
| 46014 | 6013 | `wMBDos_N01_ActDose_H` | nozzle 1: actual dose x10, high word | oba |
| 46015 | 6014 | `wMBDos_N02_ActDose_L` | nozzle 2: actual dose x10, low word | oba |
| 46016 | 6015 | `wMBDos_N02_ActDose_H` | nozzle 2: actual dose x10, high word | oba |
| 46017 | 6016 | `wMBDos_N03_ActDose_L` | nozzle 3: actual dose x10, low word | oba |
| 46018 | 6017 | `wMBDos_N03_ActDose_H` | nozzle 3: actual dose x10, high word | oba |
| 46019 | 6018 | `wMBDos_N04_ActDose_L` | nozzle 4: actual dose x10, low word | oba |
| 46020 | 6019 | `wMBDos_N04_ActDose_H` | nozzle 4: actual dose x10, high word | oba |
| 46021 | 6020 | `wMBDos_N05_ActDose_L` | nozzle 5: actual dose x10, low word | oba |
| 46022 | 6021 | `wMBDos_N05_ActDose_H` | nozzle 5: actual dose x10, high word | oba |
| 46023 | 6022 | `wMBDos_N06_ActDose_L` | nozzle 6: actual dose x10, low word | oba |
| 46024 | 6023 | `wMBDos_N06_ActDose_H` | nozzle 6: actual dose x10, high word | oba |
| 46025 | 6024 | `wMBDos_N01_CalcDose_L` | nozzle 1: calculated dose x10, low word | oba |
| 46026 | 6025 | `wMBDos_N01_CalcDose_H` | nozzle 1: calculated dose x10, high word | oba |
| 46027 | 6026 | `wMBDos_N02_CalcDose_L` | nozzle 2: calculated dose x10, low word | oba |
| 46028 | 6027 | `wMBDos_N02_CalcDose_H` | nozzle 2: calculated dose x10, high word | oba |
| 46029 | 6028 | `wMBDos_N03_CalcDose_L` | nozzle 3: calculated dose x10, low word | oba |
| 46030 | 6029 | `wMBDos_N03_CalcDose_H` | nozzle 3: calculated dose x10, high word | oba |
| 46031 | 6030 | `wMBDos_N04_CalcDose_L` | nozzle 4: calculated dose x10, low word | oba |
| 46032 | 6031 | `wMBDos_N04_CalcDose_H` | nozzle 4: calculated dose x10, high word | oba |
| 46033 | 6032 | `wMBDos_N05_CalcDose_L` | nozzle 5: calculated dose x10, low word | oba |
| 46034 | 6033 | `wMBDos_N05_CalcDose_H` | nozzle 5: calculated dose x10, high word | oba |
| 46035 | 6034 | `wMBDos_N06_CalcDose_L` | nozzle 6: calculated dose x10, low word | oba |
| 46036 | 6035 | `wMBDos_N06_CalcDose_H` | nozzle 6: calculated dose x10, high word | oba |
| 46037 | 6036 | `wMBDos_N01_OverFill_L` | nozzle 1: overfill x10, low word | oba |
| 46038 | 6037 | `wMBDos_N01_OverFill_H` | nozzle 1: overfill x10, high word | oba |
| 46039 | 6038 | `wMBDos_N02_OverFill_L` | nozzle 2: overfill x10, low word | oba |
| 46040 | 6039 | `wMBDos_N02_OverFill_H` | nozzle 2: overfill x10, high word | oba |
| 46041 | 6040 | `wMBDos_N03_OverFill_L` | nozzle 3: overfill x10, low word | oba |
| 46042 | 6041 | `wMBDos_N03_OverFill_H` | nozzle 3: overfill x10, high word | oba |
| 46043 | 6042 | `wMBDos_N04_OverFill_L` | nozzle 4: overfill x10, low word | oba |
| 46044 | 6043 | `wMBDos_N04_OverFill_H` | nozzle 4: overfill x10, high word | oba |
| 46045 | 6044 | `wMBDos_N05_OverFill_L` | nozzle 5: overfill x10, low word | oba |
| 46046 | 6045 | `wMBDos_N05_OverFill_H` | nozzle 5: overfill x10, high word | oba |
| 46047 | 6046 | `wMBDos_N06_OverFill_L` | nozzle 6: overfill x10, low word | oba |
| 46048 | 6047 | `wMBDos_N06_OverFill_H` | nozzle 6: overfill x10, high word | oba |
| 46051 | 6050 | `wMBDos_Err1Reset_N01_06` | reset of wMBDos_Err1_N01_06 | oba |
| 46053 | 6052 | `wMBDos_Err2Reset_N01_06` | reset of wMBDos_Err2_N01_06 | oba |
| 46055 | 6054 | `wMBDos_Cmd` | dosing commands (bit 10: clear dosing correction) | oba |
| 46057 | 6056 | `wMBDos_NozzleOpen01_16` | manual open nozzle 1-16 | oba |
| 46058 | 6057 | `wMBDos_NozzleClose01_16` | manual close nozzle 1-16 | oba |
| 46059 | 6058 | `wMBDos_NozzleOpen17_32` | manual open nozzle 17-32 | oba |
| 46060 | 6059 | `wMBDos_NozzleClose17_32` | manual close nozzle 17-32 | oba |
| 46102 | 6101 | `wMBDos_DosDelayCycle` | dosing delay cycle | oba |
| 46103 | 6102 | `wMBDos_InitialDose` | initial dose | oba |
| 46105 | 6104 | `wMBDos_MainDose` | main dose | oba |
| 46107 | 6106 | `wMBDos_TotalDoseL` | total dose, low word | oba |
| 46108 | 6107 | `wMBDos_TotalDoseH` | total dose, high word | oba |
| 46110 | 6109 | `wMBDos_NozzleCorr01` | correction of nozzle 1 | oba |
| 46111 | 6110 | `wMBDos_NozzleCorr02` | correction of nozzle 2 | oba |
| 46112 | 6111 | `wMBDos_NozzleCorr03` | correction of nozzle 3 | oba |
| 46113 | 6112 | `wMBDos_NozzleCorr04` | correction of nozzle 4 | oba |
| 46114 | 6113 | `wMBDos_NozzleCorr05` | correction of nozzle 5 | oba |
| 46115 | 6114 | `wMBDos_NozzleCorr06` | correction of nozzle 6 | oba |
| 46116 | 6115 | `wMBDos_NozzleCorr07` | correction of nozzle 7 | oba |
| 46117 | 6116 | `wMBDos_NozzleCorr08` | correction of nozzle 8 | oba |
| 46118 | 6117 | `wMBDos_NozzleCorr09` | correction of nozzle 9 | oba |
| 46119 | 6118 | `wMBDos_NozzleCorr10` | correction of nozzle 10 | oba |
| 46120 | 6119 | `wMBDos_NozzleCorr11` | correction of nozzle 11 | oba |
| 46121 | 6120 | `wMBDos_NozzleCorr12` | correction of nozzle 12 | oba |
| 46122 | 6121 | `wMBDos_NozzleCorr13` | correction of nozzle 13 | oba |
| 46123 | 6122 | `wMBDos_NozzleCorr14` | correction of nozzle 14 | oba |
| 46124 | 6123 | `wMBDos_NozzleCorr15` | correction of nozzle 15 | oba |
| 46125 | 6124 | `wMBDos_NozzleCorr16` | correction of nozzle 16 | oba |
| 46126 | 6125 | `wMBDos_NozzleCorr17` | correction of nozzle 17 | oba |
| 46127 | 6126 | `wMBDos_NozzleCorr18` | correction of nozzle 18 | oba |
| 46128 | 6127 | `wMBDos_NozzleCorr19` | correction of nozzle 19 | oba |
| 46129 | 6128 | `wMBDos_NozzleCorr20` | correction of nozzle 20 | oba |
| 46130 | 6129 | `wMBDos_NozzleCorr21` | correction of nozzle 21 | oba |
| 46131 | 6130 | `wMBDos_NozzleCorr22` | correction of nozzle 22 | oba |
| 46132 | 6131 | `wMBDos_NozzleCorr23` | correction of nozzle 23 | oba |
| 46133 | 6132 | `wMBDos_NozzleCorr24` | correction of nozzle 24 | oba |
| 46134 | 6133 | `wMBDos_NozzleCorr25` | correction of nozzle 25 | oba |
| 46135 | 6134 | `wMBDos_NozzleCorr26` | correction of nozzle 26 | oba |
| 46136 | 6135 | `wMBDos_NozzleCorr27` | correction of nozzle 27 | oba |
| 46137 | 6136 | `wMBDos_NozzleCorr28` | correction of nozzle 28 | oba |
| 46138 | 6137 | `wMBDos_NozzleCorr29` | correction of nozzle 29 | oba |
| 46139 | 6138 | `wMBDos_NozzleCorr30` | correction of nozzle 30 | oba |
| 46140 | 6139 | `wMBDos_NozzleCorr31` | correction of nozzle 31 | oba |
| 46141 | 6140 | `wMBDos_NozzleCorr32` | correction of nozzle 32 | oba |
| 46151 | 6150 | `wMBDos_DosDelayCalcCorr` | delay of correction calculation | oba |
| 46153 | 6152 | `wMBDos_DosMaxTimeCycle` | max dosing cycle time | oba |
| 46154 | 6153 | `wMBDos_DosingCorrFactor` | dosing correction factor | oba |
| 46155 | 6154 | `wMBDos_DeficiencyDose` | deficiency dose | oba |
| 46156 | 6155 | `wMBDos_NozzleNumberBefore` | nozzle number before | oba |
| 46157 | 6156 | `wMBDos_TotalDoseMin_L` | total dose min, low word | oba |
| 46158 | 6157 | `wMBDos_TotalDoseMin_H` | total dose min, high word | oba |
| 46159 | 6158 | `wMBDos_TotalDoseMax_L` | total dose max, low word | oba |
| 46160 | 6159 | `wMBDos_TotalDoseMax_H` | total dose max, high word | oba |
| 46203 | 6202 | `wMBDos_Err1_N07_12` | dosing errors nozzles 7-12: flowmeter count, dosing cycle | oba |
| 46204 | 6203 | `wMBDos_Err2_N07_12` | dosing errors nozzles 7-12: correction calculation | oba |
| 46213 | 6212 | `wMBDos_N07_ActDose_L` | nozzle 7: actual dose x10, low word | oba |
| 46214 | 6213 | `wMBDos_N07_ActDose_H` | nozzle 7: actual dose x10, high word | oba |
| 46215 | 6214 | `wMBDos_N08_ActDose_L` | nozzle 8: actual dose x10, low word | oba |
| 46216 | 6215 | `wMBDos_N08_ActDose_H` | nozzle 8: actual dose x10, high word | oba |
| 46217 | 6216 | `wMBDos_N09_ActDose_L` | nozzle 9: actual dose x10, low word | oba |
| 46218 | 6217 | `wMBDos_N09_ActDose_H` | nozzle 9: actual dose x10, high word | oba |
| 46219 | 6218 | `wMBDos_N10_ActDose_L` | nozzle 10: actual dose x10, low word | oba |
| 46220 | 6219 | `wMBDos_N10_ActDose_H` | nozzle 10: actual dose x10, high word | oba |
| 46221 | 6220 | `wMBDos_N11_ActDose_L` | nozzle 11: actual dose x10, low word | oba |
| 46222 | 6221 | `wMBDos_N11_ActDose_H` | nozzle 11: actual dose x10, high word | oba |
| 46223 | 6222 | `wMBDos_N12_ActDose_L` | nozzle 12: actual dose x10, low word | oba |
| 46224 | 6223 | `wMBDos_N12_ActDose_H` | nozzle 12: actual dose x10, high word | oba |
| 46225 | 6224 | `wMBDos_N07_CalcDose_L` | nozzle 7: calculated dose x10, low word | oba |
| 46226 | 6225 | `wMBDos_N07_CalcDose_H` | nozzle 7: calculated dose x10, high word | oba |
| 46227 | 6226 | `wMBDos_N08_CalcDose_L` | nozzle 8: calculated dose x10, low word | oba |
| 46228 | 6227 | `wMBDos_N08_CalcDose_H` | nozzle 8: calculated dose x10, high word | oba |
| 46229 | 6228 | `wMBDos_N09_CalcDose_L` | nozzle 9: calculated dose x10, low word | oba |
| 46230 | 6229 | `wMBDos_N09_CalcDose_H` | nozzle 9: calculated dose x10, high word | oba |
| 46231 | 6230 | `wMBDos_N10_CalcDose_L` | nozzle 10: calculated dose x10, low word | oba |
| 46232 | 6231 | `wMBDos_N10_CalcDose_H` | nozzle 10: calculated dose x10, high word | oba |
| 46233 | 6232 | `wMBDos_N11_CalcDose_L` | nozzle 11: calculated dose x10, low word | oba |
| 46234 | 6233 | `wMBDos_N11_CalcDose_H` | nozzle 11: calculated dose x10, high word | oba |
| 46235 | 6234 | `wMBDos_N12_CalcDose_L` | nozzle 12: calculated dose x10, low word | oba |
| 46236 | 6235 | `wMBDos_N12_CalcDose_H` | nozzle 12: calculated dose x10, high word | oba |
| 46237 | 6236 | `wMBDos_N07_OverFill_L` | nozzle 7: overfill x10, low word | oba |
| 46238 | 6237 | `wMBDos_N07_OverFill_H` | nozzle 7: overfill x10, high word | oba |
| 46239 | 6238 | `wMBDos_N08_OverFill_L` | nozzle 8: overfill x10, low word | oba |
| 46240 | 6239 | `wMBDos_N08_OverFill_H` | nozzle 8: overfill x10, high word | oba |
| 46241 | 6240 | `wMBDos_N09_OverFill_L` | nozzle 9: overfill x10, low word | oba |
| 46242 | 6241 | `wMBDos_N09_OverFill_H` | nozzle 9: overfill x10, high word | oba |
| 46243 | 6242 | `wMBDos_N10_OverFill_L` | nozzle 10: overfill x10, low word | oba |
| 46244 | 6243 | `wMBDos_N10_OverFill_H` | nozzle 10: overfill x10, high word | oba |
| 46245 | 6244 | `wMBDos_N11_OverFill_L` | nozzle 11: overfill x10, low word | oba |
| 46246 | 6245 | `wMBDos_N11_OverFill_H` | nozzle 11: overfill x10, high word | oba |
| 46247 | 6246 | `wMBDos_N12_OverFill_L` | nozzle 12: overfill x10, low word | oba |
| 46248 | 6247 | `wMBDos_N12_OverFill_H` | nozzle 12: overfill x10, high word | oba |
| 46251 | 6250 | `wMBDos_Err1Reset_N07_12` | reset of wMBDos_Err1_N07_12 | oba |
| 46253 | 6252 | `wMBDos_Err2Reset_N07_12` | reset of wMBDos_Err2_N07_12 | oba |
| 46403 | 6402 | `wMBDos_Err1_N13_18` | dosing errors nozzles 13-18: flowmeter count, dosing cycle | oba |
| 46404 | 6403 | `wMBDos_Err2_N13_18` | dosing errors nozzles 13-18: correction calculation | oba |
| 46413 | 6412 | `wMBDos_N13_ActDose_L` | nozzle 13: actual dose x10, low word | oba |
| 46414 | 6413 | `wMBDos_N13_ActDose_H` | nozzle 13: actual dose x10, high word | oba |
| 46415 | 6414 | `wMBDos_N14_ActDose_L` | nozzle 14: actual dose x10, low word | oba |
| 46416 | 6415 | `wMBDos_N14_ActDose_H` | nozzle 14: actual dose x10, high word | oba |
| 46417 | 6416 | `wMBDos_N15_ActDose_L` | nozzle 15: actual dose x10, low word | oba |
| 46418 | 6417 | `wMBDos_N15_ActDose_H` | nozzle 15: actual dose x10, high word | oba |
| 46419 | 6418 | `wMBDos_N16_ActDose_L` | nozzle 16: actual dose x10, low word | oba |
| 46420 | 6419 | `wMBDos_N16_ActDose_H` | nozzle 16: actual dose x10, high word | oba |
| 46421 | 6420 | `wMBDos_N17_ActDose_L` | nozzle 17: actual dose x10, low word | oba |
| 46422 | 6421 | `wMBDos_N17_ActDose_H` | nozzle 17: actual dose x10, high word | oba |
| 46423 | 6422 | `wMBDos_N18_ActDose_L` | nozzle 18: actual dose x10, low word | oba |
| 46424 | 6423 | `wMBDos_N18_ActDose_H` | nozzle 18: actual dose x10, high word | oba |
| 46425 | 6424 | `wMBDos_N13_CalcDose_L` | nozzle 13: calculated dose x10, low word | oba |
| 46426 | 6425 | `wMBDos_N13_CalcDose_H` | nozzle 13: calculated dose x10, high word | oba |
| 46427 | 6426 | `wMBDos_N14_CalcDose_L` | nozzle 14: calculated dose x10, low word | oba |
| 46428 | 6427 | `wMBDos_N14_CalcDose_H` | nozzle 14: calculated dose x10, high word | oba |
| 46429 | 6428 | `wMBDos_N15_CalcDose_L` | nozzle 15: calculated dose x10, low word | oba |
| 46430 | 6429 | `wMBDos_N15_CalcDose_H` | nozzle 15: calculated dose x10, high word | oba |
| 46431 | 6430 | `wMBDos_N16_CalcDose_L` | nozzle 16: calculated dose x10, low word | oba |
| 46432 | 6431 | `wMBDos_N16_CalcDose_H` | nozzle 16: calculated dose x10, high word | oba |
| 46433 | 6432 | `wMBDos_N17_CalcDose_L` | nozzle 17: calculated dose x10, low word | oba |
| 46434 | 6433 | `wMBDos_N17_CalcDose_H` | nozzle 17: calculated dose x10, high word | oba |
| 46435 | 6434 | `wMBDos_N18_CalcDose_L` | nozzle 18: calculated dose x10, low word | oba |
| 46436 | 6435 | `wMBDos_N18_CalcDose_H` | nozzle 18: calculated dose x10, high word | oba |
| 46437 | 6436 | `wMBDos_N13_OverFill_L` | nozzle 13: overfill x10, low word | oba |
| 46438 | 6437 | `wMBDos_N13_OverFill_H` | nozzle 13: overfill x10, high word | oba |
| 46439 | 6438 | `wMBDos_N14_OverFill_L` | nozzle 14: overfill x10, low word | oba |
| 46440 | 6439 | `wMBDos_N14_OverFill_H` | nozzle 14: overfill x10, high word | oba |
| 46441 | 6440 | `wMBDos_N15_OverFill_L` | nozzle 15: overfill x10, low word | oba |
| 46442 | 6441 | `wMBDos_N15_OverFill_H` | nozzle 15: overfill x10, high word | oba |
| 46443 | 6442 | `wMBDos_N16_OverFill_L` | nozzle 16: overfill x10, low word | oba |
| 46444 | 6443 | `wMBDos_N16_OverFill_H` | nozzle 16: overfill x10, high word | oba |
| 46445 | 6444 | `wMBDos_N17_OverFill_L` | nozzle 17: overfill x10, low word | oba |
| 46446 | 6445 | `wMBDos_N17_OverFill_H` | nozzle 17: overfill x10, high word | oba |
| 46447 | 6446 | `wMBDos_N18_OverFill_L` | nozzle 18: overfill x10, low word | oba |
| 46448 | 6447 | `wMBDos_N18_OverFill_H` | nozzle 18: overfill x10, high word | oba |
| 46451 | 6450 | `wMBDos_Err1Reset_N13_18` | reset of wMBDos_Err1_N13_18 | oba |
| 46453 | 6452 | `wMBDos_Err2Reset_N13_18` | reset of wMBDos_Err2_N13_18 | oba |
| 46613 | 6612 | `wMBDos_N19_ActDose_L` | nozzle 19: actual dose x10, low word | oba |
| 46614 | 6613 | `wMBDos_N19_ActDose_H` | nozzle 19: actual dose x10, high word | oba |
| 46615 | 6614 | `wMBDos_N20_ActDose_L` | nozzle 20: actual dose x10, low word | oba |
| 46616 | 6615 | `wMBDos_N20_ActDose_H` | nozzle 20: actual dose x10, high word | oba |
| 46617 | 6616 | `wMBDos_N21_ActDose_L` | nozzle 21: actual dose x10, low word | oba |
| 46618 | 6617 | `wMBDos_N21_ActDose_H` | nozzle 21: actual dose x10, high word | oba |
| 46619 | 6618 | `wMBDos_N22_ActDose_L` | nozzle 22: actual dose x10, low word | oba |
| 46620 | 6619 | `wMBDos_N22_ActDose_H` | nozzle 22: actual dose x10, high word | oba |
| 46621 | 6620 | `wMBDos_N23_ActDose_L` | nozzle 23: actual dose x10, low word | oba |
| 46622 | 6621 | `wMBDos_N23_ActDose_H` | nozzle 23: actual dose x10, high word | oba |
| 46623 | 6622 | `wMBDos_N24_ActDose_L` | nozzle 24: actual dose x10, low word | oba |
| 46624 | 6623 | `wMBDos_N24_ActDose_H` | nozzle 24: actual dose x10, high word | oba |
| 46625 | 6624 | `wMBDos_N19_CalcDose_L` | nozzle 19: calculated dose x10, low word | oba |
| 46626 | 6625 | `wMBDos_N19_CalcDose_H` | nozzle 19: calculated dose x10, high word | oba |
| 46627 | 6626 | `wMBDos_N20_CalcDose_L` | nozzle 20: calculated dose x10, low word | oba |
| 46628 | 6627 | `wMBDos_N20_CalcDose_H` | nozzle 20: calculated dose x10, high word | oba |
| 46629 | 6628 | `wMBDos_N21_CalcDose_L` | nozzle 21: calculated dose x10, low word | oba |
| 46630 | 6629 | `wMBDos_N21_CalcDose_H` | nozzle 21: calculated dose x10, high word | oba |
| 46631 | 6630 | `wMBDos_N22_CalcDose_L` | nozzle 22: calculated dose x10, low word | oba |
| 46632 | 6631 | `wMBDos_N22_CalcDose_H` | nozzle 22: calculated dose x10, high word | oba |
| 46633 | 6632 | `wMBDos_N23_CalcDose_L` | nozzle 23: calculated dose x10, low word | oba |
| 46634 | 6633 | `wMBDos_N23_CalcDose_H` | nozzle 23: calculated dose x10, high word | oba |
| 46635 | 6634 | `wMBDos_N24_CalcDose_L` | nozzle 24: calculated dose x10, low word | oba |
| 46636 | 6635 | `wMBDos_N24_CalcDose_H` | nozzle 24: calculated dose x10, high word | oba |
| 46637 | 6636 | `wMBDos_N19_OverFill_L` | nozzle 19: overfill x10, low word | oba |
| 46638 | 6637 | `wMBDos_N19_OverFill_H` | nozzle 19: overfill x10, high word | oba |
| 46639 | 6638 | `wMBDos_N20_OverFill_L` | nozzle 20: overfill x10, low word | oba |
| 46641 | 6640 | `wMBDos_N21_OverFill_L` | nozzle 21: overfill x10, low word | oba |
| 46642 | 6641 | `wMBDos_N21_OverFill_H` | nozzle 21: overfill x10, high word | oba |
| 46643 | 6642 | `wMBDos_N22_OverFill_L` | nozzle 22: overfill x10, low word | oba |
| 46644 | 6643 | `wMBDos_N22_OverFill_H` | nozzle 22: overfill x10, high word | oba |
| 46645 | 6644 | `wMBDos_N23_OverFill_L` | nozzle 23: overfill x10, low word | oba |
| 46646 | 6645 | `wMBDos_N23_OverFill_H` | nozzle 23: overfill x10, high word | oba |
| 46647 | 6646 | `wMBDos_N24_OverFill_L` | nozzle 24: overfill x10, low word | oba |
| 46648 | 6647 | `wMBDos_N24_OverFill_H` | nozzle 24: overfill x10, high word | oba |
| 46813 | 6812 | `wMBDos_N25_ActDose_L` | nozzle 25: actual dose x10, low word | oba |
| 46814 | 6813 | `wMBDos_N25_ActDose_H` | nozzle 25: actual dose x10, high word | oba |
| 46815 | 6814 | `wMBDos_N26_ActDose_L` | nozzle 26: actual dose x10, low word | oba |
| 46816 | 6815 | `wMBDos_N26_ActDose_H` | nozzle 26: actual dose x10, high word | oba |
| 46817 | 6816 | `wMBDos_N27_ActDose_L` | nozzle 27: actual dose x10, low word | oba |
| 46818 | 6817 | `wMBDos_N27_ActDose_H` | nozzle 27: actual dose x10, high word | oba |
| 46819 | 6818 | `wMBDos_N28_ActDose_L` | nozzle 28: actual dose x10, low word | oba |
| 46820 | 6819 | `wMBDos_N28_ActDose_H` | nozzle 28: actual dose x10, high word | oba |
| 46821 | 6820 | `wMBDos_N29_ActDose_L` | nozzle 29: actual dose x10, low word | oba |
| 46822 | 6821 | `wMBDos_N29_ActDose_H` | nozzle 29: actual dose x10, high word | oba |
| 46823 | 6822 | `wMBDos_N30_ActDose_L` | nozzle 30: actual dose x10, low word | oba |
| 46824 | 6823 | `wMBDos_N30_ActDose_H` | nozzle 30: actual dose x10, high word | oba |
| 46825 | 6824 | `wMBDos_N25_CalcDose_L` | nozzle 25: calculated dose x10, low word | oba |
| 46826 | 6825 | `wMBDos_N25_CalcDose_H` | nozzle 25: calculated dose x10, high word | oba |
| 46827 | 6826 | `wMBDos_N26_CalcDose_L` | nozzle 26: calculated dose x10, low word | oba |
| 46828 | 6827 | `wMBDos_N26_CalcDose_H` | nozzle 26: calculated dose x10, high word | oba |
| 46829 | 6828 | `wMBDos_N27_CalcDose_L` | nozzle 27: calculated dose x10, low word | oba |
| 46830 | 6829 | `wMBDos_N27_CalcDose_H` | nozzle 27: calculated dose x10, high word | oba |
| 46831 | 6830 | `wMBDos_N28_CalcDose_L` | nozzle 28: calculated dose x10, low word | oba |
| 46832 | 6831 | `wMBDos_N28_CalcDose_H` | nozzle 28: calculated dose x10, high word | oba |
| 46833 | 6832 | `wMBDos_N29_CalcDose_L` | nozzle 29: calculated dose x10, low word | oba |
| 46834 | 6833 | `wMBDos_N29_CalcDose_H` | nozzle 29: calculated dose x10, high word | oba |
| 46835 | 6834 | `wMBDos_N30_CalcDose_L` | nozzle 30: calculated dose x10, low word | oba |
| 46836 | 6835 | `wMBDos_N30_CalcDose_H` | nozzle 30: calculated dose x10, high word | oba |
| 46837 | 6836 | `wMBDos_N25_OverFill_L` | nozzle 25: overfill x10, low word | oba |
| 46838 | 6837 | `wMBDos_N25_OverFill_H` | nozzle 25: overfill x10, high word | oba |
| 46839 | 6838 | `wMBDos_N26_OverFill_L` | nozzle 26: overfill x10, low word | oba |
| 46840 | 6839 | `wMBDos_N26_OverFill_H` | nozzle 26: overfill x10, high word | oba |
| 46841 | 6840 | `wMBDos_N27_OverFill_L` | nozzle 27: overfill x10, low word | oba |
| 46842 | 6841 | `wMBDos_N27_OverFill_H` | nozzle 27: overfill x10, high word | oba |
| 46843 | 6842 | `wMBDos_N28_OverFill_L` | nozzle 28: overfill x10, low word | oba |
| 46844 | 6843 | `wMBDos_N28_OverFill_H` | nozzle 28: overfill x10, high word | oba |
| 46845 | 6844 | `wMBDos_N29_OverFill_L` | nozzle 29: overfill x10, low word | oba |
| 46846 | 6845 | `wMBDos_N29_OverFill_H` | nozzle 29: overfill x10, high word | oba |
| 46847 | 6846 | `wMBDos_N30_OverFill_L` | nozzle 30: overfill x10, low word | oba |
| 46848 | 6847 | `wMBDos_N30_OverFill_H` | nozzle 30: overfill x10, high word | oba |
| 47013 | 7012 | `wMBDos_N31_ActDose_L` | nozzle 31: actual dose x10, low word | oba |
| 47014 | 7013 | `wMBDos_N31_ActDose_H` | nozzle 31: actual dose x10, high word | oba |
| 47015 | 7014 | `wMBDos_N32_ActDose_L` | nozzle 32: actual dose x10, low word | oba |
| 47016 | 7015 | `wMBDos_N32_ActDose_H` | nozzle 32: actual dose x10, high word | oba |
| 47025 | 7024 | `wMBDos_N31_CalcDose_L` | nozzle 31: calculated dose x10, low word | oba |
| 47026 | 7025 | `wMBDos_N31_CalcDose_H` | nozzle 31: calculated dose x10, high word | oba |
| 47027 | 7026 | `wMBDos_N32_CalcDose_L` | nozzle 32: calculated dose x10, low word | oba |
| 47028 | 7027 | `wMBDos_N32_CalcDose_H` | nozzle 32: calculated dose x10, high word | oba |
| 47037 | 7036 | `wMBDos_N31_OverFill_L` | nozzle 31: overfill x10, low word | oba |
| 47038 | 7037 | `wMBDos_N31_OverFill_H` | nozzle 31: overfill x10, high word | oba |
| 47039 | 7038 | `wMBDos_N32_OverFill_L` | nozzle 32: overfill x10, low word | oba |
| 47040 | 7039 | `wMBDos_N32_OverFill_H` | nozzle 32: overfill x10, high word | oba |

## Do wyjaśnienia

- **%MW475**: pod tym samym adresem są `wMB_ManifoldCleaningTime` (czas mycia kolektora, `worker_cip_param`, `WORK_TANK_DRIVES`) i `wMB_InputConv1Speed` (prędkość przenośnika, `worker_machine`, `worker_rotator_machine`). Jedno ustawienie na HMI zmienia oba parametry – trzeba ustalić docelowy adres jednego z nich po stronie HMI.
- **%MW6439** (`wMBDos_N14_OverFill_H`): w `worker_flowmeter.statistics` zapisują go dwie linie – dla dyszy 14 i dyszy 20 (zapewne miało być `wMBDos_N20_OverFill_H`, %MW6639, który nie jest zapisywany). Zachowanie pozostawione bez zmian.
