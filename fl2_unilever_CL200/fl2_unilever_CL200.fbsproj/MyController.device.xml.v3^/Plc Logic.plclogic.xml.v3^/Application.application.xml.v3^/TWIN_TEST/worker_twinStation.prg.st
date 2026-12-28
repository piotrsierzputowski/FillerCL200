__METADATA__
{
  "v3Meta": {
    "objectGuid": "2b75a705-ec44-4fef-9359-175263785718",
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
// Digital twin: parts of the simulation that differ between the fillers (as TASK/worker_station in the machine code).
// The program itself is not called, only its actions:
//   stAxes   (worker_twinAxes)    rotator axes, FL1
//   stFesto  (worker_twinFestoIn) centring and tray sensors, FL1
//   stInputs (worker_twinInputs)  HH level sensor from PDP; FL1: air valves and pressures
PROGRAM worker_twinStation
VAR
END_VAR
__IMPLEMENTATION__
;
