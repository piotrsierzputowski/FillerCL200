__METADATA__
{
  "v3Meta": {
    "objectGuid": "bc0b3c80-85d3-4f2a-a946-4903ff98b14d",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
machine.io.in.CentrCloseSensor:= (twin_dwFbActive AND DWORD#16#4000) <> 0;	// CentringDevice
machine.io.in.CentrOpenSensor1:= (twin_dwFbIdle AND DWORD#16#4000) <> 0;	// CentringDevice
machine.io.in.CentrOpenSensor2:= (twin_dwFbIdle AND DWORD#16#4000) <> 0;	// CentringDevice
machine.io.in.CentrOpenSensor3:= (twin_dwFbIdle AND DWORD#16#4000) <> 0;	// CentringDevice
machine.io.in.TrayOpen1:= (twin_dwFbIdle AND DWORD#16#8000) <> 0;	// Tray
machine.io.in.TrayOpen2:= (twin_dwFbIdle AND DWORD#16#8000) <> 0;	// Tray
machine.io.in.TrayOpen3:= (twin_dwFbIdle AND DWORD#16#8000) <> 0;	// Tray
machine.io.in.TrayOpen4:= (twin_dwFbIdle AND DWORD#16#8000) <> 0;	// Tray
machine.io.in.TrayOpen5:= (twin_dwFbIdle AND DWORD#16#8000) <> 0;	// Tray
machine.io.in.TrayOpen6:= (twin_dwFbIdle AND DWORD#16#8000) <> 0;	// Tray
machine.io.in.CentrOpenSensor:= machine.io.in.CentrOpenSensor1 AND machine.io.in.CentrOpenSensor2 AND machine.io.in.CentrOpenSensor3;
IF machine.param.fl1_production THEN
	machine.io.in.TrayInSens:= (machine.io.in.TrayOpen1 AND machine.io.in.TrayOpen2 AND machine.io.in.TrayOpen3 AND machine.io.in.TrayOpen4 AND machine.io.in.TrayOpen5 AND machine.io.in.TrayOpen6) OR (NOT machine.config.trayCheckEn);
ELSE
	machine.io.in.TrayInSens:= TRUE;
END_IF
