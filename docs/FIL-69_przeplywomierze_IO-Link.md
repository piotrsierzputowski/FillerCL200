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

## Co zrobić w Machine Expert (FL1 i FL2)

1. Zainstaluj plik EDS modułu (Turck: `FEN20_ETHERNETIP.zip`, strona produktu 200011348).
2. Dodaj 4 moduły pod `EtherNet_IP_Scanner` i nadaj im adresy IP.
3. Połączenie **Exclusive Owner**: wejście 103 (344 bajty), wyjście 104 (260 bajtów), konfiguracja 106 (146 bajtów). Mniejsze połączenia (4, 6, 8 bajtów na port) nie wystarczą, bo Dosimass wysyła 18 bajtów.
4. Porty 1–8: tryb IO-Link, „Mapping PDIN” = **Direct**.
5. Wejścia po utracie komunikacji mają się **zerować**. Zachowanie ostatniej wartości ukryłoby awarię.
6. W mapowaniu I/O włącz stałe odświeżanie zmiennych (Always update variables), bo program czyta wejścia przez wskaźnik.
7. Wpisz adresy pierwszych bajtów wejść w `worker_flowIOL` (przykład jest na początku programu): `pbyFlowIOL[1..4]` i `xFlowIOL_ModuleOk[1..4]`.

Bez kroku 7 program się kompiluje i nic nie odczytuje.

## Dane z przepływomierza (18 bajtów, najstarszy bajt pierwszy)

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

Źródła: Turck FEN20-8IOL Instructions for Use V01.00, Endress+Hauser SD03250D i TI01785D.
