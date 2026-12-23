__METADATA__
{
  "v3Meta": {
    "objectGuid": "d6cc5fc3-7cc6-47d2-87ac-8c1177153a28",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Only FL2 in production -> HMI shows the FL2 counter and performance
IF (NOT machine.param.fl1_production) AND machine.param.fl2_production THEN
	diGoodCounter:= ETH_FL2ToFL1_UserCounter;
	wPerformance:= ETH_FL2ToFL1_wFillerPerformance;
ELSE
	diGoodCounter:= userCounter;
	wPerformance:= wFillerPerformance;
END_IF
