# FIL-69: przepływomierze po IO-Link (Turck FEN20-8IOL)

## Sprzęt według schematu 4172_FILLER_1V1 (FL1)

| Moduł | Strona | Dysze | Port IO-Link n |
|---|---|---|---|
| 315A1 | 315 | 1–8 | dysza n |
| 325A1 | 325 | 9–16 | dysza n + 8 |
| 335A1 | 335 | 17–24 | dysza n + 16 |
| 345A1 | 345 | 25–32 | dysza n + 24 |

- Przepływomierz: Endress+Hauser Dosimass `D8AB15-BTDFAABISAFTSHA1`. Wyjście `FA` = IO-Link i jedno wyjście impulsowe. Impulsy (pin 6) idą do kart HSC, IO-Link (pin 7, C/Q) do modułu Turck.
- Schemat obejmuje FL1. Numerację modułów i adresy FL2 trzeba potwierdzić.
- Moduł Turck: `FEN20-8IOL`, nr 200011348, EtherNet/IP.

## Konfiguracja w Machine Expert

Stan po dodaniu modułów (22.12.2026), sprawdzony w plikach projektu:

| Moduł | Dysze | IP FL1 | IP FL2 |
|---|---|---|---|
| `FEN20_8IOL_FT1_8` | 1–8 | 172.16.111.120 | 172.16.111.130 |
| `FEN20_8IOL_FT9_16` | 9–16 | 172.16.111.121 | 172.16.111.131 |
| `FEN20_8IOL_FT17_24` | 17–24 | 172.16.111.122 | 172.16.111.132 |
| `FEN20_8IOL_FT25_32` | 25–32 | 172.16.111.123 | 172.16.111.133 |

- Połączenie Exclusive Owner: wejście 103 (344 bajty), wyjście 104 (260 bajtów), konfiguracja 106 (146 bajtów).
- Porty: IO-Link bez sprawdzania typu urządzenia, „Mapping PDIN” = **Swap 16 bit** (domyślne z EDS). Program jest napisany pod to ustawienie, nie zmieniaj go.

Do zrobienia w FL1 i FL2:

1. W każdym module, zakładka mapowania I/O: pierwsze słowo wejść (`Input Exclusive Owner`, pierwszy wiersz) = `IwFlowIOL_1` (dysze 1–8), `IwFlowIOL_2` (9–16), `IwFlowIOL_3` (17–24), `IwFlowIOL_4` (25–32).
2. W tej samej zakładce „Always update variables” = **Enabled 2 (always in bus cycle task)**. Bez tego odświeża się tylko pierwsze słowo.
3. W `worker_flowIOL` odkomentuj 4 linie `pbyFlowIOL[1..4]`.

Bez tych kroków program się kompiluje i nic nie odczytuje.

## Dane z przepływomierza (18 bajtów, najstarszy bajt pierwszy)

Kolejność przed zamianą w module. Przy „Swap 16 bit” bajty w każdym słowie są zamienione (status jest w bajcie 17).

| Bajty | Wartość | Jednostka |
|---|---|---|
| 0–3 | natężenie przepływu (REAL) | kg/s |
| 4–7 | gęstość (REAL) | kg/m³ |
| 8–11 | temperatura (REAL) | °C |
| 12–15 | totalizer 1 (REAL) | kg |
| 16 | status urządzenia | 128 = dobry, 36/37 = awaria |
| 17 | sygnały przełączające | nieużywane |

W ramce 103: bajty 0–1 status modułu, 2–3 wejścia, 4–5 ważność danych (DVS), od bajtu 6 po 32 bajty na port.

## Program

- `TASK_FLOWMETER/worker_flowIOL` (MAST), dane w `GVL_FlowIOL.flowIOL[1..32]`.
- Ostrzeżenie o gęstości: wartość poniżej progu przez 3 s dozowania (`timFlowIOL_LowDensity`), sumowane przez kolejne cykle. Jedna dobra wartość podczas dozowania zeruje czas.
- Porównanie tylko, gdy `fillerMachine.dosingModule.state.inCycle`, poza myciem, odpowietrzaniem i opróżnianiem.
- Ostrzeżenie o komunikacji: brak ważnych danych przez 10 s (`timFlowIOL_NoComm`), tylko przy progu > 0.
- Dozowanie nie korzysta z tych danych, nadal liczy impulsy.

## Sprawdzenie po podłączeniu

- Gęstość wody około 998 g/l przy 20 °C. Wartości bezsensowne oznaczają złe „Mapping PDIN” albo zły adres.
- Odłączenie jednego przewodu: `xComm` = FALSE tylko dla tej dyszy.
- Odłączenie kabla Ethernet modułu: `xFlowIOL_ModuleOk` = FALSE. Warunek `Status <> 4` jest wzięty z `worker_festo_io` i trzeba go potwierdzić na maszynie.

Źródła: Turck FEN20-8IOL Instructions for Use V01.00, Endress+Hauser SD03250D i TI01785D.
