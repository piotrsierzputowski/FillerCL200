__METADATA__
{
  "v3Meta": {
    "objectGuid": "657cc6d0-b90e-4caf-9b26-035aa68b56ec",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
// Digital twin (branch twin-simulation): simulated end-position feedback for valves, centring device, tray and
// safety air valves. Runs always (status for the twin panel); the inputs are replaced only while
// twin_xSimInputs = TRUE, and then the physical mapping in InOut / worker_festo_in is skipped.
// Called at the end of SR_Motion.InOut (TASK_SR_MainMachine, 10 ms); worker_twinFestoIn copies the Festo part.
// Element numbers = bit numbers in twin_dwCmd / twin_dwFbActive / twin_dwFbIdle / twin_dwNoFb*:
//    0 A_MainInletValve
//    1 D_InletDrainValve
//    2 T_CIP_Valve
//    3 Y_RinsingValve
//    4 Z_RinsingValve
//    5 N_ManifoldValve
//    6 O_Manifold_1_8_DrainValve
//    7 P_Manifold_9_16_DrainValve
//    8 R_Manifold_17_24_DrainValve
//    9 S_Manifold_25_32_DrainValve
//   10 J_CollectorDrainValve
//   11 (free, FIL-63: J2_CollectorDrainValve removed)
//   12 (free, FIL-63: H_SprayballValve removed)
//   13 (free, FIL-63: I_SprayballValve removed)
//   14 CentringDevice
//   15 Tray
//   16 AirFL1
//   17 AirTank1
//   18 AirTank2
// Air valves (16..18) are switched by the safety program: simulated from machine.safetyStatus.fillerRDY.
// Pressure sensors = active end (TRUE with fillerRDY), ValveConfirm = idle end (valve closed: FALSE with fillerRDY).
PROGRAM worker_twinInputs
VAR
	axCmd		: ARRAY[0..18] OF BOOL;
	aAct		: ARRAY[0..18] OF FB_TwinActuator;
	i			: INT;
	tTravel		: TIME;
	dwBit		: DWORD;
	dwCmd		: DWORD;
	dwActive	: DWORD;
	dwIdle		: DWORD;
	tNow		: TIME;
	tLast		: TIME;
	xFirst		: BOOL:= TRUE;
	rDt			: REAL;
	k			: INT;
	iNozOpen	: INT;		// FIL-67: open nozzle valves
	xOutlet		: BOOL;		// FIL-67: tank outlet open (F or N)
	xManifold	: BOOL;		// FIL-67: manifold drain open (O, P, R or S)
END_VAR
__IMPLEMENTATION__
// simulated servo axes: the M262 simulator cannot bring Sercos up (DAL axes in ErrorStop), so SR_Main skips its
// Sercos init and the TW_MC_* blocks run on the axis model of worker_twinAxes
g_xSercos3SimulatedMode:= twin_xSimAxes;
worker_twinAxes();

// command of each element (bit i of twin_dwCmd)
axCmd[0]:= machine.io.out.A_MainInletValve;	// 0 A_MainInletValve
axCmd[1]:= machine.io.out.D_InletDrainValve;	// 1 D_InletDrainValve
axCmd[2]:= machine.io.out.T_CIP_Valve;	// 2 T_CIP_Valve
axCmd[3]:= machine.io.out.Y_RinsingValve;	// 3 Y_RinsingValve
axCmd[4]:= machine.io.out.Z_RinsingValve;	// 4 Z_RinsingValve
axCmd[5]:= machine.io.out.N_ManifoldValve;	// 5 N_ManifoldValve
axCmd[6]:= machine.io.out.O_Manifold_1_8_DrainValve;	// 6 O_Manifold_1_8_DrainValve
axCmd[7]:= machine.io.out.P_Manifold_9_16_DrainValve;	// 7 P_Manifold_9_16_DrainValve
axCmd[8]:= machine.io.out.R_Manifold_17_24_DrainValve;	// 8 R_Manifold_17_24_DrainValve
axCmd[9]:= machine.io.out.S_Manifold_25_32_DrainValve;	// 9 S_Manifold_25_32_DrainValve
axCmd[10]:= machine.io.out.J_CollectorDrainValve;	// 10 J_CollectorDrainValve
axCmd[14]:= machine.io.out.CentringDevice;	// 14 CentringDevice
axCmd[15]:= machine.io.out.Tray;	// 15 Tray
axCmd[16]:= machine.safetyStatus.fillerRDY;	// 16 AirFL1
axCmd[17]:= machine.safetyStatus.fillerRDY;	// 17 AirTank1
axCmd[18]:= machine.safetyStatus.fillerRDY;	// 18 AirTank2

dwCmd:= 0;
dwActive:= 0;
dwIdle:= 0;
FOR i:= 0 TO 18 DO
	IF i <= 13 THEN			tTravel:= twin_tValve;
	ELSIF i = 14 THEN		tTravel:= twin_tCentr;
	ELSIF i = 15 THEN		tTravel:= twin_tTray;
	ELSE					tTravel:= twin_tAir;
	END_IF
	dwBit:= SHL(DWORD#1, i);
	aAct[i](xCmd:= axCmd[i], tTravel:= tTravel,
		xNoFbActive:= (twin_dwNoFbActive AND dwBit) <> 0,
		xNoFbIdle:= (twin_dwNoFbIdle AND dwBit) <> 0);
	IF axCmd[i] THEN			dwCmd:= dwCmd OR dwBit;			END_IF
	IF aAct[i].xActive THEN		dwActive:= dwActive OR dwBit;	END_IF
	IF aAct[i].xIdle THEN		dwIdle:= dwIdle OR dwBit;		END_IF
END_FOR
twin_dwCmd:= dwCmd;
twin_dwFbActive:= dwActive;
twin_dwFbIdle:= dwIdle;

// buffer tank level (FIL-67): inflow through main inlet valve A; the level falls only while the tank outlet is open
// (F command - F has no simulated feedback - or N feedback) AND something takes the product: open manifold drain
// O, P, R or S (fixed rate twin_rTankOutflow) and/or open nozzles (twin_rFlowRate pulses/s of 0.1 g per nozzle,
// the flow model of FB_PLC_NozzleDosing, so one dosing cycle takes dose x 32 nozzles)
tNow:= TIME();
IF xFirst THEN
	tLast:= tNow;
	xFirst:= FALSE;
END_IF
rDt:= TIME_TO_REAL(tNow - tLast) / 1000.0;
tLast:= tNow;
IF rDt > 0.1 THEN		// breakpoint / stop of the simulator
	rDt:= 0.1;
END_IF
IF aAct[0].xActive THEN
	twin_rTankLevel:= twin_rTankLevel + twin_rTankInflow * rDt;
END_IF
iNozOpen:= 0;
FOR k:= 1 TO 32 DO
	IF machine.io.out.Nozzle[k] THEN
		iNozOpen:= iNozOpen + 1;
	END_IF
END_FOR
xOutlet:= machine.io.out.F_TankDrainValve OR aAct[5].xActive;
xManifold:= aAct[6].xActive OR aAct[7].xActive OR aAct[8].xActive OR aAct[9].xActive;
IF xOutlet THEN
	IF xManifold THEN
		twin_rTankLevel:= twin_rTankLevel - twin_rTankOutflow * rDt;
	END_IF
	IF iNozOpen > 0 AND twin_rTankCapacity > 0.0 THEN	// pulses * 0.1 g -> kg -> % of the tank capacity
		twin_rTankLevel:= twin_rTankLevel - INT_TO_REAL(iNozOpen) * twin_rFlowRate * rDt * 0.0001 / twin_rTankCapacity * 100.0;
	END_IF
END_IF
twin_rTankLevel:= LIMIT(0.0, twin_rTankLevel, 100.0);

// inputs read in InOut (TM3 modules)
IF twin_xSimInputs THEN
	machine.io.in.VolumeMeasureBuffertank:= REAL_TO_INT(twin_rTankLevel / 100.0 * 32767.0);	// LIQ_LEVEL_SENS: raw/32767*100 %
	// tank pressure, for now fixed: setpoint while the pressure control (machine.tankPressure) is active
	IF machine.tankPressure.state.xStart THEN
		twin_rTankPressure:= LIMIT(0.0, machine.tankPressure.param.rSetPressure, 10.0);
	ELSE
		twin_rTankPressure:= 0.0;
	END_IF
	machine.io.in.PressureMeasureBuffertank:= REAL_TO_INT(twin_rTankPressure / 10.0 * 32767.0);	// MB_StateTank: raw/32767*1000, /100 -> bar
	machine.io.in.KeyResetES12:= twin_xKeyReset;
	machine.io.in.KeyResetES13:= twin_xKeyReset;
	machine.io.in.KeyResetES14:= twin_xKeyReset;
	machine.io.in.KeyUnlockCoverES12:= twin_xKeyUnlock;
	machine.io.in.KeyUnlockCoverES13:= twin_xKeyUnlock;
	machine.io.in.KeyUnlockCoverES14:= twin_xKeyUnlock;
	machine.io.in.MainValveConfirm1:= aAct[16].xIdle;	// confirm = valve de-energised (FALSE while fillerRDY)
	machine.io.in.MainValveConfirm2:= aAct[16].xIdle;	// confirm = valve de-energised (FALSE while fillerRDY)
	machine.io.in.MainValveAirPressureSensor:= aAct[16].xActive;
	machine.io.in.NozzleBreakFL1AirPressure:= aAct[16].xActive;
	machine.io.in.NozzleBreakFL2AirPressure:= aAct[16].xActive;
	machine.io.in.Tank1ValveConfirm1:= aAct[17].xIdle;	// confirm = valve de-energised (FALSE while fillerRDY)
	machine.io.in.Tank1ValveConfirm2:= aAct[17].xIdle;	// confirm = valve de-energised (FALSE while fillerRDY)
	machine.io.in.TankFL1AirPressure:= aAct[17].xActive;
	machine.io.in.Tank2ValveConfirm1:= aAct[18].xIdle;	// confirm = valve de-energised (FALSE while fillerRDY)
	machine.io.in.Tank2ValveConfirm2:= aAct[18].xIdle;	// confirm = valve de-energised (FALSE while fillerRDY)
	machine.io.in.TankFL2AirPressure:= aAct[18].xActive;
END_IF
