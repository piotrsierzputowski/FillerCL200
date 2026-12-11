__METADATA__
{
  "v3Meta": {
    "objectGuid": "27c90b16-6ce4-454f-ba3f-996822d70351",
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
PROGRAM MB_PARAM_0
VAR
END_VAR
__IMPLEMENTATION__

(* ###################################################################### *)
(*	
xMBParam_Z12_ON:= R40600.0;
xMBParam_Z1_ON:= R40600.1;
//xMBParam_Z2_ON:= R40600.2;
//xMBParam_SepKontrNakr_ON:= R40600.2;
xMBParam_Z1_EN:= R40600.3;
//xMBParam_Z2_EN:= R40600.4;
xMBParam_KontrPlatynki:= R40600.4;
xMBParam_StopAfterErrZ2:= R40600.5;
xMBParam_WeryfON_Z1:= R40600.6;
xMBParam_Z12_MoveClamps:= R40600.7;
xMBParam_TrybDEMO:= R40600.8;
xMBParam_PodajnikNakr_Z1_ON:= R40600.10;
xMBParam_CzNakrSzufladka:= R40600.13;
xMBParam_TrybZatrzask_1:= R40600.14;
xMBParam_SepBBelt:= R40600.15;

(* ###################################################################### *)
xMB_Typ_Chwytaka_Z1:= R40634.0;

xMB_Przepych_Z1:= R40636.0;
xMB_Przepych_Z2:= R40636.1;

(* ###################################################################### *)
xMB_CentDown_ON:= R40635.0;	
xMB_AirlessMode_ON:= R40635.2;
	
(* ###################################################################### *)
xMB_Weryf_ON_Z1:= R40637.0;
xMB_Pompki_ON_Z12:= R40637.1;
xMB_Przepych_ON_Z1:= R40637.2;
xMB_Dobijanie_ON_Z1:= R40637.3;
xMB_TRN_ON_Z1:= R40637.4;
xMB_FlipTopPos_ON_Z1:= R40637.5;
xMBParam_CentrOFF_PoZakr_Z1:= R40637.6;
xMBParam_PodNakr_SzczON:= R40637.7;
xMBParam_ErrCzasZakr_Z1:= R40637.8;
xMBParam_CENTR_Z2_ON:= R40637.11;
(* ###################################################################### *)
xMB_Z1_Tryb_Zakr:= R40640.0;
xMB_Z2_Tryb_Zakr:= R40640.1;
xMB_Z1_Tryb_Cofania:= R40640.2;
xMB_Z2_Tryb_Cofania:= R40640.3;
xMB_Z1_Obrot_PobNakr:= R40640.4;
xMB_Z2_Obrot_PobNakr:= R40640.5;
xMB_Z1_Obrot_OpDoOpak:= R40640.6;
xMB_Z2_Obrot_OpDoOpak:= R40640.7;
xMB_Z1_Cof_Po_Zakr:= R40640.8;
xMB_Z2_Cof_Po_Zakr:= R40640.9;
xMB_Z1_Wst_Zakr:= R40640.10;
xMB_Z2_Wst_Zakr:= R40640.11;
xMB_Z1_Cof_W_czasie_powrotu:= R40640.12;
//xMB_Z1_PracaBezNakr:= R40640.12;
xMB_Z2_PracaBezNakr:= R40640.13;
xMB_Nakr_VelConst_Z1:= R40640.14;
xMB_Opak_VelConst_Z1:= R40640.15;

(* ###################################################################### *)
xMB_Sortownik_ON_1:= R40780.0;
xMB_KontrolaNakr_ON:= R40780.1;
xMBParam_KontrNakrActiveH:= R40780.2;
xMB_TrybZ5_ON:= R40780.9;
xMB_TrybZ5_SilPom_ON:= R40780.10;
xMB_OvrZ2_Active:= R40780.11;

xMB_OUT_Ctrl_PAXPackage:= R40846.10;

(* ###################################################################### *)
(* ###################################################################### *)
(* ###################################################################### *)
(*	
xMBParam_Z34_ON:= R40900.0;
xMBParam_Z3_ON:= R40900.1;
xMBParam_Z4_ON:= R40900.2;
xMBParam_Z3_EN:= R40900.3;
xMBParam_Z4_EN:= R40900.4;
xMBParam_WeryfON_Z34:= R40900.6;
xMBParam_Z3_MoveClamps:= R40900.7;
xMBParam_TrybDEMO_34:= R40900.8;
xMBParam_PodajnikNakr_Z3_ON:= R40900.10;
xMBParam_CzNakrSzufladka_34:= R40900.13;
xMBParam_TrybZatrzask_3:= R40900.14;

(* ###################################################################### *)
xMB_Typ_Chwytaka_Z3:= R40934.0;
xMB_Typ_Chwytaka_Z4:= R40935.0;
xMB_Przepych_Z3:= R40936.0;
xMB_Przepych_Z4:= R40936.1;

(* ###################################################################### *)
xMB_Weryf_ON_Z34:= R40937.0;
xMB_Pompki_ON_Z34:= R40937.1;
xMB_Przepych_ON_Z34:= R40937.2;
xMB_Dobijanie_ON_Z34:= R40937.3;
xMB_TRN_ON_Z34:= R40937.4;
xMB_FlipTopPos_ON_Z34:= R40937.5;
xMB_Sortownik_ON_Z34:= R40937.6;
xMB_SepNakr1_ON_Z34:= R40937.7;
xMB_SepNakr2_ON_Z34:= R40937.8;

xMBParam_RolkiDociskoweZ5:= R40937.9;
xMBParam_PozycjonowanieZ5:= R40937.10;
xMBParam_CENTR_Z5_ON:= R40937.11;


(* ###################################################################### *)
xMB_Z3_Tryb_Zakr:= R40940.0;
xMB_Z4_Tryb_Zakr:= R40940.1;
xMB_Z3_Tryb_Cofania:= R40940.2;
xMB_Z4_Tryb_Cofania:= R40940.3;
xMB_Z3_Obrot_PobNakr:= R40940.4;
xMB_Z4_Obrot_PobNakr:= R40940.5;
xMB_Z3_Obrot_OpDoOpak:= R40940.6;
xMB_Z4_Obrot_OpDoOpak:= R40940.7;
xMB_Z3_Cof_Po_Zakr:= R40940.8;
xMB_Z4_Cof_Po_Zakr:= R40940.9;
xMB_Z3_Wst_Zakr:= R40940.10;
xMB_Z4_Wst_Zakr:= R40940.11;
xMB_Z3_PracaBezNakr:= R40940.12;
xMB_Z4_PracaBezNakr:= R40940.13;
xMB_Nakr_VelConst_Z34:= R40940.14;
xMB_Opak_VelConst_Z34:= R40940.15;


(* ###################################################################### *)
(*xMB_Sortownik_ON_3:= R41780.0;*)
*)
*)
(* ###################################################################### *)
(* ###################################################################### *)
