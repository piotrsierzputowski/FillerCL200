__METADATA__
{
  "v3Meta": {
    "objectGuid": "6b355e69-6a99-4879-a155-27ce67a35d85",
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
PROGRAM WORK_EXCHANGE
VAR
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
wTANK_Send_MFILL_TankVolumeLevel	:= wMB_VolumeMeasureBuffertank;
xTANK_Send_MFILL_Working			:= xTank_Zn_PRACA;
xTANK_Send_MFILL_TankOK				:= TRUE;


(* ###################################################################################################################### *)
