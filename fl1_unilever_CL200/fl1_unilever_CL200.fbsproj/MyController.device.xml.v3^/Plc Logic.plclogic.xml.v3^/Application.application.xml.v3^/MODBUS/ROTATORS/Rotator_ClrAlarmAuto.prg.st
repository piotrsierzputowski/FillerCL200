__METADATA__
{
  "v3Meta": {
    "objectGuid": "280d0911-bdac-48c0-bfc4-641f9fa7850b",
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
PROGRAM Rotator_ClrAlarmAuto
VAR
	a_Z2: INT;
	a_MFill: INT;
	R_TRIG_ErrRst: R_TRIG;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
R_TRIG_ErrRst(CLK:= xIn_KeyReset, Q=> );

(* ###################################################################################################################### *)
IF R_TRIG_ErrRst.Q OR rotatorMachine.rotator_packML_u2.state.workState.clearing OR rotatorMachine.rotator_packML_u2.state.workState.resetting THEN
	wMBErrRot0:= wMBErrRot1 AND ( 2#0000_0000_0000_0001);
	wMBErrRot1:= wMBErrRot1 AND ( 2#0000_0000_0000_0000);
	ACT_CLR_ERR_ROT ();
END_IF;


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
