__METADATA__
{
  "v3Meta": {
    "objectGuid": "e06963f0-b219-4f0f-a906-56438bbe8ea6",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Watchdog sources: FL2 and PDP
machine.watchdog_FL.param.watchdog_bool:= ETH_FL2ToFL1.watchdog;
machine.watchdog_FL.param.watchdog_cnt:= ETH_FL2ToFL1_Cnt;
machine.watchdog_PDP.param.watchdog_bool:= ETH_PDPToFL1.watchdog;
