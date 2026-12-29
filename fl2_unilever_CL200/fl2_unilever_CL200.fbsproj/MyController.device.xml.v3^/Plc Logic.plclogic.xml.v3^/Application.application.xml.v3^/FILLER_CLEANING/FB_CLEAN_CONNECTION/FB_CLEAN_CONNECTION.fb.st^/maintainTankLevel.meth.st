__METADATA__
{
  "v3Meta": {
    "objectGuid": "3dd0e156-4875-4e40-9024-c5b551c8c0d8",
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
METHOD maintainTankLevel
VAR_INPUT
END_VAR
__IMPLEMENTATION__
// choose which option to use to drain a too high level
IF machine.lineConfig.maintainTankLevel_bypass_Cleaning THEN
	IF volumeMeasureBuffertank > param.setTankLvlMax THEN
		vD_V6_tankInletDrain.fastStart();
	ELSIF volumeMeasureBuffertank < param.setTankLvlMin + TANK_LEVEL_HYST THEN
		vD_V6_tankInletDrain.fastStop();
	END_IF
ELSE	
	IF volumeMeasureBuffertank > param.setTankLvlMax THEN
		vA_V1_MainInletValve.fastStop();
	ELSIF volumeMeasureBuffertank < param.setTankLvlMin + TANK_LEVEL_HYST THEN
		vA_V1_MainInletValve.fastStart();
	END_IF
END_IF
