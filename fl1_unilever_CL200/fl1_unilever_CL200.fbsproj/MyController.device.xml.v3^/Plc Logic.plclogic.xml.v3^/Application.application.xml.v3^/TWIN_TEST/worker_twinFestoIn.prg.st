__METADATA__
{
  "v3Meta": {
    "objectGuid": "9d3aa408-617e-4c42-8af1-dd3bf6902d54",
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
// Digital twin: Festo CPX inputs from the simulated feedback (worker_twinInputs), called by worker_festo_in instead of
// the physical mapping while twin_xSimInputs = TRUE. Derived signals are computed as in worker_festo_in.
PROGRAM worker_twinFestoIn
VAR
	i	: INT;
END_VAR
__IMPLEMENTATION__
machine.io.in.A_MainInletValveOpen:= (twin_dwFbActive AND DWORD#16#1) <> 0;	// A_MainInletValve
machine.io.in.A_MainInletValveClose:= (twin_dwFbIdle AND DWORD#16#1) <> 0;	// A_MainInletValve
machine.io.in.D_InletDrainValveOpen:= (twin_dwFbActive AND DWORD#16#2) <> 0;	// D_InletDrainValve
machine.io.in.D_InletDrainValveClose:= (twin_dwFbIdle AND DWORD#16#2) <> 0;	// D_InletDrainValve
machine.io.in.T_CIP_ValveOpen:= (twin_dwFbActive AND DWORD#16#4) <> 0;	// T_CIP_Valve
machine.io.in.T_CIP_ValveClose:= (twin_dwFbIdle AND DWORD#16#4) <> 0;	// T_CIP_Valve
machine.io.in.Y_Rinse_ValveOpen:= (twin_dwFbActive AND DWORD#16#8) <> 0;	// Y_RinsingValve
machine.io.in.Y_Rinse_ValveClose:= (twin_dwFbIdle AND DWORD#16#8) <> 0;	// Y_RinsingValve
machine.io.in.Z_Rinse_ValveOpen:= (twin_dwFbActive AND DWORD#16#10) <> 0;	// Z_RinsingValve
machine.io.in.Z_Rinse_ValveClose:= (twin_dwFbIdle AND DWORD#16#10) <> 0;	// Z_RinsingValve
machine.io.in.N_ManifoldValveOpen:= (twin_dwFbActive AND DWORD#16#20) <> 0;	// N_ManifoldValve
machine.io.in.N_ManifoldValveClose:= (twin_dwFbIdle AND DWORD#16#20) <> 0;	// N_ManifoldValve
machine.io.in.O_Manifold_1_8_DrainValveOpen:= (twin_dwFbActive AND DWORD#16#40) <> 0;	// O_Manifold_1_8_DrainValve
machine.io.in.O_Manifold_1_8_DrainValveClose:= (twin_dwFbIdle AND DWORD#16#40) <> 0;	// O_Manifold_1_8_DrainValve
machine.io.in.P_Manifold_9_16_DrainValveOpen:= (twin_dwFbActive AND DWORD#16#80) <> 0;	// P_Manifold_9_16_DrainValve
machine.io.in.P_Manifold_9_16_DrainValveClose:= (twin_dwFbIdle AND DWORD#16#80) <> 0;	// P_Manifold_9_16_DrainValve
machine.io.in.R_Manifold_17_24_DrainValveOpen:= (twin_dwFbActive AND DWORD#16#100) <> 0;	// R_Manifold_17_24_DrainValve
machine.io.in.R_Manifold_17_24_DrainValveClose:= (twin_dwFbIdle AND DWORD#16#100) <> 0;	// R_Manifold_17_24_DrainValve
machine.io.in.S_Manifold_25_32_DrainValveOpen:= (twin_dwFbActive AND DWORD#16#200) <> 0;	// S_Manifold_25_32_DrainValve
machine.io.in.S_Manifold_25_32_DrainValveClose:= (twin_dwFbIdle AND DWORD#16#200) <> 0;	// S_Manifold_25_32_DrainValve
machine.io.in.J1_CollectorDrainValveOpen:= (twin_dwFbActive AND DWORD#16#400) <> 0;	// J1_CollectorDrainValve
machine.io.in.J1_CollectorDrainValveClose:= (twin_dwFbIdle AND DWORD#16#400) <> 0;	// J1_CollectorDrainValve
machine.io.in.J2_CollectorDrainValveOpen:= (twin_dwFbActive AND DWORD#16#800) <> 0;	// J2_CollectorDrainValve
machine.io.in.J2_CollectorDrainValveClose:= (twin_dwFbIdle AND DWORD#16#800) <> 0;	// J2_CollectorDrainValve
machine.io.in.CentrCloseSensor:= (twin_dwFbActive AND DWORD#16#4000) <> 0;	// CentringDevice
machine.io.in.CentrOpenSensor1:= (twin_dwFbIdle AND DWORD#16#4000) <> 0;	// CentringDevice
machine.io.in.CentrOpenSensor2:= (twin_dwFbIdle AND DWORD#16#4000) <> 0;	// CentringDevice
machine.io.in.CentrOpenSensor3:= (twin_dwFbIdle AND DWORD#16#4000) <> 0;	// CentringDevice
machine.io.in.TrayOpen1:= (twin_dwFbIdle AND DWORD#16#8000) <> 0;	// Tray
machine.io.in.TrayOpen2:= (twin_dwFbIdle AND DWORD#16#8000) <> 0;	// Tray
machine.io.in.TrayOpen3:= (twin_dwFbIdle AND DWORD#16#8000) <> 0;	// Tray
machine.io.in.TrayOpen4:= (twin_dwFbIdle AND DWORD#16#8000) <> 0;	// Tray
machine.io.in.TrayOpen5:= (twin_dwFbIdle AND DWORD#16#8000) <> 0;	// Tray
machine.io.in.TrayOpen6:= (twin_dwFbIdle AND DWORD#16#8000) <> 0;	// Tray
machine.io.in.CentrOpenSensor:= machine.io.in.CentrOpenSensor1 AND machine.io.in.CentrOpenSensor2 AND machine.io.in.CentrOpenSensor3;
IF machine.param.fl1_production THEN
	machine.io.in.TrayInSens:= (machine.io.in.TrayOpen1 AND machine.io.in.TrayOpen2 AND machine.io.in.TrayOpen3 AND machine.io.in.TrayOpen4 AND machine.io.in.TrayOpen5 AND machine.io.in.TrayOpen6) OR (NOT machine.config.trayCheckEn);
ELSE
	machine.io.in.TrayInSens:= TRUE;
END_IF
// valves without position sensors (as in worker_festo_in)
machine.io.in.F_TankDrainValveClose:= TRUE;
machine.io.in.F_TankDrainValveOpen:= TRUE;
machine.io.in.J_CleaningManifoldValveClose:= TRUE;
machine.io.in.J_CleaningManifoldValveOpen:= TRUE;
// nozzles present on the beam
FOR i:= 1 TO 32 DO
	machine.io.in.NozzlePresent[i]:= TRUE;
END_FOR
machine.io.in.NozzleBarrier:= TRUE;
machine.io.in.NozzleBarrierAll:= (machine.io.in.NozzleBarrier1 AND machine.io.in.NozzleBarrier2 AND machine.io.in.NozzleBarrier3 AND machine.io.in.NozzleBarrier4) OR (NOT machine.config.nozzleBarrierEn);
