__METADATA__
{
  "v3Meta": {
    "objectGuid": "d6f4aa7b-234f-41eb-88e8-708b25925905",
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
PROGRAM MOTIONS_PWR
(*
	Purpose     : Re-initializes the Sercos bus on lost axis communication and enables power for P1, N1 and the station axes when safety is OK.
	Called from : MOTIONS_MAIN
*)
VAR
	distep_CheckConnection 	: DINT:= 0;
	initSercos				: FB_Init_Sercos_PLC;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
initSercos(
	i_xInit:= , 
	Q=> , 
	q_xSercosPLC_OK=> , 
	q_etSercos_State=> , 
	xInitSercos3Error=> , 
	xInitSercos3Done=> );
(* ###################################################################################################################### *)
worker_station.stSercosCheck ();

CASE distep_CheckConnection OF
	
0:
IF (P1_Axis.SercosDiagnostics.ConnectionState =  S3M.ET_SlaveCommunicationState.NoCommunication) OR 
	( N1_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoCommunication) OR 
		worker_station.xSercosLost THEN
	distep_CheckConnection:= 10;
ELSIF (P1_Axis.SercosDiagnostics.ConnectionState =  S3M.ET_SlaveCommunicationState.NoData) OR 	
	( N1_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoData) THEN
	distep_CheckConnection:= 10;
END_IF

10:
initSercos.i_xInit:= TRUE;
distep_CheckConnection:= 20;

20:
IF initSercos.xInitSercos3Done THEN
	distep_CheckConnection:= 30;	
ELSIF initSercos.xInitSercos3Error THEN
	distep_CheckConnection:= 30;
END_IF

30:
initSercos.i_xInit:= FALSE;
distep_CheckConnection:= 0;

END_CASE

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.axis_P1_PwrON.drive(
	enable:= machine.state.emergencyDelayed AND machine.safetyStatus.estopComplete AND machine.safetyStatus.fillerRDY, 	// FIL-30a: 2 s delay after power on, off at once
	connectionState:= P1_Axis.SercosDiagnostics.ConnectionState, 
	param:= machine.axis_P1_PwrON.param, 
	ifAxisDevice:= P1_Axis, 
	state=> machine.axis_P1_PwrON.state);

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.axis_N1_PwrON.drive(
	enable:= machine.state.emergencyDelayed AND machine.safetyStatus.estopComplete AND machine.safetyStatus.fillerRDY, 	// FIL-30a: 2 s delay after power on, off at once
	connectionState:= N1_Axis.SercosDiagnostics.ConnectionState, 
	param:= machine.axis_N1_PwrON.param, 
	ifAxisDevice:= N1_Axis, 
	state=> machine.axis_N1_PwrON.state);

(* ###################################################################################################################### *)
worker_station.stAxisPower ();
	
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
