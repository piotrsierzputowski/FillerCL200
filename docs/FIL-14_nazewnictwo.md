# FIL-14: konwencja nazewnictwa w PLC (propozycja)

Stan: 28.12.2026. **Do konsultacji z właścicielami pozostałych modułów linii.** Nic nie zostało zmienione w kodzie.

## O co prosimy

Chcemy, żeby moduły linii używały tych samych zasad nazw, przede wszystkim w sygnałach wymienianych między sterownikami. Prosimy o odpowiedź na pytania 1–5 na końcu.

## Zakres

- Zasady dotyczą **nowych** programów, bloków i zmiennych.
- Istniejących nazw nie zmieniamy hurtem. Można je poprawić przy okazji większej przebudowy danego programu.
- Nazwy sygnałów między modułami zmienia się tylko po uzgodnieniu obu stron.

## Dlaczego

Tak wygląda dziś kod fillera FL1:

| Element | Stan |
|---|---|
| Programy (150) | `worker_` 57, `MB_` 17, `WORK_` 15, `MOTIONS_` 15, `MAN_` 12, `POU_` 8, `work_` 3, inne 23 |
| Bloki funkcyjne (62) | `FB_` 59, inne 3 |
| Struktury (181) | `ST_` tylko 5, reszta bez przedrostka |
| Typy wyliczeniowe (33) | `E_` 19, reszta różnie (`ET_`, `EN_`, `_enum`, `_typ`) |
| Listy zmiennych globalnych (60) | `GV_` 31, `GVL_` 27, inne 2 |
| Zmienne | `x` ma ok. 80 % zmiennych BOOL, `w` ok. 90 % WORD, `r` ok. 60 % REAL. Liczby całkowite są nazywane różnie |

## Propozycja

Za podstawę bierzemy to, czego w kodzie jest już najwięcej.

### Obiekty

| Element | Zasada | Przykład |
|---|---|---|
| Program wywoływany z taska | `POU_` | `POU_Main` |
| Pozostałe programy | `worker_` | `worker_tank_valves` |
| Programy obsługi HMI | `MB_` | `MB_REFRESH` |
| Programy osi | `MOTIONS_` | `MOTIONS_DOSING` |
| Ruchy ręczne | `MAN_` | `MAN_INIT` |
| Blok funkcyjny | `FB_` | `FB_FILLER` |
| Funkcja | `FC_` | `FC_ScaleAnalog` |
| Struktura | `ST_` | `ST_SDI_In` |
| Typ wyliczeniowy | `E_` | `E_FillerStep` |
| Lista zmiennych globalnych | `GVL_` | `GVL_PackML` |

Nie używamy już w nowych nazwach: `WORK_`, `work_`, `GV_`, `ET_`, `EN_`, `_enum`, `_typ`.

### Zmienne

| Typ | Przedrostek | Przykład |
|---|---|---|
| BOOL | `x` | `xTankReady` |
| WORD | `w` | `wAlarmWord` |
| INT, DINT, UINT | `i`, `di`, `ui` | `diCycleCounter` |
| REAL, LREAL | `r`, `lr` | `rTankPressure` |
| TIME | `tim` | `timValveOpen` |
| Timery i zbocza | nazwa typu | `TON_ValveOpen`, `R_TRIG_Start` |
| Instancja innego bloku | `fb` | `fbTankPressure` |
| Krok sekwencji | `distep_`, typ `E_…Step` | `distep_TankCleaning` |
| Stała | wielkie litery | `MAX_NR_NOZZLES` |

- **Jednostka:** w komentarzu przy deklaracji, np. `// [0.1 mm]`.
- **Wejścia i wyjścia fizyczne:** `IX_` i `QX_` dla nowych sygnałów mapowanych bezpośrednio. Sygnały w strukturach `machine.io.in` i `machine.io.out` zostają bez przedrostka.
- **Rejestry HMI:** `wMBPar_` parametry, `wMBRun_` i `wMBStop_` komendy, `wMB_State` stany, `wMBErr` alarmy. Te nazwy już obowiązują: [Modbus_rejestry.md](Modbus_rejestry.md).

### Sygnały między modułami

| Zasada | Przykład |
|---|---|
| `ETH_<nadawca>To<odbiorca>_<sygnał>` | `ETH_FLToMC_FillingMode` |
| Skróty modułów pisane tak samo wszędzie: `FL1`, `FL2`, `MC`, `PDP`, `CAP1`, `CAP2`, `CDP`, `OUT` | dziś jest i `FL`, i `Fl`, i `Filler` |
| `FL` oznacza kod wspólny obu fillerów, `FL1` i `FL2` konkretny filler | `ETH_FLToMC`, `ETH_FL1ToFL2` |
| Ten sam sygnał ma tę samą nazwę po obu stronach | |

### Język

Nazwy, komentarze i kroki sekwencji po angielsku. Dokumentacja i opisy commitów po polsku.

## Pytania do właścicieli modułów

1. Czy macie już własną konwencję, którą powinniśmy przyjąć zamiast tej?
2. Czy zgadzacie się na wspólny wzór nazw sygnałów `ETH_<nadawca>To<odbiorca>_<sygnał>`?
3. Czy skróty modułów z tabeli są właściwe?
4. Czy zostawiamy przedrostki typów (`x`, `w`, `r`), czy z nich rezygnujemy?
5. Czy angielski w nazwach i komentarzach pasuje wszystkim?

## Odpowiedzi

| Moduł | Osoba | Zgoda / uwagi | Data |
|---|---|---|---|
| MC | | | |
| PDP | | | |
| CAP1, CAP2 | | | |
| CDP | | | |
| OUT | | | |

Po zebraniu odpowiedzi ustalone zasady trafią do [README](../README.md), a FIL-14 zostanie zamknięte.
