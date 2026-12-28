__METADATA__
{
  "v3Meta": {
    "objectGuid": "4aa0a4cb-0c76-4f9e-86f0-3333c6290878",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
ETH_PDPToFl1_HH_TankLevSensor:= twin_rTankLevel < twin_rLevelHH;	// from PDP over NVL: TRUE = not overfilled
machine.io.in.MainValveConfirm1:= twin_dwFbIdle.16;	// confirm = valve de-energised (FALSE while fillerRDY)
machine.io.in.MainValveConfirm2:= twin_dwFbIdle.16;	// confirm = valve de-energised (FALSE while fillerRDY)
machine.io.in.MainValveAirPressureSensor:= twin_dwFbActive.16;
machine.io.in.NozzleBreakFL1AirPressure:= twin_dwFbActive.16;
machine.io.in.NozzleBreakFL2AirPressure:= twin_dwFbActive.16;
machine.io.in.Tank1ValveConfirm1:= twin_dwFbIdle.17;	// confirm = valve de-energised (FALSE while fillerRDY)
machine.io.in.Tank1ValveConfirm2:= twin_dwFbIdle.17;	// confirm = valve de-energised (FALSE while fillerRDY)
machine.io.in.TankFL1AirPressure:= twin_dwFbActive.17;
machine.io.in.Tank2ValveConfirm1:= twin_dwFbIdle.18;	// confirm = valve de-energised (FALSE while fillerRDY)
machine.io.in.Tank2ValveConfirm2:= twin_dwFbIdle.18;	// confirm = valve de-energised (FALSE while fillerRDY)
machine.io.in.TankFL2AirPressure:= twin_dwFbActive.18;
