__METADATA__
{
  "v3Meta": {
    "objectGuid": "cf853c5e-be72-4bd4-abd0-22101407e58f",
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
PROGRAM worker_rotatorCamera
(*
	Purpose     : Configures and runs the two Omron rotator cameras (IP, port, program) and re-initializes them on MC reset/clearing.
	Called from : POU_Medium
*)
VAR
	R_TRIG_Reseting	: R_TRIG;
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
R_TRIG_Reseting(CLK:= machine.MCpackMLState.resetting OR machine.MCpackMLState.clearing, Q=> );
IF R_TRIG_Reseting.Q THEN
	rotatorMachine.rotator1Cam.drive.init ();	
	rotatorMachine.rotator2Cam.drive.init ();	
END_IF


(* ############################################################################################################## *)
(* ############################################################################################################## *)
rotatorMachine.rotator1Cam.param.camType			:= CAM_TYPE._OMRON;
rotatorMachine.rotator1Cam.param.cameraIP			:= machine.lineConfig.rotator1Cam_IP; 
rotatorMachine.rotator1Cam.param.cameraPort			:= 2000;
	
rotatorMachine.rotator1Cam.param.actualProgram		:= WORD_TO_INT (wMB_RotatorCamProg);
rotatorMachine.rotator1Cam.param.timoutConnect		:= 10.0;
rotatorMachine.rotator1Cam.param.triggerPeriod		:= 0.2;

rotatorMachine.rotator1Cam.drive(
	enable:= TRUE, 
	param:= rotatorMachine.rotator1Cam.param, 
	state=> rotatorMachine.rotator1Cam.state);	

(* ############################################################################################################## *)
(* ############################################################################################################## *)
rotatorMachine.rotator2Cam.param.camType			:= CAM_TYPE._OMRON;
rotatorMachine.rotator2Cam.param.cameraIP			:= machine.lineConfig.rotator1Cam_IP; 
rotatorMachine.rotator2Cam.param.cameraPort			:= 2001;
	
rotatorMachine.rotator2Cam.param.actualProgram		:= WORD_TO_INT (wMB_RotatorCamProg);
rotatorMachine.rotator2Cam.param.timoutConnect		:= 10.0;
rotatorMachine.rotator2Cam.param.triggerPeriod		:= 0.2;

rotatorMachine.rotator2Cam.drive(
	enable:= TRUE, 
	param:= rotatorMachine.rotator2Cam.param, 
	state=> rotatorMachine.rotator2Cam.state);	


(* ############################################################################################################## *)
(* ############################################################################################################## *)
