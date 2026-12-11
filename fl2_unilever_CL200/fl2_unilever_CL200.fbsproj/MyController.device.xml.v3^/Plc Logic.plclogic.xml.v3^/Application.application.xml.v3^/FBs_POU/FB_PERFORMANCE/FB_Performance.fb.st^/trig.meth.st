__METADATA__
{
  "v3Meta": {
    "objectGuid": "b392a230-1e55-407f-9900-5f7215c5616d",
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
METHOD trig
VAR_INPUT
	iPcsInCycle: INT;
END_VAR
__IMPLEMENTATION__
xTrig:= TRUE;
iCntInCycleTrig:= iPcsInCycle;
total_counter := total_counter + iPcsInCycle;

iCountPerf3min:= iCountPerf3min + iPcsInCycle;
iCountArr3min[iCountArrInx3min]:= iCountArr3min[iCountArrInx3min] + iPcsInCycle;
iCountPerf5min:= iCountPerf5min + iPcsInCycle;
iCountArr5min[iCountArrInx5min]:= iCountArr5min[iCountArrInx5min] + iPcsInCycle;
iCountPerf15min:= iCountPerf15min + iPcsInCycle;
iCountArr15min[iCountArrInx15min]:= iCountArr15min[iCountArrInx15min] + iPcsInCycle;
iCountPerf1h:= iCountPerf1h + iPcsInCycle;
iCountArr1h[iCountArrInx1h]:= iCountArr1h[iCountArrInx1h] + iPcsInCycle;

