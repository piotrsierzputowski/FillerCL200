__METADATA__
{
  "v3Meta": {
    "objectGuid": "293ca1ee-184c-4577-8afc-bc01302692f2",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Global PackML state on HMI: FL2 in production mode -> FL2 state, otherwise own state
byteMode:= DINT_TO_BYTE(ETH_FL2ToFL1_State.workMode.nMode);
wGlobalState:= SHL(byteMode, 8);
wGlobalState:= wGlobalState OR DINT_TO_WORD(ETH_FL2ToFL1_State.workState.nState);

IF (wMB_Filler2_Mode = 0) THEN
	xMB_PackMLGLmodeState:= wGlobalState;
ELSE
	xMB_PackMLGLmodeState:= machine.packML_u2.visu.wUnitouchModeState;
END_IF
