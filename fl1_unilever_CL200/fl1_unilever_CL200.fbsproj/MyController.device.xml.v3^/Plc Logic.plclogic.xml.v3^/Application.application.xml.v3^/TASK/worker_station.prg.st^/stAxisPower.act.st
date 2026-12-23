__METADATA__
{
  "v3Meta": {
    "objectGuid": "308ddccc-0187-44ec-8cb8-a2a5122d8abc",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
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
xAxesPowered:= rotatorMachine.axis_R1_PwrON.state.done AND rotatorMachine.axis_R2_PwrON.state.done AND rotatorMachine.axis_R3_PwrON.state.done AND rotatorMachine.axis_R4_PwrON.state.done;

xAxesError:= (Rotator1_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) OR 
	(Rotator2_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) OR 
	(Rotator3_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop) OR 
	(Rotator4_Axis.Axis.etAxisState = DAL.MOIN.ET_AxisState.ErrorStop);
