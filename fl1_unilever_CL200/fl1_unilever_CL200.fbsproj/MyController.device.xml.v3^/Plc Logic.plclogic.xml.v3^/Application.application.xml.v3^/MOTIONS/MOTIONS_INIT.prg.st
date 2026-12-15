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
(*
	Purpose     : Drive init and recovery sequence: configures and powers nozzle, centring and rotator axes; handles power loss, e-stop, drive errors.
	Called from : MOTIONS_MAIN
*)
VAR
	distep_DRV_Init 	: DINT:= 0;
	TON_WaitForComm		: TON;
	MC_PowerOn			: PLCO.MC_Power;
	MC_SetPosition		: PLCO.MC_SetPosition;
	xMotionsSeqStarted	: BOOL;
	TON_TestForAWR_OFF	: TON;
	TON_WaitForStopAWRPause	: TON;
	TON_WaitForDrvRestart	: TON;
	
	distep_DRV_RotInit 			: DINT:= 0;
	TON_WaitForRotComm			: TON;
	TON_TestForAWR_RotOFF		: TON;
	TON_WaitForDrvRotRestart	: TON;
	
END_VAR

__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################### *)
CASE distep_DRV_Init OF

(* ###################################################################### *)
0: // Reset comm timer, wait for delayed emergency OK, go to 10
xMotionsSeqStarted := TRUE;
TON_WaitForComm(IN:= FALSE, PT:= , Q=> , ET=> );
IF (NOT TON_WaitForComm.Q) AND machine.state.emergencyDelayed THEN
	distep_DRV_Init := 10;	
END_IF

(* ###################################################################### *)
10: // Set rotator/P1 axis types, init power-on of all drives, go to 20
Rotator1_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
Rotator2_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
Rotator3_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
Rotator4_Axis.Axis.SetAxisTypeModulo(i_lrPeriod := 3600.0); // unit: deg
P1_Axis.Axis.SetAxisTypeLinearWithLimits(i_lrNegativeDirectionLimit:= -10.0, i_lrPositiveDirectionLimit:= 9000.0);
machine.axis_N1_PwrON.drive.init();
machine.axis_P1_PwrON.drive.init();
rotatorMachine.axis_R1_PwrON.drive.init();
rotatorMachine.axis_R2_PwrON.drive.init();
rotatorMachine.axis_R3_PwrON.drive.init();
rotatorMachine.axis_R4_PwrON.drive.init();
xMB_InitDrives_Zx:= TRUE;
distep_DRV_Init := 20;

(* ###################################################################### *)
20: // Wait all drives powered on, go to 30; emergency lost -> 0
IF machine.axis_N1_PwrON.state.done AND machine.axis_P1_PwrON.state.done AND 
	rotatorMachine.axis_R1_PwrON.state.done AND rotatorMachine.axis_R2_PwrON.state.done AND 
		rotatorMachine.axis_R3_PwrON.state.done AND rotatorMachine.axis_R4_PwrON.state.done THEN
	distep_DRV_Init := 30;	 
ELSIF (NOT machine.state.emergencyDelayed) THEN
	distep_DRV_Init := 0;	
END_IF

(* ###################################################################### *)
30: // Clear drive init flag, go to monitoring step 500
xMB_InitDrives_Zx:= FALSE;
distep_DRV_Init := 500;

(* ###################################################################################### *)
(* ###################################################################################### *)
(* ###################################################################### *)
500: // Power check: power lost while active->1000, idle->2000, else 510
(* POWER CHECK *)
TON_TestForAWR_OFF(IN:= FALSE);
IF machine.state.active AND (NOT machine.io.in.PowerOn) THEN
	distep_DRV_Init := 1000;
ELSIF (NOT machine.state.active) AND (NOT machine.io.in.PowerOn) THEN
	distep_DRV_Init := 2000;
ELSE
	distep_DRV_Init := 510;
END_IF

(* ################################################# *)
510: // If any axis in ErrorStop go to 520, otherwise back to 500
(* Drive error check *)
IF machine.io.in.PowerOn AND (NOT machine.io.out.Reset_STO) THEN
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
520: // Set E-stop error if E-stop not OK while active, go to 530
IF machine.state.active AND (NOT machine.io.in.Estop_OK) THEN
	xMBErr_EMRG_STOP:= TRUE;	
END_IF
distep_DRV_Init := 530;

(* ################################################# *)
530: // Wait 100 ms, go to 540; power lost -> 2000
TON_TestForAWR_OFF(IN:= TRUE , PT:= T#100ms , Q=> , ET=> );
IF TON_TestForAWR_OFF.Q THEN
	TON_TestForAWR_OFF(IN:= FALSE);
	distep_DRV_Init := 540;
ELSIF (NOT machine.io.in.PowerOn) THEN
	distep_DRV_Init := 2000;
END_IF

(* ################################################# *)
540: // If power lost or STO reset active go to 1000, otherwise back to 500
IF (NOT machine.io.in.PowerOn) OR machine.io.out.Reset_STO THEN
	distep_DRV_Init := 1000;
ELSE
	distep_DRV_Init := 500;
END_IF


(* ###################################################################################### *)
(* ###################################################################################### *)
(* ################################################# *)
1000: // E-stop during operation: set E-stop error if active, go to 2000
(* Emergency stop during operation *)
IF (NOT machine.io.in.Estop_OK) THEN
	xMBErr_EMRG_STOP:= TRUE;
END_IF
distep_DRV_Init := 2000;

(* ###################################################################################### *)
(* ###################################################################################### *)
(* ################################################# *)
2000: // Run work error handling and clear init, go to 2010
(* Emergency stop in pause state *)
(* Power off in PAUSE state or drive error  *)
WORK_ERR ();
CLR_INIT ();
distep_DRV_Init := 2010;

(* ################################################# *)
2010: // Run first-reset machine initialisation, go to 2020
(* Machine initialisation - runs as after first power-on *)
WORK_RST_FIRST ();
distep_DRV_Init := 2020;

(* ################################################# *)
2020: // Wait 100 ms, then go to 2030
TON_WaitForStopAWRPause  (IN:= TRUE , PT:= T#100ms , Q=> , ET=> );
IF TON_WaitForStopAWRPause.Q THEN
	TON_WaitForStopAWRPause  (IN:= FALSE);
	distep_DRV_Init := 2030;
END_IF

(* ###################################################################### *)
2030: // Reset wait timer, go to 2040
TON_WaitForStopAWRPause  (IN:= FALSE);
IF (NOT TON_WaitForStopAWRPause.Q) THEN
	distep_DRV_Init := 2040;
END_IF

(* ###################################################################### *)
2040: // Wait for drive power ON and STO reset released, go to 2050
IF machine.io.in.PowerOn AND (NOT machine.io.out.Reset_STO) THEN
	distep_DRV_Init := 2050;
END_IF


(* ###################################################################### *)
2050: // Clear work state and run first reset, go to drive reset 4000
WORK_CLR();
WORK_RST_FIRST ();
distep_DRV_Init := 4000;


(* ###################################################################################### *)
(* ###################################################################################### *)
(* ###################################################################### *)
4000: // Clear drive reset request, wait reset FB idle, go to 4010
DRV_RESET.START_RST:= FALSE;
IF (NOT DRV_RESET.DONE) AND (NOT DRV_RESET.ERR)  THEN
	distep_DRV_Init := 4010;
END_IF

(* ###################################################################### *)
4010: // Request drive reset, go to 4020
DRV_RESET.START_RST:= TRUE;
distep_DRV_Init := 4020;

(* ################################################# *)
4020: // Wait drive reset done or error, then go to 4030
DRV_RESET.START_RST:= TRUE;
IF DRV_RESET.DONE  THEN
	DRV_RESET.START_RST:= FALSE;
	distep_DRV_Init := 4030;
ELSIF DRV_RESET.ERR  THEN
	DRV_RESET.START_RST:= FALSE;
	distep_DRV_Init := 4030;
END_IF

(* ################################################# *)
4030: // Clear drive reset request, go to 4300
DRV_RESET.START_RST:= FALSE;
distep_DRV_Init := 4300;

(* ###################################################################################### *)
(* ###################################################################################### *)
(* ###################################################################### *)
4300: // Pass-through to drive restart 5000
distep_DRV_Init := 5000;

(* ################################################# *)
5000: // Drive restart: init power-on of all axes, go to 5010
(* Drive restart *)
xMB_InitDrives_Zx:= TRUE;
machine.axis_N1_PwrON.drive.init();
machine.axis_P1_PwrON.drive.init();
rotatorMachine.axis_R1_PwrON.drive.init();
rotatorMachine.axis_R2_PwrON.drive.init();
rotatorMachine.axis_R3_PwrON.drive.init();
rotatorMachine.axis_R4_PwrON.drive.init();
distep_DRV_Init := 5010;

(* ###################################################################### *)
5010: // Reset restart wait timer, go to 5020
TON_WaitForDrvRestart  (IN:= FALSE , PT:= T#1S , Q=> , ET=> );
IF (NOT TON_WaitForDrvRestart.Q) THEN
	distep_DRV_Init := 5020;	
END_IF

(* ###################################################################### *)
5020: // Wait 2 s for drives restart, then go to 5030
TON_WaitForDrvRestart  (IN:= TRUE , PT:= T#2S , Q=> , ET=> );
IF TON_WaitForDrvRestart.Q THEN
	TON_WaitForDrvRestart  (IN:= FALSE , PT:= T#2s , Q=> , ET=> );
	distep_DRV_Init := 5030;
END_IF

(* ###################################################################### *)
5030: // Restart finished, return to 0
distep_DRV_Init := 0;




END_CASE
(* ###################################################################################################################### *)




(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
