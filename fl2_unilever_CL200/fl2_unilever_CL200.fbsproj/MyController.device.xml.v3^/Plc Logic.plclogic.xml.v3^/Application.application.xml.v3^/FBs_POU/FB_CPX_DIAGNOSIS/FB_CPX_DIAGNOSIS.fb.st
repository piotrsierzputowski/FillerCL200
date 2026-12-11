__METADATA__
{
  "v3Meta": {
    "objectGuid": "127f8f4e-d3dc-4345-bc21-8bb3db6b48b0",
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
FUNCTION_BLOCK FB_CPX_DIAGNOSIS
VAR_INPUT
	i_xEnable				: BOOL;
	i_sDeviceName			: STRING(INT#255);
	//i_xAlarmNumber			: POINTER TO BOOL;
	i_iDynamicTextNumber	: INT;
	i_IPAddress				: TCP_ADDR;
	i_pDiagData				: POINTER TO ARRAY [0..23] OF WORD;
	i_iNumberOfModules		: USINT;
	i_iConnectionID			: UINT;
END_VAR
VAR_OUTPUT
	q_stState				: CPX_STATE;
	q_uiNumberOfActiveErrors	: UINT;
	q_uiNumberOfActiveModules   : UINT;
	q_sErrorString			: STRING(INT#255);
END_VAR
VAR
	xTestEnable : BOOL;
	CPXAP_Diag_0: CPXAP_EtherNetIP_Lib.CPXAP_Diag;
	ActiveModules: UINT;
	NumberOfActiveErrors: UINT;
	LastNumberOfActiveErrors: UINT;
	LatestDiagModule: UINT;
	LatestDiagCode: UDINT;
	GlobalDiagnosticData: CPXAP_EtherNetIP_Lib.stGlobalDiagnostic;
	xEnabled		: BOOL;
	
	sAuxString		: ARRAY[0..20] OF STRING(INT#255);
	auxModuleNumber	: ARRAY[0..20] OF STRING(INT#255);
	sErrorString	: STRING(INT#254);
END_VAR
__IMPLEMENTATION__
CPXAP_Diag_0(
	xEnable := i_xEnable,
	stTargetIP := i_IPAddress,
	pDiagData := i_pDiagData,
	tUpdateTime := T#1S,
	xEnabled => xEnabled,
	uiActiveModules => ActiveModules,
	uiConnectionID := i_iConnectionID,
	uiNumberOfActiveErrors => NumberOfActiveErrors,
	uiLatestDiagModule => LatestDiagModule,
	udiLatestDiagCode => LatestDiagCode,
	stGlobalDiagnosticData => GlobalDiagnosticData
	);

errorDescription();

IF NumberOfActiveErrors > 0 THEN
	IF LastNumberOfActiveErrors <> NumberOfActiveErrors THEN
		q_stState.error := TRUE;
	END_IF
//ELSE
//	q_stState.error := FALSE;
END_IF
LastNumberOfActiveErrors := NumberOfActiveErrors;

