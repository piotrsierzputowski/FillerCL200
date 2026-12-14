__METADATA__
{
  "v3Meta": {
    "objectGuid": "e8573177-f7f9-4326-9230-498ad55a4053",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {
      "_3S.CoDeSys.LanguageModelManager.BuildProperty": "<?xml version=\"1.0\" encoding=\"utf-8\"?><Single xml:space=\"preserve\" Type=\"{24568a24-c491-472c-a21f-ee5d33859fab}\" Method=\"IArchivable\"><Single Name=\"MemoryReserveForOnlineChange\" Type=\"int\">0</Single><Single Name=\"ExcludeFromBuild\" Type=\"bool\">False</Single><Single Name=\"External\" Type=\"bool\">False</Single><Single Name=\"EnableSystemCall\" Type=\"bool\">False</Single><Single Name=\"CompilerDefines\" Type=\"string\"></Single><Single Name=\"LinkAlways\" Type=\"bool\">False</Single><Array Name=\"Undefines\" Type=\"string\" /></Single>"
    },
    "subObjects": {}
  }
}
__DECLARATION__
METHOD errorDescription
__IMPLEMENTATION__
(* state.q_sErrorString w formacie oryginalu: 'A;<nr>;<naped> - <opis> ;'
   aktualizowany przy bledzie (jak w oryginale). sWarningText - biezacy stan. *)
IF state.error THEN
    CASE eErrorId OF
    E_PSE325_Error.NO_CONNECTION:
        sReason := 'Communication error';
    E_PSE325_Error.DRIVE_INTERNAL:
        sReason := 'General error - internal problem detected when calculating a position (drive restart required)';
    E_PSE325_Error.BLOCKED:
        sReason := 'Positioning error - run aborted because the device is overloaded (block)';
    E_PSE325_Error.INVALID_TARGET:
        sReason := 'Incorrect target value - target value lies outside of the limit switches';
    E_PSE325_Error.MOTOR_POWER:
        sReason := 'Power missing - power to the motor is less than the Umot limit or above 30V';
    E_PSE325_Error.RUN_ABORTED:
        sReason := 'Positioning run aborted - release withdrawn or invalid control word';
    E_PSE325_Error.TEMPERATURE:
        sReason := 'Temperature exceeded - internal device temperature exceeds the limit value';
    E_PSE325_Error.TIMEOUT_MOVE:
        sReason := 'Positioning timeout - target position not reached';
    E_PSE325_Error.TIMEOUT_PARAM:
        sReason := CONCAT('No response from drive for parameter ', UINT_TO_STRING(uiErrPNU));
    E_PSE325_Error.TIMEOUT_RESET:
        sReason := 'Drive not responding after restart';
    E_PSE325_Error.PARAM_INVALID:
        sReason := 'Invalid parameters - negMoveLimit >= posMoveLimit';
    E_PSE325_Error.INVALID_RATIO:
        sReason := 'Invalid ratio';
    E_PSE325_Error.PARAM_ERROR:
        CASE uiParErrCode OF
        0:  sParErr := 'illegal parameter number';
        1:  sParErr := 'parameter cannot be modified';
        2:  sParErr := 'minimum/maximum limit exceeded';
        3:  sParErr := 'faulty subindex';
        4:  sParErr := 'no array';
        5:  sParErr := 'incorrect data type';
        6:  sParErr := 'setting not allowed';
        17: sParErr := 'not possible in current operating state';
        18: sParErr := 'other error';
        ELSE
            sParErr := CONCAT('error code ', UINT_TO_STRING(uiParErrCode));
        END_CASE
        sReason := CONCAT(CONCAT(CONCAT('Drive rejected parameter ', UINT_TO_STRING(uiErrPNU)), ': '), sParErr);
    ELSE
        sReason := 'Unknown error';
    END_CASE
    IF bHomeFailed THEN
        sReason := CONCAT('Homing failed - ', sReason);
    END_IF

    sAuxString := CONCAT('A;', INT_TO_STRING(i_iDynamicTextNumber));
    sAuxString := CONCAT(sAuxString, ';');
    sAuxString := CONCAT(sAuxString, i_sDriveName);
    sAuxString := CONCAT(sAuxString, ' - ');
    sAuxString := CONCAT(sAuxString, sReason);
    state.q_sErrorString := CONCAT(sAuxString, ' ;');
END_IF

(* ostrzezenia - kolejnosc = priorytet *)
IF NOT state.comm_ok THEN
    IF bStartupDone THEN
        sWarningText := 'No communication with drive';
    ELSE
        sWarningText := 'Waiting for communication (startup delay)';
    END_IF
ELSIF bStsError THEN
    sWarningText := 'General error (status bit 9)';
ELSIF bStsTemp THEN
    sWarningText := 'Temperature exceeded - movement blocked (status bit 7)';
ELSIF NOT bStsMotorPwr THEN
    sWarningText := 'Motor power missing or out of range (status bit 4)';
ELSIF alarm THEN
    sWarningText := 'External alarm active - commands blocked';
ELSIF NOT enable THEN
    sWarningText := 'Drive not enabled';
ELSIF eErrorId = E_PSE325_Error.TARGET_OUT_OF_RANGE THEN
    sWarningText := 'Command rejected - target outside negMoveLimit..posMoveLimit';
ELSIF eErrorId = E_PSE325_Error.NOT_READY THEN
    sWarningText := 'Command rejected - drive busy or not ready';
ELSIF NOT bLimitsDefined THEN
    sWarningText := 'Movement limits not set (posMoveLimit = negMoveLimit = 0)';
ELSIF bStsDrag THEN
    sWarningText := 'Drag error (status bit 1)';
ELSIF bStsLimPos THEN
    sWarningText := 'Positive range limit reached (status bit 14)';
ELSIF bStsLimNeg THEN
    sWarningText := 'Negative range limit reached (status bit 15)';
ELSIF bStsManDisp THEN
    sWarningText := 'Shaft turned manually at standstill (status bit 11)';
ELSIF NOT state.AfterHoming THEN
    sWarningText := 'Drive not homed - software limits inactive, run homeSetup';
ELSE
    sWarningText := '';
END_IF
