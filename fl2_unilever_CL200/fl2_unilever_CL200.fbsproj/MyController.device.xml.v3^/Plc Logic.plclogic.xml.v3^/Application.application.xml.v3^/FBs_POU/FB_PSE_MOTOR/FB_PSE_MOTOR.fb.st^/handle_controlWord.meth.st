__METADATA__
{
  "v3Meta": {
    "objectGuid": "fa9d563a-edd8-44a6-b467-ba39c0ebb578",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD handle_controlWord
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
(* ###################################################################################################################### *)
(* ############################################################ *)
(* ############################################################ *)
(* 40001 *)
Refr_ControlWord(
	B00:= cw_manual_run_to_larger_values, 
	B01:= cw_manual_run_to_smaller_values, 
	B02:= cw_transfer_target_value, 
	B03:= cw_enable_manual_movement_in_jog_mode, 
	B04:= cw_release, 
	B05:= cw_enable_jog_mode_with_keys, 
	B06:= cw_driving_without_a_loop, 
	B07:= cw_execute_switch_on_loop, 
	B08:= cw_jog_to_larger_values, 
	B09:= cw_jog_to_smaller_values, 
	B10:= FALSE, 
	B11:= FALSE, 
	B12:= FALSE, 
	B13:= FALSE, 
	B14:= cmd.AckError, //false
	B15:= FALSE, 
	W=> controlWord);	
	

(* ###################################################################################################################### *)
(* ###################################################################################################################### *)	
