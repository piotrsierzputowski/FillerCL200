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
//   10 J1_CollectorDrainValve
//   11 J2_CollectorDrainValve
//   12 H_SprayballValve
//   13 I_SprayballValve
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
END_VAR
__IMPLEMENTATION__
// simulated servo axes (DAL WorkingMode = Simulated): the DAL axes still need the Sercos master in phase 4, otherwise
// they stay in ErrorStop. SR_Main skips its own init (Init_Sercos3) and the phase-up is requested here instead.
g_xSercos3SimulatedMode:= twin_xSimAxes;
IF twin_xSimAxes THEN
	SercosMaster.SercosPhaseChanger.DesiredPhase:= S3M.ET_SercosPhase.Phase4;
END_IF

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
axCmd[10]:= machine.io.out.J1_CollectorDrainValve;	// 10 J1_CollectorDrainValve
axCmd[11]:= machine.io.out.J2_CollectorDrainValve;	// 11 J2_CollectorDrainValve
axCmd[12]:= machine.io.out.H_SprayballValve;	// 12 H_SprayballValve
axCmd[13]:= machine.io.out.I_SprayballValve;	// 13 I_SprayballValve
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

// inputs read in InOut (TM3 modules)
IF twin_xSimInputs THEN
	machine.io.in.KeyResetES12:= twin_xKeyReset;
	machine.io.in.KeyResetES13:= twin_xKeyReset;
	machine.io.in.KeyResetES14:= twin_xKeyReset;
	machine.io.in.KeyUnlockCoverES12:= twin_xKeyUnlock;
	machine.io.in.KeyUnlockCoverES13:= twin_xKeyUnlock;
	machine.io.in.KeyUnlockCoverES14:= twin_xKeyUnlock;
	machine.io.in.H_SprayballValveOpen:= aAct[12].xActive;
	machine.io.in.H_SprayballValveClose:= aAct[12].xIdle;
	machine.io.in.I_SprayballValveOpen:= aAct[13].xActive;
	machine.io.in.I_SprayballValveClose:= aAct[13].xIdle;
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
