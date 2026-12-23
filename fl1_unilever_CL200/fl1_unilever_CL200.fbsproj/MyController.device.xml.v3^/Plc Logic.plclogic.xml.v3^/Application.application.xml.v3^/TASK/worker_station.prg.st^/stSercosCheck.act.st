__METADATA__
{
  "v3Meta": {
    "objectGuid": "79dd2901-3b25-4992-8025-16d8e88ca190",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
xSercosLost:= (Rotator1_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoCommunication) OR 
	(Rotator2_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoCommunication) OR 
	(Rotator3_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoCommunication) OR 
	(Rotator4_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoCommunication) OR 
	(Rotator1_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoData) OR 
	(Rotator2_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoData) OR 
	(Rotator3_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoData) OR 
	(Rotator4_Axis.SercosDiagnostics.ConnectionState = S3M.ET_SlaveCommunicationState.NoData);
