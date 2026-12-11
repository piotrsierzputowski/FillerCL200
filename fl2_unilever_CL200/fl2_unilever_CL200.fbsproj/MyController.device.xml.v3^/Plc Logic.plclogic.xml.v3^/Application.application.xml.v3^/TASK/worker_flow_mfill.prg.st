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
VAR
	xQueCondition: BOOL;
	g_b_InA_KARTONIARKA_PRACA: BOOL;
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* Kolejka opakowan *)
(* ############################################################################################################## *)
xMB_Kolejka:= g_b_Zn_KOL_MFILL;
(* ########################################################################################## *)
//xQueCondition:= xIn_QueSensor AND machine.inputConveyor1.state.runing;
//xQueCondition:= xIn_QueSensor AND xIn_InputPaxSensor AND xIn_PaxSensor AND machine.inputConveyor1.state.runing;
xQueCondition:= xIn_InputPaxSensor AND xIn_PaxSensor;// AND machine.inputConveyor1.state.runing;

machine.fillerQue (
	sensor:= xQueCondition AND (machine.state.active OR machine.state.transparentMode), 
	rTimeOn:= (WORD_TO_REAL (wMB_Czas_kolejki_MFILL_ON) / 10) * 2 , 
	//rTimeOff:= WORD_TO_REAL (wMB_Czas_kolejki_MFILL_OFF) / 10,
	rTimeOff:= 0.1, 
	//rTimeOn:= 3.0, 
	//rTimeOff:= 0.5, 
	out=> g_b_Zn_KOL_MFILL);
	
	
machine.fillerShortQue (
	sensor:= xIn_InputPaxSensor AND (machine.state.active OR machine.state.transparentMode), 
	rTimeOn:= (WORD_TO_REAL (wMB_Czas_kolejki_MFILL_ON) / 10) / 2, 
	rTimeOff:= (WORD_TO_REAL (wMB_Czas_kolejki_MFILL_OFF) / 10) / 2, 
	out=> );
	
	
	
(* ############################################################################################################## *)
(* ############################################################################################################## *)	
(* Przepelnienie dozownika *)
(* ############################################################################################################## *)
xMB_Ovr_Nal:= g_b_Zn_OVR_MFILL;
(* ########################################################################################## *)
machine.fillerOvr (
	sensor:= xIn_OvrSensor, 
	rTimeOn:= WORD_TO_REAL(wMB_Czas_przep_MFILL_ON) / 10, 
	rTimeOff:= WORD_TO_REAL(wMB_Czas_przep_MFILL_OFF) / 10, 
	out=> g_b_Zn_OVR_MFILL);

	
(* ########################################################################################## *)	
(* ########################################################################################## *)
(* ################################################################################################################## *)
(* ################################################################################################################## *)
(* Urzadzenie zewnetrzne *)
(* ################################################################################################################## *)
xMB_KartoniarkaWork:= g_b_Zn_EXT_DEVICE_WORK;
(* ################################################################################################################## *)

IF (NOT xMBPar_ExtDevice_Enable) THEN
	g_b_Zn_EXT_DEVICE_WORK:= TRUE;	
ELSE
	machine.fillerOutDevice (
		sensor:= g_b_InA_KARTONIARKA_PRACA, 
		rTimeOn:= 0.05, 
		rTimeOff:= 0.1, 
		out=> g_b_Zn_EXT_DEVICE_WORK);
END_IF



(* ################################################################################################################## *)
(* ################################################################################################################## *)

