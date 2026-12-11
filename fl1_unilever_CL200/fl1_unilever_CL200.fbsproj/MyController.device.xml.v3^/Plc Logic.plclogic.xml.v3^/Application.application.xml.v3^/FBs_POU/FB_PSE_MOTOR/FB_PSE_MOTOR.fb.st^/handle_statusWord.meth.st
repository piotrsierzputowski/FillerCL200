__METADATA__
{
  "v3Meta": {
    "objectGuid": "37041e65-033c-4688-b774-02373b623ff5",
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
METHOD handle_statusWord
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
sw_target_position_reached				:= statusWord.0;
sw_drag_error							:= statusWord.1;
sw_reverse_jog_key_active				:= statusWord.2;
sw_forward_jog_key_active				:= statusWord.3;
sw_motor_power_present					:= statusWord.4;
sw_positioning_run_aborted				:= statusWord.5;
sw_drive_is_running						:= statusWord.6;
sw_temperature_exceeded					:= statusWord.7;
sw_movement_opposite_loop_direction		:= statusWord.8;
sw_error								:= statusWord.9;
sw_positioning_error					:= statusWord.10;
sw_manual_displacement					:= statusWord.11;
sw_incorrect_target_value				:= statusWord.12;
sw_motor_power_was_missing				:= statusWord.13;
sw_positive_range_limit					:= statusWord.14;
sw_negative_range_limit					:= statusWord.15;
(* ###################################################################################################################### *)
