__METADATA__
{
  "v3Meta": {
    "objectGuid": "bc0da6a3-eced-43e5-b9c9-06d722895fe2",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__

// Update the state of the Sercos in variables used in POUs of device modules
GVL.diSercosStat := SercosMaster.SercosPhaseChanger.ActualState;

// Indicates if Sercos is running (phase 4: cyclic operation)
IF GVL.diSercosStat = 4 THEN
	GVL.xSercosStat := TRUE;
ELSE
	GVL.xSercosStat := FALSE;
END_IF

