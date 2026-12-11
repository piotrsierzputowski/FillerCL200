__METADATA__
{
  "v3Meta": {
    "objectGuid": "f69b0afb-9a17-4d2a-a20d-27f47bb74d12",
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
PROGRAM worker_printf
VAR
	xTestSend		: BOOL;
	R_TRIG_FILLER	: R_TRIG;
	idx				: INT;
	
	strTemp			: STRING;
	
	xTestSend1		: BOOL;
	
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
//machine.printf_flData.param.hostIP:= '172.16.111.240';
machine.printf_flData.param.hostIP:= '172.29.48.251';
machine.printf_flData.param.hostPort:= 2000;
machine.printf_flData.param.timoutConnect:= 5.0;



machine.printf_flData.drive(
	enable:= TRUE, 
	param:= machine.printf_flData.param, 
	nozzleDosing:= fillerMachine.nozzleDosing,
	state=> machine.printf_flData.state);

(* ############################################################################################################## *)
R_TRIG_FILLER(CLK:= fillerMachine.fillerModule.state.done, Q=> );

IF R_TRIG_FILLER.Q OR xTestSend THEN
	//machine.printf_flData.drive.send('Test');
	machine.printf_flData.drive.sendStatistics ();
	xTestSend:= FALSE;
END_IF


IF xTestSend1 THEN
	machine.printf_flData.drive.send('Test');
	//machine.printf_flData.drive.sendStatistics ();
	xTestSend1:= FALSE;
END_IF

(* ############################################################################################################## *)




(* ############################################################################################################## *)
