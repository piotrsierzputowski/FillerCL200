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
CASE distep_CheckConnection OF
	
0:
IF (P1_Axis.SercosDiagnostics.ConnectionState =  S3M.ET_SlaveCommunicationState.NoCommunication) OR 
	( N1_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoCommunication) OR 
		(C1_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoCommunication) OR
		(Rotator1_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoCommunication) OR 
			(Rotator2_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoCommunication) OR 
				(Rotator3_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoCommunication) OR 
					(Rotator4_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoCommunication) THEN
	distep_CheckConnection:= 10;
ELSIF (P1_Axis.SercosDiagnostics.ConnectionState =  S3M.ET_SlaveCommunicationState.NoData) OR 	
	( N1_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoData) OR 
		(C1_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoData) OR
		(Rotator1_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoData) OR 
			(Rotator2_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoData) OR 
				(Rotator3_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoData) OR 
					(Rotator4_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoData) THEN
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
	enable:= machine.safetyStatus.estopComplete AND machine.safetyStatus.fillerRDY, 
	connectionState:= P1_Axis.SercosDiagnostics.ConnectionState, 
	param:= machine.axis_P1_PwrON.param, 
	ifAxisDevice:= P1_Axis, 
	state=> machine.axis_P1_PwrON.state);

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
machine.axis_N1_PwrON.drive(
	enable:= machine.safetyStatus.estopComplete AND machine.safetyStatus.fillerRDY, 
	connectionState:= N1_Axis.SercosDiagnostics.ConnectionState, 
	param:= machine.axis_N1_PwrON.param, 
	ifAxisDevice:= N1_Axis, 
	state=> machine.axis_N1_PwrON.state);

(* ###################################################################################################################### *)
machine.axis_C1_PwrON.drive(
	enable:= machine.safetyStatus.estopComplete AND machine.safetyStatus.fillerRDY, 
	connectionState:= C1_Axis.SercosDiagnostics.ConnectionState, 
	param:= machine.axis_C1_PwrON.param, 
	ifAxisDevice:= C1_Axis, 
	state=> machine.axis_C1_PwrON.state);
	
(* ###################################################################################################################### *)
rotatorMachine.axis_R1_PwrON.drive(
	enable:= machine.safetyStatus.estopComplete AND machine.safetyStatus.multicarrierRDY, 
	connectionState:= Rotator1_Axis.SercosDiagnostics.ConnectionState, 
	param:= rotatorMachine.axis_R1_PwrON.param, 
	ifAxisDevice:= Rotator1_Axis, 
	state=> rotatorMachine.axis_R1_PwrON.state);

(* ###################################################################################################################### *)
rotatorMachine.axis_R2_PwrON.drive(
	enable:= machine.safetyStatus.estopComplete AND machine.safetyStatus.multicarrierRDY, 
	connectionState:= Rotator2_Axis.SercosDiagnostics.ConnectionState, 
	param:= rotatorMachine.axis_R2_PwrON.param, 
	ifAxisDevice:= Rotator2_Axis, 
	state=> rotatorMachine.axis_R2_PwrON.state);
	
(* ###################################################################################################################### *)
rotatorMachine.axis_R3_PwrON.drive(
	enable:= machine.safetyStatus.estopComplete AND machine.safetyStatus.multicarrierRDY, 
	connectionState:= Rotator3_Axis.SercosDiagnostics.ConnectionState, 
	param:= rotatorMachine.axis_R3_PwrON.param, 
	ifAxisDevice:= Rotator3_Axis, 
	state=> rotatorMachine.axis_R3_PwrON.state);

(* ###################################################################################################################### *)
rotatorMachine.axis_R4_PwrON.drive(
	enable:= machine.safetyStatus.estopComplete AND machine.safetyStatus.multicarrierRDY, 
	connectionState:= Rotator4_Axis.SercosDiagnostics.ConnectionState, 
	param:= rotatorMachine.axis_R4_PwrON.param, 
	ifAxisDevice:= Rotator4_Axis, 
	state=> rotatorMachine.axis_R4_PwrON.state);
	
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
