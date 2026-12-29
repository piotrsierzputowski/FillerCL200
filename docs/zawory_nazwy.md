# Nazwy zaworów: stare litery i nowe numery

Od 29.12.2026 zawory mają numery V. W PLC obok numeru zostaje stara litera, np. `vA_MainInletValve` → `vA_V1_MainInletValve`. FL1 i FL2 mają te same nazwy.

| Litera | Numer | Zawór | Blok w `machine` | Wyjście w `machine.io.out` |
|---|---|---|---|---|
| A | V1 | wlot główny zbiornika | `vA_V1_MainInletValve` | `A_V1_MainInletValve` |
| T | V2 | zasilanie CIP kul myjących | `vT_V2_CIPValve` | `T_V2_CIP_Valve` |
| F | V4 | spust dna zbiornika | `vF_V4_TankDrainValve` | `F_V4_TankDrainValve` |
| U | V5 | dopuszczanie powietrza do zbiornika | – | `U_V5_AirpressureFeedingBuffertank` |
| D | V6 | spust przyłącza wlotowego | `vD_V6_inletDrainValve` | `D_V6_InletDrainValve` |
| K | V9 | przemywanie | `vK_V9_cleaningValve` | `K_V9_cleaningValve` |
| J1 | V10 | spust kolektora pod dyszami 1–16 | `vJ1_V10_collectorDrainValve` | `J1_V10_CollectorDrainValve` |
| J2 | V11 | spust kolektora pod dyszami 17–32 | `vJ2_V11_collectorDrainValve` | `J2_V11_CollectorDrainValve` |
| N | V25 | zbiornik → rozdzielacz dysz | `vN_V25_ManifoldValve` | `N_V25_ManifoldValve` |
| O | V26 | spust rozdzielacza, dysze 1–8 | `vO_V26_ManifoldValve` | `O_V26_Manifold_1_8_DrainValve` |
| P | V27 | spust rozdzielacza, dysze 9–16 | `vP_V27_ManifoldValve` | `P_V27_Manifold_9_16_DrainValve` |
| R | V28 | spust rozdzielacza, dysze 17–24 | `vR_V28_ManifoldValve` | `R_V28_Manifold_17_24_DrainValve` |
| S | V29 | spust rozdzielacza, dysze 25–32 | `vS_V29_ManifoldValve` | `S_V29_Manifold_25_32_DrainValve` |
| Y | V31 | płukanie kolektora, dysze 1–16 | `vY_V31_RinsingCollectorValve` | `Y_V31_RinsingValve` |
| Z | V32 | płukanie kolektora, dysze 17–32 | `vZ_V32_RinsingCollectorValve` | `Z_V32_RinsingValve` |
| M | V101 | proporcjonalny, upuszczanie powietrza ze zbiornika | – | `iM_V101_AdjValvePressureControl` (GVL_MachineGeneral) |

## Zasady

- Numer stoi zaraz za literą: `vA_V1_…`, `xMBRun_ManifoldValve_N_V25`, `xTank_MBErr_ManifoldValve_N_V25_O`.
- Numer mają zawory, ich krańcówki i wyjścia, bity ręczne i stany dla HMI, alarmy krańcówek oraz `enableValveT_V2`, `valveA_V1_prod_mode` i `valveF_V4_venting_mode`.
- Adresy Modbus się nie zmieniły.
- Alarmy krańcówek zaworu F nazywały się `xTank_MBErr_TankDrainValve_I_O/_C`. Teraz to `xTank_MBErr_TankDrainValve_F_V4_O/_C`.
- Bez numeru zostały: nazwy kroków sekwencji (np. `OPEN_MANIFOLD_O`), komentarze, parametry czasu i ciśnienia (np. `wMB_TimeON_AirpressureFeedingBuffertank_S`), teksty alarmów wysyłane do PackOS i nieużywane zmienne zaworów, których już nie ma.
- Starsze dokumenty w `docs/` używają starych nazw. Zawór można w nich znaleźć po literze.
