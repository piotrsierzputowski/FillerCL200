__METADATA__
{
  "v3Meta": {
    "objectGuid": "9895e07c-ada7-4078-b3a7-a39935bcaffd",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
Outfeed.varWrite[1].varType := VAR_DINT;
Outfeed.varWrite[1].varIdentifier := 'Application.GVL_Packtag.Outfeed_Command.UnitMode';
Outfeed.varWrite[1].varAdr := ADR(GVL_Packtag.Outfeed_Command.UnitMode);
Outfeed.varWrite[1].varSize := SIZEOF(GVL_Packtag.Outfeed_Command.UnitMode);

Outfeed.varWrite[2].varType := VAR_BOOL;
Outfeed.varWrite[2].varIdentifier := 'Application.GVL_Packtag.Outfeed_Command.UnitModeChangeRequest';
Outfeed.varWrite[2].varAdr := ADR(GVL_Packtag.Outfeed_Command.UnitModeChangeRequest);
Outfeed.varWrite[2].varSize := SIZEOF(GVL_Packtag.Outfeed_Command.UnitModeChangeRequest);

Outfeed.varWrite[3].varType := VAR_BOOL;
Outfeed.varWrite[3].varIdentifier := 'Application.GVL_Packtag.Outfeed_Command.MaterialInterlock';
Outfeed.varWrite[3].varAdr := ADR(GVL_Packtag.Outfeed_Command.MaterialInterlock);
Outfeed.varWrite[3].varSize := SIZEOF(GVL_Packtag.Outfeed_Command.MaterialInterlock);

Outfeed.varWrite[4].varType := VAR_BOOL;
Outfeed.varWrite[4].varIdentifier := 'Application.GVL_Packtag.Outfeed_Command.CmdChangeRequest';
Outfeed.varWrite[4].varAdr := ADR(GVL_Packtag.Outfeed_Command.CmdChangeRequest);
Outfeed.varWrite[4].varSize := SIZEOF(GVL_Packtag.Outfeed_Command.CmdChangeRequest);

Outfeed.varWrite[5].varType := VAR_DINT;
Outfeed.varWrite[5].varIdentifier := 'Application.GVL_Packtag.Outfeed_Command.CntrlCmd';
Outfeed.varWrite[5].varAdr := ADR(GVL_Packtag.Outfeed_Command.CntrlCmd);
Outfeed.varWrite[5].varSize := SIZEOF(GVL_Packtag.Outfeed_Command.CntrlCmd);

Outfeed.varWrite[6].varType := VAR_DINT;
Outfeed.varWrite[6].varIdentifier := 'Application.GVL_Packtag.Outfeed_Command.Parameter.ID';
Outfeed.varWrite[6].varAdr := ADR(GVL_Packtag.Outfeed_Command.Parameter.ID);
Outfeed.varWrite[6].varSize := SIZEOF(GVL_Packtag.Outfeed_Command.Parameter.ID);

Outfeed.varWrite[7].varType := VAR_REAL;
Outfeed.varWrite[7].varIdentifier := 'Application.GVL_Packtag.Outfeed_Command.MachSpeed';
Outfeed.varWrite[7].varAdr := ADR(GVL_Packtag.Outfeed_Command.MachSpeed);
Outfeed.varWrite[7].varSize := SIZEOF(GVL_Packtag.Outfeed_Command.MachSpeed);

Outfeed.varWrite[8].varType := VAR_REAL;
Outfeed.varWrite[8].varIdentifier := 'Application.GVL_Packtag.Outfeed_Command.Parameter.Value';
Outfeed.varWrite[8].varAdr := ADR(GVL_Packtag.Outfeed_Command.Parameter.Value);
Outfeed.varWrite[8].varSize := SIZEOF(GVL_Packtag.Outfeed_Command.Parameter.Value);

Outfeed.varWrite[9].varType := VAR_STRING;
Outfeed.varWrite[9].varIdentifier := 'Application.GVL_Packtag.Outfeed_Command.Parameter.Name';
Outfeed.varWrite[9].varAdr := ADR(GVL_Packtag.Outfeed_Command.Parameter.Name);
Outfeed.varWrite[9].varSize := SIZEOF(GVL_Packtag.Outfeed_Command.Parameter.Name);

Outfeed.varWrite[10].varType := VAR_STRING;
Outfeed.varWrite[10].varIdentifier := 'Application.GVL_Packtag.Outfeed_Command.Parameter.Unit';
Outfeed.varWrite[10].varAdr := ADR(GVL_Packtag.Outfeed_Command.Parameter.Unit);
Outfeed.varWrite[10].varSize := SIZEOF(GVL_Packtag.Outfeed_Command.Parameter.Unit);
