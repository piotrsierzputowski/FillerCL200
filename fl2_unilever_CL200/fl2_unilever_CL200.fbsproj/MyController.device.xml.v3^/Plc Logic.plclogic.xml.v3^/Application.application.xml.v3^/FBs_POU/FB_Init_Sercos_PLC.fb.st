__METADATA__
{
  "v3Meta": {
    "objectGuid": "9a4e0a39-ebfa-4218-af81-dd2758440803",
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
FUNCTION_BLOCK FB_Init_Sercos_PLC

VAR_INPUT
	i_xInit: BOOL;
END_VAR

VAR_OUTPUT
	Q: INT;
	q_xSercosPLC_OK: BOOL;
	q_etSercos_State: S3M.ET_SercosState;
	xInitSercos3Error			: BOOL;
	xInitSercos3Done			: BOOL;	
END_VAR

VAR
	diInitSercos3State			: DINT;		// 	Mode Control Prepare State machine index	
	etSercosPhaseSet			: S3M.ET_SercosPhase;
	xRTrig1: BOOL;
END_VAR
__IMPLEMENTATION__
// Inicjalizacja napedow serwo na Sercosie3


// Wywolania cykliczne poza sekwencja case-ow

q_etSercos_State := SercosMaster.SercosPhaseChanger.ActualState ;

IF SercosMaster.SercosPhaseChanger.ActualState = S3M.ET_SercosState.Phase4 THEN
	q_xSercosPLC_OK := TRUE;
ELSE
	q_xSercosPLC_OK := FALSE;
END_IF



// SercosMaster.SercosPhaseChanger.DesiredPhase := etSercosPhaseSet;

IF i_xInit AND NOT xRTrig1 THEN
	xRTrig1 := TRUE;
	diInitSercos3State := 1;
END_IF

IF NOT i_xInit THEN
	xRTrig1 := FALSE;
END_IF



// Sekwencja inicjalizacji
CASE diInitSercos3State OF
	// -----------------------
	0: // Wait for init
		;
	
	1: // Start init, Sercos w stan/faze NRT (non-real-time communication) w celu ustawienia parametrow
		SercosMaster.SercosPhaseChanger.DesiredPhase := etSercosPhaseSet;
		xInitSercos3Done := FALSE;
		xInitSercos3Error := FALSE;
		etSercosPhaseSet := S3M.ET_SercosPhase.NRT;
		IF SercosMaster.SercosPhaseChanger.ActualState = S3M.ET_SercosState.NRT THEN
			diInitSercos3State := 10;
		END_IF
	// -----------------------	
	10: // Konfiguracja osi
		// skalowanie
		//DRV01_Traverse_Lxm32S.Scaling.PositionResolution := gc_lrTraverse_Resolution;
		//DRV01_Traverse_Lxm32S.Scaling.GearIn := gc_udiTraverse_GearIn;
		//DRV01_Traverse_Lxm32S.Scaling.GearOut := gc_udiTraverse_GearOut;
		// typ osi: liniowa bez software-owych limitow
		//DRV01_Traverse_Lxm32S.Axis.SetAxisTypeLinearWithoutLimits(
		//						q_xError => ,
		//						q_etResult => );
		// typ osi: liniowa z software-owymi limitami
		(*
		DRV_Lexium32S.Axis.SetAxisTypeLinearWithLimits(
								i_lrNegativeDirectionLimit := -10.0,
								i_lrPositiveDirectionLimit := 1000.0,
								q_xError => ,
								q_etResult => );
		*)
		diInitSercos3State := 20;
	// -----------------------		
	20: // Sercos w tryb operacyjny (faza 4) 
		SercosMaster.SercosPhaseChanger.DesiredPhase := etSercosPhaseSet;	
		etSercosPhaseSet := S3M.ET_SercosPhase.Phase4;
		IF SercosMaster.SercosPhaseChanger.ActualState = S3M.ET_SercosState.Phase4 THEN
			diInitSercos3State := 100;
		ELSIF SercosMaster.SercosPhaseChanger.ActualState = S3M.ET_SercosState.Error THEN
			diInitSercos3State := 2000;
		END_IF
	// -----------------------		
	100: // Init wykonany z sukcesem  
		xInitSercos3Done := TRUE;
	// -----------------------		
	2000: // Init wykonany z bledem  
		xInitSercos3Done := FALSE;
		xInitSercos3Error := TRUE;
		etSercosPhaseSet := S3M.ET_SercosPhase.NRT;

END_CASE





