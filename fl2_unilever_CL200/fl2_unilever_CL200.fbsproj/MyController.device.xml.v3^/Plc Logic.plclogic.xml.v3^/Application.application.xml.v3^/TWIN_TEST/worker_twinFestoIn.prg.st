__METADATA__
{
  "v3Meta": {
    "objectGuid": "c7178786-3a16-4af3-8205-c7b71f4afae8",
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
machine.io.in.A_V1_MainInletValveOpen:= (twin_dwFbActive AND DWORD#16#1) <> 0;	// A_V1_MainInletValve
machine.io.in.A_V1_MainInletValveClose:= (twin_dwFbIdle AND DWORD#16#1) <> 0;	// A_V1_MainInletValve
machine.io.in.D_V6_InletDrainValveOpen:= (twin_dwFbActive AND DWORD#16#2) <> 0;	// D_V6_InletDrainValve
machine.io.in.D_V6_InletDrainValveClose:= (twin_dwFbIdle AND DWORD#16#2) <> 0;	// D_V6_InletDrainValve
machine.io.in.T_V2_CIP_ValveOpen:= (twin_dwFbActive AND DWORD#16#4) <> 0;	// T_V2_CIP_Valve
machine.io.in.T_V2_CIP_ValveClose:= (twin_dwFbIdle AND DWORD#16#4) <> 0;	// T_V2_CIP_Valve
machine.io.in.Y_V31_Rinse_ValveOpen:= (twin_dwFbActive AND DWORD#16#8) <> 0;	// Y_V31_RinsingValve
machine.io.in.Y_V31_Rinse_ValveClose:= (twin_dwFbIdle AND DWORD#16#8) <> 0;	// Y_V31_RinsingValve
machine.io.in.Z_V32_Rinse_ValveOpen:= (twin_dwFbActive AND DWORD#16#10) <> 0;	// Z_V32_RinsingValve
machine.io.in.Z_V32_Rinse_ValveClose:= (twin_dwFbIdle AND DWORD#16#10) <> 0;	// Z_V32_RinsingValve
machine.io.in.N_V25_ManifoldValveOpen:= (twin_dwFbActive AND DWORD#16#20) <> 0;	// N_V25_ManifoldValve
machine.io.in.N_V25_ManifoldValveClose:= (twin_dwFbIdle AND DWORD#16#20) <> 0;	// N_V25_ManifoldValve
machine.io.in.O_V26_Manifold_1_8_DrainValveOpen:= (twin_dwFbActive AND DWORD#16#40) <> 0;	// O_V26_Manifold_1_8_DrainValve
machine.io.in.O_V26_Manifold_1_8_DrainValveClose:= (twin_dwFbIdle AND DWORD#16#40) <> 0;	// O_V26_Manifold_1_8_DrainValve
machine.io.in.P_V27_Manifold_9_16_DrainValveOpen:= (twin_dwFbActive AND DWORD#16#80) <> 0;	// P_V27_Manifold_9_16_DrainValve
machine.io.in.P_V27_Manifold_9_16_DrainValveClose:= (twin_dwFbIdle AND DWORD#16#80) <> 0;	// P_V27_Manifold_9_16_DrainValve
machine.io.in.R_V28_Manifold_17_24_DrainValveOpen:= (twin_dwFbActive AND DWORD#16#100) <> 0;	// R_V28_Manifold_17_24_DrainValve
machine.io.in.R_V28_Manifold_17_24_DrainValveClose:= (twin_dwFbIdle AND DWORD#16#100) <> 0;	// R_V28_Manifold_17_24_DrainValve
machine.io.in.S_V29_Manifold_25_32_DrainValveOpen:= (twin_dwFbActive AND DWORD#16#200) <> 0;	// S_V29_Manifold_25_32_DrainValve
machine.io.in.S_V29_Manifold_25_32_DrainValveClose:= (twin_dwFbIdle AND DWORD#16#200) <> 0;	// S_V29_Manifold_25_32_DrainValve
machine.io.in.J1_V10_CollectorDrainValveOpen:= (twin_dwFbActive AND DWORD#16#400) <> 0;	// J1_V10_CollectorDrainValve
machine.io.in.J1_V10_CollectorDrainValveClose:= (twin_dwFbIdle AND DWORD#16#400) <> 0;	// J1_V10_CollectorDrainValve
machine.io.in.J2_V11_CollectorDrainValveOpen:= (twin_dwFbActive AND DWORD#16#800) <> 0;	// J2_V11_CollectorDrainValve
machine.io.in.J2_V11_CollectorDrainValveClose:= (twin_dwFbIdle AND DWORD#16#800) <> 0;	// J2_V11_CollectorDrainValve
worker_twinStation.stFesto ();		// centring device and tray
// valves without position sensors (as in worker_festo_in)
machine.io.in.F_V4_TankDrainValveClose:= TRUE;
machine.io.in.F_V4_TankDrainValveOpen:= TRUE;
// nozzles present on the beam
FOR i:= 1 TO 32 DO
	machine.io.in.NozzlePresent[i]:= TRUE;
END_FOR
machine.io.in.NozzleBarrier:= TRUE;
machine.io.in.NozzleBarrierAll:= (machine.io.in.NozzleBarrier1 AND machine.io.in.NozzleBarrier2 AND machine.io.in.NozzleBarrier3 AND machine.io.in.NozzleBarrier4) OR (NOT machine.config.nozzleBarrierEn);
