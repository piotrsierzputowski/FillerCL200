__METADATA__
{
  "v3Meta": {
    "objectGuid": "0522bceb-c8a8-4a60-aa92-428243316a0e",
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
PROGRAM worker_CPX_diagnosis
VAR
	IP_Address		: TCP_ADDR;
	IP_Add			: ARRAY [0..3] OF BYTE;
	xTestCPX		: BOOL := TRUE;
END_VAR
__IMPLEMENTATION__
//IF FL_Out1 <> 0 OR FL_Out2 <> 0 OR FL_Out3 <> 0 OR FL_Out4 <> 0 OR FL_Out5 <> 0 OR FL_Out6 <> 0 OR FL_Out7 <> 0 OR FL_Out8 <> 0 THEN
//	xTestCPX:=TRUE;
//ELSE
//	xTestCPX:=FALSE;
//END_IF

IP_Add:=CPX_AP_I_EP_RemoteAdapter.IpAddress;
IP_Address.A:=IP_Add[0];
IP_Address.B:=IP_Add[1];
IP_Address.C:=IP_Add[2];
IP_Address.D:=IP_Add[3];
IP_Address.port:=502;

machine.CPX_1.drive(
	i_xEnable := machine.safetyStatus.fillerRDY,//machine.safetyStatus.capperRDY OR xTestCPX,
	i_IPAddress := IP_Address,
	i_pDiagData := ADR(CPX_DiagnosticData),
	q_stState => ,
	q_uiNumberOfActiveErrors => ,
	q_uiNumberOfActiveModules => ,
	q_sErrorString => 
	);
	
IF machine.CPX_1.drive.q_stState.error THEN
	xMBErr_FestoCPX:=TRUE;
	machine.CPX_1.drive.clrError();
END_IF
(* ###################################################################### *)
IP_Add:=FL_CPX_1_RemoteAdapter.IpAddress;
IP_Address.A:=IP_Add[0];
IP_Address.B:=IP_Add[1];
IP_Address.C:=IP_Add[2];
IP_Address.D:=IP_Add[3];
IP_Address.port:=502;

machine.CPX_1_1.drive(
	i_xEnable := machine.safetyStatus.fillerRDY,//machine.safetyStatus.capperRDY OR xTestCPX,
	i_IPAddress := IP_Address,
	i_pDiagData := ADR(CPX_DiagnosticData_1_1),
	q_stState => ,
	q_uiNumberOfActiveErrors => ,
	q_uiNumberOfActiveModules => ,
	q_sErrorString => 
	);
IF machine.CPX_1_1.drive.q_stState.error THEN
	xMBErr_FestoCPX_Burkert1:=TRUE;
	machine.CPX_1_1.drive.clrError();
END_IF
(* ###################################################################### *)

IP_Add:=FL_CPX_2_RemoteAdapter.IpAddress;
IP_Address.A:=IP_Add[0];
IP_Address.B:=IP_Add[1];
IP_Address.C:=IP_Add[2];
IP_Address.D:=IP_Add[3];
IP_Address.port:=502;

machine.CPX_1_2.drive(
	i_xEnable := machine.safetyStatus.fillerRDY,//machine.safetyStatus.capperRDY OR xTestCPX,
	i_IPAddress := IP_Address,
	i_pDiagData := ADR(CPX_DiagnosticData_1_2),
	q_stState => ,
	q_uiNumberOfActiveErrors => ,
	q_uiNumberOfActiveModules => ,
	q_sErrorString => 
	);

IF machine.CPX_1_2.drive.q_stState.error THEN
	xMBErr_FestoCPX_Burkert2:=TRUE;
	machine.CPX_1_2.drive.clrError();
END_IF
(* ###################################################################### *)
