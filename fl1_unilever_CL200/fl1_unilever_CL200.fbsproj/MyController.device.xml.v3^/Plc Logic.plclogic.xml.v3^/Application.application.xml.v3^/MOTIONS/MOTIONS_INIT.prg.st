__METADATA__
{
  "v3Meta": {
    "objectGuid": "a6c956cc-c0fb-410c-8b95-45c302d73930",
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
PROGRAM MOTIONS_INIT
VAR
	distep_DRV_Init 	: DINT:= 0;
	TON_WaitForComm		: TON;
	MC_PowerOn			: PLCO.MC_Power;
	MC_SetPosition		: PLCO.MC_SetPosition;
	xMotionsSeqStarted	: BOOL;
	TON_TestForAWR_OFF	: TON;
	TON_WaitForStopAWRPauza	: TON;
	TON_WaitForDrvRestart	: TON;
	
	distep_DRV_RotInit 			: DINT:= 0;
	TON_WaitForRotComm			: TON;
	TON_TestForAWR_RotOFF		: TON;
	TON_WaitForStopAWRRotPauza	: TON;
	TON_WaitForDrvRotRestart	: TON;
	
END_VAR

__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################### *)
CASE distep_DRV_Init OF

(* ###################################################################### *)
0:
xMotionsSeqStarted := TRUE;
TON_WaitForComm(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForComm.Q) AND machine.state.emergencyDelayed THEN
	distep_DRV_Init := 10;	
END_IF

(* ###################################################################### *)
10:
Rotator1_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
Rotator2_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
Rotator3_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
Rotator4_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
P1_Axis.Axis.SetAxisTypeLinearWithLimits(i_lrNegativeDirectionLimit:= -10.0, i_lrPositiveDirectionLimit:= 9000.0);
(*
C1_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 4140.0); // unit: deg
PAXConv_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 15000.0); // unit: deg
Push_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
MB1_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
MB2_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
*)
machine.axis_N1_PwrON.drive.init();
machine.axis_P1_PwrON.drive.init();
machine.axis_C1_PwrON.drive.init();
rotatorMachine.axis_R1_PwrON.drive.init();
rotatorMachine.axis_R2_PwrON.drive.init();
rotatorMachine.axis_R3_PwrON.drive.init();
rotatorMachine.axis_R4_PwrON.drive.init();
xMB_InitDrives_Zx:= TRUE;
distep_DRV_Init := 20;

(* ###################################################################### *)
20:
IF machine.axis_N1_PwrON.state.done AND machine.axis_P1_PwrON.state.done AND 
	rotatorMachine.axis_R1_PwrON.state.done AND rotatorMachine.axis_R2_PwrON.state.done AND 
		rotatorMachine.axis_R3_PwrON.state.done AND rotatorMachine.axis_R4_PwrON.state.done THEN
	distep_DRV_Init := 30;	 
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_DRV_Init := 0;	
END_IF

(* ###################################################################### *)
30:
xMB_InitDrives_Zx:= FALSE;
distep_DRV_Init := 500;

(* ###################################################################################### *)
(* ###################################################################################### *)
(* ###################################################################### *)
500:
(* KONTROLA ZASILANIA *)
TON_TestForAWR_OFF(IN:= FALSE);
IF machine.state.active AND (NOT xIn_PowerON) THEN
	distep_DRV_Init := 1000;
ELSIF (NOT machine.state.active) AND (NOT xIn_PowerON) THEN
	distep_DRV_Init := 2000;
ELSE
	distep_DRV_Init := 510;
END_IF

(* ################################################# *)
510:
(* Sprawdzenie bledow napedow *)
IF xIn_PowerON AND (NOT xOut_Reset_STO) THEN
	IF (N1_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) OR
		(P1_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) OR
			(Rotator1_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) OR 
				(Rotator2_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) OR 
					(Rotator3_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) OR
						(Rotator4_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) THEN
		distep_DRV_Init := 520;
	ELSE
		distep_DRV_Init := 500;
	END_IF
ELSE
	distep_DRV_Init := 500;
END_IF


(* ################################################# *)
520:
IF machine.state.active AND (NOT xIn_Estop_OK) THEN
	xMBErr_EMRG_STOP:= TRUE;	
END_IF
distep_DRV_Init := 530;

(* ################################################# *)
530:
TON_TestForAWR_OFF(IN:= TRUE , PT:= T#100ms , Q=> , ET=> );
IF TON_TestForAWR_OFF.Q THEN
	TON_TestForAWR_OFF(IN:= FALSE);
	distep_DRV_Init := 540;
ELSIF (NOT xIn_PowerON) THEN
	distep_DRV_Init := 2000;
END_IF

(* ################################################# *)
540:
IF (NOT xIn_PowerON) OR xOut_Reset_STO THEN
	distep_DRV_Init := 1000;
ELSE
	distep_DRV_Init := 500;
END_IF


(* ###################################################################################### *)
(* ###################################################################################### *)
(* ################################################# *)
1000:
(* Zatrzymanie awaryjne w czasie pracy *)
IF (NOT xIn_Estop_OK) THEN
	xMBErr_EMRG_STOP:= TRUE;
ELSIF xIn_Estop_OK AND (NOT xIn_Guard_OK) THEN
	//xMBErr_DOOR1_Z1:= TRUE;
END_IF
distep_DRV_Init := 2000;

(* ###################################################################################### *)
(* ###################################################################################### *)
(* ################################################# *)
2000:
(* Zatrzymanie awaryjne w stanie pauza *)
(* Wylaczenie zasilania w stanie PAUZA lub  blad napedu  *)
WORK_ERR ();
CLR_INIT ();
distep_DRV_Init := 2010;

(* ################################################# *)
2010:
(* Inicjalizacja maszyny - praca jak po pierwszym wlaczeniu *)
WORK_RST_FIRST ();
distep_DRV_Init := 2020;

(* ################################################# *)
2020:
TON_WaitForStopAWRPauza  (IN:= TRUE , PT:= T#100ms , Q=> , ET=> );
IF TON_WaitForStopAWRPauza.Q THEN
	TON_WaitForStopAWRPauza  (IN:= FALSE);
	distep_DRV_Init := 2030;
END_IF

(* ###################################################################### *)
2030:
TON_WaitForStopAWRPauza  (IN:= FALSE);
IF (NOT TON_WaitForStopAWRPauza.Q) THEN
	distep_DRV_Init := 2040;
END_IF

(* ###################################################################### *)
2040:
IF xIn_PowerON AND (NOT xOut_Reset_STO) THEN
	distep_DRV_Init := 2050;
END_IF


(* ###################################################################### *)
2050:
WORK_CLR();
WORK_RST_FIRST ();
distep_DRV_Init := 4000;


(* ###################################################################################### *)
(* ###################################################################################### *)
(* ###################################################################### *)
4000:
DRV_RESET.START_RST:= FALSE;
IF (NOT DRV_RESET.DONE) AND (NOT DRV_RESET.ERR)  THEN
	distep_DRV_Init := 4010;
END_IF

(* ###################################################################### *)
4010:
DRV_RESET.START_RST:= TRUE;
distep_DRV_Init := 4020;

(* ################################################# *)
4020:
DRV_RESET.START_RST:= TRUE;
IF DRV_RESET.DONE  THEN
	DRV_RESET.START_RST:= FALSE;
	distep_DRV_Init := 4030;
ELSIF DRV_RESET.ERR  THEN
	DRV_RESET.START_RST:= FALSE;
	distep_DRV_Init := 4030;
END_IF

(* ################################################# *)
4030:
DRV_RESET.START_RST:= FALSE;
distep_DRV_Init := 4300;

(* ###################################################################################### *)
(* ###################################################################################### *)
(* ###################################################################### *)
4300:
distep_DRV_Init := 5000;

(* ################################################# *)
5000:
(* Restart napedow *)
xMB_InitDrives_Zx:= TRUE;
machine.axis_N1_PwrON.drive.init();
machine.axis_P1_PwrON.drive.init();
machine.axis_C1_PwrON.drive.init();
rotatorMachine.axis_R1_PwrON.drive.init();
rotatorMachine.axis_R2_PwrON.drive.init();
rotatorMachine.axis_R3_PwrON.drive.init();
rotatorMachine.axis_R4_PwrON.drive.init();
distep_DRV_Init := 5010;

(* ###################################################################### *)
5010:
TON_WaitForDrvRestart  (IN:= FALSE , PT:= T#1S , Q=> , ET=> );
IF (NOT TON_WaitForDrvRestart.Q) THEN
	distep_DRV_Init := 5020;	
END_IF

(* ###################################################################### *)
5020:
TON_WaitForDrvRestart  (IN:= TRUE , PT:= T#2S , Q=> , ET=> );
IF TON_WaitForDrvRestart.Q THEN
	TON_WaitForDrvRestart  (IN:= FALSE , PT:= T#2s , Q=> , ET=> );
	distep_DRV_Init := 5030;
END_IF

(* ###################################################################### *)
5030:
distep_DRV_Init := 0;




END_CASE
(* ###################################################################################################################### *)




(*
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################### *)
CASE distep_DRV_RotInit OF

(* ###################################################################### *)
0:
TON_WaitForRotComm(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForRotComm.Q) AND machine.safetyStatus.estopComplete AND machine.safetyStatus.multicarrierRDY THEN
	distep_DRV_RotInit := 10;	
END_IF

(* ###################################################################### *)
10:
Rotator1_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
Rotator2_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
Rotator3_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
Rotator4_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
machine.axis_R1_PwrON.drive.init();
machine.axis_R2_PwrON.drive.init();
machine.axis_R3_PwrON.drive.init();
machine.axis_R4_PwrON.drive.init();
distep_DRV_RotInit := 20;

(* ###################################################################### *)
20:
IF machine.axis_R1_PwrON.state.done AND machine.axis_R2_PwrON.state.done AND machine.axis_R3_PwrON.state.done AND machine.axis_R4_PwrON.state.done THEN
	distep_DRV_RotInit := 30;	 
ELSIF (NOT machine.safetyStatus.estopComplete) OR (NOT machine.safetyStatus.multicarrierRDY) THEN
	distep_DRV_RotInit := 0;	
END_IF

(* ###################################################################### *)
30:
//xMB_InitDrives_Zx:= FALSE;
distep_DRV_RotInit := 500;

(* ###################################################################################### *)
(* ###################################################################################### *)
(* ###################################################################### *)
500:
(* KONTROLA ZASILANIA *)
TON_TestForAWR_RotOFF(IN:= FALSE);
IF machine.rotator_packML_u2.state.workState.execute AND ((NOT machine.safetyStatus.estopComplete) OR (NOT machine.safetyStatus.multicarrierRDY)) THEN
	distep_DRV_RotInit := 1000;
ELSIF (NOT machine.rotator_packML_u2.state.workState.execute) AND ((NOT machine.safetyStatus.estopComplete) OR (NOT machine.safetyStatus.multicarrierRDY)) THEN
	distep_DRV_RotInit := 2000;
ELSE
	distep_DRV_RotInit := 510;
END_IF

(* ################################################# *)
510:
(* Sprawdzenie bledow napedow *)
IF machine.safetyStatus.estopComplete AND machine.safetyStatus.multicarrierRDY THEN
	IF (Rotator1_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) OR 
			(Rotator2_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) OR 
				(Rotator3_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) OR
					(Rotator4_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) THEN
		distep_DRV_RotInit := 520;
	ELSE
		distep_DRV_RotInit := 500;
	END_IF
ELSE
	distep_DRV_RotInit := 500;
END_IF


(* ################################################# *)
520:
IF machine.rotator_packML_u2.state.workState.execute AND (NOT machine.safetyStatus.estopComplete) THEN
	xMBErr_EMRG_STOP:= TRUE;	
END_IF
distep_DRV_RotInit := 530;

(* ################################################# *)
530:
TON_TestForAWR_RotOFF(IN:= TRUE , PT:= T#100MS , Q=> , ET=> );
IF TON_TestForAWR_RotOFF.Q THEN
	TON_TestForAWR_RotOFF(IN:= FALSE);
	distep_DRV_RotInit := 540;
ELSIF ((NOT machine.safetyStatus.estopComplete) OR (NOT machine.safetyStatus.multicarrierRDY)) THEN
	distep_DRV_RotInit := 2000;
END_IF

(* ################################################# *)
540:
IF ((NOT machine.safetyStatus.estopComplete) OR (NOT machine.safetyStatus.multicarrierRDY)) THEN
	distep_DRV_RotInit := 1000;
ELSE
	distep_DRV_RotInit := 500;
END_IF


(* ###################################################################################### *)
(* ###################################################################################### *)
(* ################################################# *)
1000:
(* Zatrzymanie awaryjne w czasie pracy *)
IF (NOT machine.safetyStatus.estopComplete) THEN
	xMBErr_EMRG_STOP:= TRUE;
ELSIF machine.safetyStatus.estopComplete AND  ((NOT machine.safetyStatus.estopComplete) OR (NOT machine.safetyStatus.multicarrierRDY)) THEN
	//xMBErr_DOOR1_Z1:= TRUE;
END_IF
distep_DRV_RotInit := 2000;

(* ###################################################################################### *)
(* ###################################################################################### *)
(* ################################################# *)
2000:
(* Zatrzymanie awaryjne w stanie pauza *)
(* Wylaczenie zasilania w stanie PAUZA lub  blad napedu  *)
//WORK_ERR ();
//CLR_INIT ();
distep_DRV_RotInit := 2010;

(* ################################################# *)
2010:
(* Inicjalizacja maszyny - praca jak po pierwszym wlaczeniu *)
//WORK_RST_FIRST ();
distep_DRV_RotInit := 2020;

(* ################################################# *)
2020:
TON_WaitForStopAWRRotPauza  (IN:= TRUE , PT:= T#100MS , Q=> , ET=> );
IF TON_WaitForStopAWRRotPauza.Q THEN
	TON_WaitForStopAWRRotPauza  (IN:= FALSE);
	distep_DRV_RotInit := 2030;
END_IF

(* ###################################################################### *)
2030:
TON_WaitForStopAWRRotPauza  (IN:= FALSE);
IF (NOT TON_WaitForStopAWRRotPauza.Q) THEN
	distep_DRV_RotInit := 2040;
END_IF

(* ###################################################################### *)
2040:
IF machine.safetyStatus.estopComplete AND machine.safetyStatus.multicarrierRDY THEN
	distep_DRV_RotInit := 2050;
END_IF


(* ###################################################################### *)
2050:
//WORK_CLR();
//WORK_RST_FIRST ();
distep_DRV_RotInit := 4000;


(* ###################################################################################### *)
(* ###################################################################################### *)
(* ###################################################################### *)
4000:
distep_DRV_RotInit := 4300;
(*DRV_RESET.START_RST:= FALSE;
IF (NOT DRV_RESET.DONE) AND (NOT DRV_RESET.ERR)  THEN
	distep_DRV_RotInit := 4010;
END_IF*)

(* ###################################################################### *)
4010:
DRV_RESET.START_RST:= TRUE;
distep_DRV_RotInit := 4020;

(* ################################################# *)
4020:
DRV_RESET.START_RST:= TRUE;
IF DRV_RESET.DONE  THEN
	DRV_RESET.START_RST:= FALSE;
	distep_DRV_RotInit := 4030;
ELSIF DRV_RESET.ERR  THEN
	DRV_RESET.START_RST:= FALSE;
	distep_DRV_RotInit := 4030;
END_IF

(* ################################################# *)
4030:
DRV_RESET.START_RST:= FALSE;
distep_DRV_RotInit := 4300;

(* ###################################################################################### *)
(* ###################################################################################### *)
(* ###################################################################### *)
4300:
distep_DRV_RotInit := 5000;

(* ################################################# *)
5000:
(* Restart napedow *)
//xMB_InitDrives_Zx:= TRUE;
//machine.axis_N1_PwrON.drive.init();
//machine.axis_P1_PwrON.drive.init();
//machine.axis_C1_PwrON.drive.init();
machine.axis_R1_PwrON.drive.init();
machine.axis_R2_PwrON.drive.init();
machine.axis_R3_PwrON.drive.init();
machine.axis_R4_PwrON.drive.init();
distep_DRV_RotInit := 5010;

(* ###################################################################### *)
5010:
TON_WaitForDrvRotRestart  (IN:= FALSE , PT:= T#1S , Q=> , ET=> );
IF (NOT TON_WaitForDrvRotRestart.Q) THEN
	distep_DRV_RotInit := 5020;	
END_IF

(* ###################################################################### *)
5020:
TON_WaitForDrvRotRestart  (IN:= TRUE , PT:= T#2S , Q=> , ET=> );
IF TON_WaitForDrvRotRestart.Q THEN
	TON_WaitForDrvRotRestart  (IN:= FALSE , PT:= T#2S , Q=> , ET=> );
	distep_DRV_RotInit := 5030;
END_IF

(* ###################################################################### *)
5030:
distep_DRV_RotInit := 0;


END_CASE
*)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
