__METADATA__
{
  "v3Meta": {
    "objectGuid": "656d3761-4eeb-4f83-8f2f-c6fe45c453cc",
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
PROGRAM ALR_CLR_AUTO
(*
	Purpose     : Clears all filler alarm flags and Modbus error words on HMI clear-error request or reset key edge.
	Called from : ALARMS
*)
VAR
	a_Z2: INT;
	a_MFill: INT;
	R_TRIG_ErrRst: R_TRIG;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
xMBStr_ClrErrZ2:= wMBStr_Production.8;
xMBStr_ClrErrMFill:= wMBStr_ClearErrZx.11;

(* ###################################################################################################################### *)
R_TRIG_ErrRst(CLK:= machine.io.in.KeyReset, Q=> );


(* ###################################################################################################################### *)
IF xMBStr_ClrErrZ2 OR xMBStr_ClrErrMFill OR R_TRIG_ErrRst.Q THEN
	xMBStr_ClrErrZ2:= FALSE;
	xMBStr_ClrErrMFill:= FALSE;
	a_Z2:= a_Z2+1;
	ACT_CLR_ERR_MFILL ();
	wMBErr0:= wMBErr0 AND ( 2#0000_0000_0000_0001);
	wMBErr1:= wMBErr1 AND ( 2#0000_0000_0000_0000);
	wMBErr2:= wMBErr2 AND ( 2#0000_0000_0000_0000);
	wMBErr3:= wMBErr3 AND ( 2#0000_0000_0000_0000);
	wMBStr_Production.8 := FALSE;
	wMBStr_ClearErrZx.11 := FALSE;
END_IF;


(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
