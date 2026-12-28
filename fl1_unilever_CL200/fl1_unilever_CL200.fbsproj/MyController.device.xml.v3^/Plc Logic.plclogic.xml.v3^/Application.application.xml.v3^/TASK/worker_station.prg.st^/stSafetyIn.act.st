__METADATA__
{
  "v3Meta": {
    "objectGuid": "71dff5de-6ede-4675-b9c9-88544c31344f",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
machine.safetyStatus:= ETH_PDPToFl1_safetyStatus;
machine.safetyStatus.estopStatus:= ETH_PDPToFl1_safetyStatus.estopStatus OR 2#1111_1111_1100_0000_0000_0000_0000_0000;
