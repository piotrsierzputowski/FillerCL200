__METADATA__
{
  "v3Meta": {
    "objectGuid": "4f2f143b-44e3-487c-8303-f93a97110e04",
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
PROGRAM worker_flow_mfill
(*
	Purpose     : Evaluates filler infeed queue, outfeed overflow and external device running signals with on/off delay filters.
	Called from : worker_drives
*)
VAR
	xQueCondition: BOOL;
	g_b_InA_CARTONER_RUN: BOOL;
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* Package queue *)
(* ############################################################################################################## *)
xMB_Queue:= g_b_Flag_COLL_MFILL;
(* ########################################################################################## *)
xQueCondition:= machine.io.in.InputPaxSensor AND machine.io.in.PaxSensor;

machine.fillerQue (
	sensor:= xQueCondition AND (machine.state.active OR machine.state.transparentMode), 
	rTimeOn:= (WORD_TO_REAL (wMB_QueueTime_MFILL_ON) / 10) * 2 , 
	rTimeOff:= 0.1, 
	out=> g_b_Flag_COLL_MFILL);
	
	
machine.fillerShortQue (
	sensor:= machine.io.in.InputPaxSensor AND (machine.state.active OR machine.state.transparentMode), 
	rTimeOn:= (WORD_TO_REAL (wMB_QueueTime_MFILL_ON) / 10) / 2, 
	rTimeOff:= (WORD_TO_REAL (wMB_QueueTime_MFILL_OFF) / 10) / 2, 
	out=> );
	
	
	
(* ############################################################################################################## *)
(* ############################################################################################################## *)	
(* Doser overflow *)
(* ############################################################################################################## *)
xMB_Ovr_Nal:= g_b_Flag_OVR_MFILL;
(* ########################################################################################## *)
machine.fillerOvr (
	sensor:= machine.io.in.OvrSensor, 
	rTimeOn:= WORD_TO_REAL(wMB_GapTime_MFILL_ON) / 10, 
	rTimeOff:= WORD_TO_REAL(wMB_GapTime_MFILL_OFF) / 10, 
	out=> g_b_Flag_OVR_MFILL);

	
(* ########################################################################################## *)	
(* ########################################################################################## *)
(* ################################################################################################################## *)
(* ################################################################################################################## *)
(* External device *)
(* ################################################################################################################## *)
xMB_CartonerWork:= g_b_Flag_EXT_DEVICE_WORK;
(* ################################################################################################################## *)

IF (NOT xMBPar_ExtDevice_Enable) THEN
	g_b_Flag_EXT_DEVICE_WORK:= TRUE;	
ELSE
	machine.fillerOutDevice (
		sensor:= g_b_InA_CARTONER_RUN, 
		rTimeOn:= 0.05, 
		rTimeOff:= 0.1, 
		out=> g_b_Flag_EXT_DEVICE_WORK);
END_IF



(* ################################################################################################################## *)
(* ################################################################################################################## *)

