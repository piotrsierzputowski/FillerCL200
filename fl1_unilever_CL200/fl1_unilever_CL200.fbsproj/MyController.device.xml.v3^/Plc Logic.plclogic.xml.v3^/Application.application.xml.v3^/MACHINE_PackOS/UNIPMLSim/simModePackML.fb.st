__METADATA__
{
  "v3Meta": {
    "objectGuid": "c49c4d88-d260-4aa4-b6cc-249ee412c7e5",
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
FUNCTION_BLOCK simModePackML
(*
	Purpose     : Simulates PackML execute/held/suspended states from interlocks and machine speed and copies pack tags to output.
	Called from : worker_PackOS
	Inputs      : Enable, StartCmd, OperatorConditions, ProductsDoneInOneCycle
	In/Out      : PackTagIn, PackTagOut
*)
VAR_INPUT
	Enable : BOOL; 					(* The function block is active as long as this input is set. *)
	StartCmd : BOOL;
	OperatorConditions : BOOL; 		(* Held conditions caused by operator as refil doors opened or stop pressed. State high if condition is fulfilled *)
	ProductsDoneInOneCycle : USINT; (* How much products are done in one machine cycle *)
END_VAR
VAR_IN_OUT
	PackTagIn 	: PML_PT_Type;
	PackTagOut 	: Local_PML_PT_Type;
END_VAR
VAR_OUTPUT
END_VAR
VAR
	CycleTimeoutTime : REAL; 		(* PackML state including process conditions *)
	HoldDelay : TON; 				(* Delay to switch held state *)
	HoldInterlockDelay : TON;		(* Hold delay for interlock switch *)			
	NewProcessTrigg : R_TRIG; 		(* Machine before ready trig, new product to execute arrived *)
	i : USINT;
	StateCurrent : DINT;
END_VAR
__IMPLEMENTATION__
IF Enable THEN		
	StateCurrent := PackTagIn.Status.StateCurrent;		
	IF PackTagIn.Status.StateCurrent = mpPACKML_STATE_EXECUTE OR PackTagIn.Status.StateCurrent = mpPACKML_STATE_HELD THEN
		
		//Calulate hold delay.
		CycleTimeoutTime := PackTagIn.Status.MachSpeed;
		CycleTimeoutTime := (CycleTimeoutTime / 60) * 5000 * ProductsDoneInOneCycle;// MachSpeed / min * 5 *1000 - conversion from ms to sec				
		HoldDelay(PT := REAL_TO_TIME(CycleTimeoutTime));
		HoldInterlockDelay(PT := REAL_TO_TIME(CycleTimeoutTime));		
		
		//Check hold conditions.
		NewProcessTrigg(CLK := StartCmd);
		IF (NOT OperatorConditions OR CheckTable(Table := PackTagIn.Status.MaterialInterlock)) AND NOT NewProcessTrigg.Q THEN
			HoldDelay.IN := TRUE;
			HoldInterlockDelay.IN := TRUE;
		ELSE
			HoldDelay.IN := FALSE;
			HoldInterlockDelay.IN := FALSE;
		END_IF
	
		//Suspend.
		IF  PackTagIn.Status.EquipmentInterlock.Blocked OR PackTagIn.Status.EquipmentInterlock.Starved THEN 
			StateCurrent	:= mpPACKML_STATE_SUSPENDED;
			HoldDelay.IN := FALSE;
		END_IF
		
		//Hold if not suspend. 
		IF HoldDelay.Q THEN
			StateCurrent := mpPACKML_STATE_HELD;
		END_IF;
		
		//Restore hold.
		IF NOT PackTagIn.Status.EquipmentInterlock.Blocked AND NOT PackTagIn.Status.EquipmentInterlock.Starved AND NOT HoldDelay.Q THEN
			StateCurrent := mpPACKML_STATE_EXECUTE;
		END_IF	
		
		//Material interlocked active with HELD state.
		IF PackTagIn.Status.MaterialInterlocked AND HoldInterlockDelay.Q THEN
			PackTagOut.Status.MaterialInterlocked := TRUE;	
		ELSE
			PackTagOut.Status.MaterialInterlocked := FALSE;							
		END_IF
	ELSE
		PackTagOut.Status.MaterialInterlocked := FALSE;	
		HoldDelay.IN := FALSE;	
		HoldInterlockDelay.IN := TRUE;			
	END_IF
	
	PackTagOut.Status.UnitModeCurrent 		:=  PackTagIn.Status.UnitModeCurrent;		
	PackTagOut.Status.StateCurrent 			:= 	StateCurrent; 			
	PackTagOut.Status.MachSpeed 			:= 	PackTagIn.Status.MachSpeed; 			
	PackTagOut.Status.CurMachSpeed 			:= 	PackTagIn.Status.CurMachSpeed; 			
	PackTagOut.Status.MaterialInterlock 	:= 	PackTagIn.Status.MaterialInterlock; 	
	PackTagOut.Status.EquipmentInterlock 	:= 	PackTagIn.Status.EquipmentInterlock; 	
	PackTagOut.Status.RemoteInterface 		:= 	PackTagIn.Status.RemoteInterface; 		
	PackTagOut.Admin						:= 	PackTagIn.Admin;
END_IF
