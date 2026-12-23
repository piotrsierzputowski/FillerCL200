__METADATA__
{
  "v3Meta": {
    "objectGuid": "4f3f6eb8-6906-4ee0-af5b-2b46855835c7",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Tray and centring device commands to FL1 (FIL-59)
ETH_FL2ToFL1_Center:= machine.center.state.out;
ETH_FL2ToFL1_Tray:= machine.tray.state.out;

// Watchdog sources: FL1 and PDP
machine.watchdog_FL.param.watchdog_bool:= ETH_FL1ToFL2.watchdog;
machine.watchdog_FL.param.watchdog_cnt:= ETH_FL1ToFL2_Cnt;
machine.watchdog_PDP.param.watchdog_bool:= ETH_PDPToFl2.watchdog;
