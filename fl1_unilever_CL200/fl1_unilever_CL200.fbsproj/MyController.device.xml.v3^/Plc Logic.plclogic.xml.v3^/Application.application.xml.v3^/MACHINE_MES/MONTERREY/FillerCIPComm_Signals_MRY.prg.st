__METADATA__
{
  "v3Meta": {
    "objectGuid": "d6347a98-979a-446c-91b0-3f2d194458af",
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
PROGRAM FillerCIPComm_Signals_MRY
VAR

	distep_Monterey_cip		: DINT;
	rRemainingTimeAtStart	: DINT;
	xSetRemainingTimeAtStart	:BOOL;
	xCIPdraining				: BOOL;

	
    ZeroTTDetected      : BOOL := FALSE; // pamięta, czy pojawiło się zero
    ZeroTTTimer         : TON;           // timer odmierzający 250ms

    ZeroCTDetected      : BOOL := FALSE; // pamięta, czy pojawiło się zero
    ZeroCTTimer         : TON;           // timer odmierzający 250ms
	
	 bypass_limit : DINT;
    tank_limit   : DINT;


END_VAR
__IMPLEMENTATION__

IF machine.packML_u2.state.workMode.auto THEN
	CIP_FLL_1_TO_TKR.FM_MODE := 1;
ELSIF machine.packML_u2.state.workMode.cleaning THEN
	CIP_FLL_1_TO_TKR.FM_MODE := 2;
ELSIF machine.packML_u2.state.workMode.venting THEN
	CIP_FLL_1_TO_TKR.FM_MODE := 3;
ELSE
	CIP_FLL_1_TO_TKR.FM_MODE := 0;
END_IF
CIP_FLL_1_TO_TKR.FM_FILLER_OBJECT := 2;


//filtrowanie countdown timerów które otrzymuje z CIP bo czasem pojawiało się zero na 100-200 ms
IF CIP_TKR_TO_FLL_1.RT_TOTAL_TIME = 0 THEN
    IF NOT ZeroTTDetected THEN
        ZeroTTDetected := TRUE;
        ZeroTTTimer(IN := TRUE, PT := T#250MS);
    ELSE
        ZeroTTTimer(IN := TRUE, PT := T#250MS);
    END_IF;
ELSE
    ZeroTTDetected := FALSE;
    ZeroTTTimer(IN := FALSE, PT := T#250MS);
    CIP_Inputs.CIP_total_time := CIP_TKR_TO_FLL_1.RT_TOTAL_TIME;
END_IF;

// Jeśli zero utrzymuje się dłużej niż 250ms — można przypisać
IF ZeroTTDetected AND ZeroTTTimer.Q THEN
    CIP_Inputs.CIP_total_time := CIP_TKR_TO_FLL_1.RT_TOTAL_TIME;;
END_IF;
/////////////////////////////////////////////////////////////////////
IF CIP_TKR_TO_FLL_1.RT_CURRENT_TIME = 0 THEN
    IF NOT ZeroCTDetected THEN
        ZeroCTDetected := TRUE;
        ZeroCTTimer(IN := TRUE, PT := T#250MS);
    ELSE
        ZeroCTTimer(IN := TRUE, PT := T#250MS);
    END_IF;
ELSE
    ZeroCTDetected := FALSE;
    ZeroCTTimer(IN := FALSE, PT := T#250MS);
    CIP_Inputs.CIP_remaining_time_stage:=CIP_TKR_TO_FLL_1.RT_CURRENT_TIME;
END_IF;

// Jeśli zero utrzymuje się dłużej niż 250ms — można przypisać
IF ZeroCTDetected AND ZeroCTTimer.Q THEN
    CIP_Inputs.CIP_remaining_time_stage:=CIP_TKR_TO_FLL_1.RT_CURRENT_TIME;
END_IF;
(* ################ CIP SIGNALS ################### *)
 CIP_FLL_1_TO_TKR.FM_BLOWING_ACTIVE:=machine.nozzlesBlowing.state.running;
 CIP_FLL_1_TO_TKR.FM_RETURN_REQUEST:= CIP_Outputs.CIP_return_pump_cmd;
 CIP_FLL_1_TO_TKR.FM_SUPPLY_REQUEST:= CIP_Outputs.CIP_ready;
(* ################ CIP INPUTS ################### *)

FillerProcessCom.Command.CIPDestination := 2;

CIP_Inputs.CIP_Ready:=CIP_TKR_TO_FLL_1.RT_CIP_READY;

//CIP_Inputs.CIP_Purge_ready := CIP_TKR_TO_FLL_2.RT_READY_TO_PURGE;
CIP_Inputs.CIP_running:= CIP_TKR_TO_FLL_1.RT_CIP_RUNNING;
CIP_Inputs.CIP_Return_pump_running:=CIP_TKR_TO_FLL_1.RT_CIP_RETURN_PUMP_RUNNING;
CIP_Inputs.CIP_Route_ok:=CIP_TKR_TO_FLL_1.RT_ROUTE_OK;

//CIP_Inputs.CIP_total_time:=CIP_TKR_TO_FLL_2.RT_TOTAL_TIME;
//CIP_Inputs.CIP_remaining_time_stage:=CIP_TKR_TO_FLL_2.RT_CURRENT_TIME;
CIP_Inputs.CIP_State:=CIP_TKR_TO_FLL_1.RT_MODE;

CIP_Inputs.CIP_End:= (CIP_Inputs.CIP_remaining_time_stage<=0); 
CIP_Inputs.CIP_Purge_ready:= CIP_TKR_TO_FLL_1.RT_DRAIN_ROUTE_OPENED;


IF  (xMB_EmptyingTankAutoClean OR xMB_PressureTankAutoClean OR xMB_NozzlesAutoClean OR xMB_BlowingAutoClean OR 
	 xMB_AutoCleaning OR xMB_ConnectionTankAutoClean OR xMB_AutoVentingStart)  AND NOT CIP_TKR_TO_FLL_1.RT_CIP_RETURN_PUMP_RUNNING AND NOT xCIPdraining THEN
	 CIP_FLL_1_TO_TKR.FM_DRAIN_REQUEST:= CIP_Outputs.CIP_open_drain;
END_IF
IF (CIP_Inputs.CIP_remaining_time_stage<=0 AND CIP_Inputs.CIP_total_time>0) AND CIP_TKR_TO_FLL_1.FM_CIP_COMPLETION AND  NOT CIP_TKR_TO_FLL_1.RT_CIP_RETURN_PUMP_RUNNING THEN
	xCIPdraining:=TRUE;
	CIP_FLL_1_TO_TKR.FM_DRAIN_REQUEST:=TRUE;
ELSE
	xCIPdraining:=FALSE;
END_IF

//zapisanie początkowego stanu timera w celu podzielenia mycia na etapy
IF CIP_Inputs.CIP_remaining_time_stage<=0 OR CIP_TKR_TO_FLL_1.RT_STEP_FINISHED OR NOT CIP_TKR_TO_FLL_1.RT_CIP_RUNNING THEN
	xSetRemainingTimeAtStart:=FALSE;
END_IF
IF xMB_AutoCleaning AND CIP_TKR_TO_FLL_1.RT_ROUTE_OK AND (NOT xSetRemainingTimeAtStart) AND CIP_Inputs.CIP_remaining_time_stage>0 THEN
	rRemainingTimeAtStart:=CIP_Inputs.CIP_remaining_time_stage;
	xSetRemainingTimeAtStart:=TRUE;
END_IF

FillerProcessCom.Command.TimeRemainingInCIP:=CIP_Inputs.CIP_total_time;
FillerProcessCom.Command.CIPWash_Bypass:=30;//30% of total time - temporary set fixed value - to be changed or moved to HMI
FillerProcessCom.Command.CIPWash_Sprayballs:=40;//40% of total time - temporary set fixed value - to be changed or moved to HMI
// Wylicz progi czasowe (pozostały czas przy którym zmienia się etap)
bypass_limit := rRemainingTimeAtStart * (100 - FillerProcessCom.Command.CIPWash_Bypass) / 100;
tank_limit   := rRemainingTimeAtStart * (100 - (FillerProcessCom.Command.CIPWash_Bypass + FillerProcessCom.Command.CIPWash_Sprayballs)) / 100;

// Logika etapów: przechodzenie przy malejącym czasie
IF NOT CIP_Inputs.CIP_running THEN
    CIP_Inputs.CIP_BypassStage := FALSE;
    CIP_Inputs.CIP_TankStage := FALSE;
    CIP_Inputs.CIP_NozzlesStage := FALSE;

ELSIF CIP_Inputs.CIP_remaining_time_stage > bypass_limit THEN
    // Pierwszy etap: BYPASS
    CIP_Inputs.CIP_BypassStage := TRUE;
    CIP_Inputs.CIP_TankStage := FALSE;
    CIP_Inputs.CIP_NozzlesStage := FALSE;

ELSIF CIP_Inputs.CIP_remaining_time_stage > tank_limit THEN
    // Drugi etap: TANK
    CIP_Inputs.CIP_BypassStage := FALSE;
    CIP_Inputs.CIP_TankStage := TRUE;
    CIP_Inputs.CIP_NozzlesStage := FALSE;

ELSE
    // Trzeci etap: NOZZLES – trwa do końca czasu
    CIP_Inputs.CIP_BypassStage := FALSE;
    CIP_Inputs.CIP_TankStage := FALSE;
    CIP_Inputs.CIP_NozzlesStage := TRUE;
END_IF



(*
FillerProcessCom.Command.TimeRemainingInCIP:=CIP_Inputs.CIP_total_time;
FillerProcessCom.Command.CIPWash_Bypass:=30;//30% of total time - temporary set fixed value - to be changed or moved to HMI
FillerProcessCom.Command.CIPWash_Sprayballs:=40;//40% of total time - temporary set fixed value - to be changed or moved to HMI

IF CIP_Inputs.CIP_running AND CIP_Inputs.CIP_remaining_time_stage < rRemainingTimeAtStart*(FillerProcessCom.Command.CIPWash_Bypass)/100 THEN
	CIP_Inputs.CIP_BypassStage := FALSE;
	CIP_Inputs.CIP_TankStage := TRUE;
	CIP_Inputs.CIP_NozzlesStage := FALSE;
ELSIF CIP_Inputs.CIP_running AND CIP_Inputs.CIP_remaining_time_stage < rRemainingTimeAtStart*(FillerProcessCom.Command.CIPWash_Bypass+FillerProcessCom.Command.CIPWash_Sprayballs)/100 THEN
	CIP_Inputs.CIP_BypassStage := FALSE;
	CIP_Inputs.CIP_TankStage := FALSE;
	CIP_Inputs.CIP_NozzlesStage := TRUE;

ELSIF CIP_Inputs.CIP_running AND CIP_Inputs.CIP_remaining_time_stage < rRemainingTimeAtStart THEN
	CIP_Inputs.CIP_BypassStage := TRUE;
	CIP_Inputs.CIP_TankStage := FALSE;
	CIP_Inputs.CIP_NozzlesStage := FALSE;
ELSE
	CIP_Inputs.CIP_BypassStage := TRUE;
	CIP_Inputs.CIP_TankStage := FALSE;
	CIP_Inputs.CIP_NozzlesStage := FALSE;
END_IF
*)
(* ###################################################################################################################### *)
(* ################ CIP OUTPUTS ################### *)

//CIP_FLL_2_TO_TKR.FM_CIP_REQUEST:= CIP_Outputs.CIP_ready;
//CIP_FLL_2_TO_TKR.FM_PURGE_REQUEST:= CIP_Outputs.CIP_purge_request;
//CIP_FLL_2_TO_TKR.FM_DRAIN_IBC_WAY:=CIP_Outputs.CIP_purge_request; // No other option to purge - only drain/IBC

(*
CASE distep_Monterey_cip OF
	
	0:
		CIP_FLL_2_TO_TKR.FM_CIP_REQUEST:=FALSE;
		CIP_FLL_2_TO_TKR.FM_RETURN_REQUEST:=FALSE; 
		CIP_FLL_2_TO_TKR.FM_SUPPLY_REQUEST:=FALSE; 
		CIP_FLL_2_TO_TKR.FM_DRAIN_REQUEST :=FALSE;
		IF  xMB_AutoCleaning AND NOT CIP_FLL_2_TO_TKR.FM_CIP_REQUEST THEN
			
			distep_Monterey_cip := 10;
		END_IF
	
(* ############################################################################################################## *)
	10:

		CIP_FLL_2_TO_TKR.FM_CIP_REQUEST:=TRUE;

		IF CIP_TKR_TO_FLL_2.RT_ROUTE_OK AND CIP_TKR_TO_FLL_2.RT_CIP_READY THEN
			
			distep_Monterey_cip := 20;

		end_if
	


(* ############################################################################################################## *)
	20:
			
END_CASE
*)

