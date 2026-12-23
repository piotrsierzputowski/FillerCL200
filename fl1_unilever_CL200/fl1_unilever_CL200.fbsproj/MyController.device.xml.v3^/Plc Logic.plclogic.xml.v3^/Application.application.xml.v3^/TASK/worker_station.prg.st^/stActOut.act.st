__METADATA__
{
  "v3Meta": {
    "objectGuid": "aef217cb-50a0-4772-a1b7-01984f855b7d",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Tray and centring device outputs: from FL2 when FL2 produces, otherwise own
IF machine.param.fl2_production THEN
	machine.io.out.CentringDevice:= ETH_FL2ToFL1_Center;
	machine.io.out.Tray:= ETH_FL2ToFL1_Tray;
ELSE
	machine.io.out.CentringDevice:= machine.center.state.out;
	machine.io.out.Tray:= machine.tray.state.out;
END_IF
