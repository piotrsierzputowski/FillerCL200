__METADATA__
{
  "v3Meta": {
    "objectGuid": "91807f7c-f872-4dc7-8403-d45d2c2c09b4",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// FL2: tank, main air valve and nozzle break pressures are connected to FL1 (stAirIn takes them over ETH)
ETH_PDPToFl2_HH_TankLevSensor:= twin_rTankLevel < twin_rLevelHH;	// from PDP over NVL: TRUE = not overfilled
