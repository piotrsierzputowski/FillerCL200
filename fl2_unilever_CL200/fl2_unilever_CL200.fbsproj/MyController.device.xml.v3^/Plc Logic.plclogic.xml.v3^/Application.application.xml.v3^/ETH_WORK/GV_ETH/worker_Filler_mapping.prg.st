__METADATA__
{
  "v3Meta": {
    "objectGuid": "724d3a9e-6a4a-4379-98eb-010429100238",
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
PROGRAM worker_Filler_mapping
(*
	Purpose     : Maps filler-specific Ethernet signals (PDP safety, HH tank level, other-filler cleaning) to common filler variables.
	Called from : WORK_ETH_CHG
*)
VAR
END_VAR
__IMPLEMENTATION__
ETH_OtherFL_ClnVentActive := ETH_FL1ToFL2_ClnVentActive;
ETH_PDPToFl_estopStatus:=ETH_PDPToFl2.estopStatus;
ETH_PDPToFl_guardStatus:=ETH_PDPToFl2.guardStatus;
ETH_PDPToFl_SafetyOff:=ETH_PDPToFl2_SafetyOff;
fl_production:=machine.param.fl2_production;
mainAirValve_tank:=machine.state.mainAirValve_tank2;
MainValveAirPressureSensor:=NVL_ETH_FL1_TO_FL2.ETH_FL1ToFL2_xIn_MainValveAirPressureSensor;
ETH_PDPToFl_HH_TankLevSensor:=ETH_PDPToFl2_HH_TankLevSensor;
