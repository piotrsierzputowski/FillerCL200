# Filler CL200

Program PLC modułu napełniania linii CL200: dwa fillery (FL1 i FL2), każdy z 32 dyszami, własnym zbiornikiem i własnym sterownikiem. W produkcji pracuje jeden filler naraz, drugi może w tym czasie być myty, odpowietrzany lub opróżniany.

Stan opisu: 28.12.2026, `main`. Kod się kompiluje, ale zmian od 14.12.2026 nie sprawdzono jeszcze na maszynie. Testy do wykonania: [testy_na_maszynie.md](docs/testy_na_maszynie.md).

## Repozytorium

| Miejsce | Zawartość |
|---|---|
| `fl1_unilever_CL200/` | Projekt Machine Expert FL1 |
| `fl2_unilever_CL200/` | Projekt Machine Expert FL2 |
| `docs/` | Analizy, rejestr zmian HMI, lista testów, mapa rejestrów |
| `tools/fl_sync.py` | Pilnuje, żeby wspólny kod FL1 i FL2 był taki sam |
| `def.sqlite` | Baza receptur |
| `Lista_zadan_Filler_CL200.md` | Pierwotna lista zadań (aktualna jest na mondayu) |

Gałęzie:
- **`main`**: program na maszynę.
- **`twin-simulation`**: `main` plus modele do symulacji bez maszyny. **Nie wgrywać na maszynę.**

Konfiguracja HMI (UniTouch) jest w osobnym repozytorium.

## Sprzęt

Machine Expert 2.6.1, sterownik TM262M35MESS8T w każdym fillerze.

| Element | FL1 | FL2 |
|---|---|---|
| Sterownik, sieć urządzeń (`Ethernet_2`) | 172.16.111.231 | 172.16.111.232 |
| Sterownik, moduł TMSES4 | 172.16.211.231 | 172.16.211.232 |
| Osie Sercos: N1 (dysze góra/dół), P1 (dysze w poziomie) | tak | tak |
| Wyspy Festo CPX (dysze, zawory, czujniki) | .81, .82, .93 | .83, .84, .94 |
| Przepływomierze Dosimass, IO-Link przez 4 × Turck FEN20 | .120–.123 | .130–.133 |
| Centrownik: siłowniki i czujniki | tak | steruje nim przez FL1 |
| Napędy PSE centrownika L/M/R | .111–.113 | – |
| Rotatory 1–4 (Sercos), PSE rotatora, 2 pompy próżni (CANopen) | tak (PSE: .110) | – |

Skrócone adresy należą do sieci 172.16.111.x.

## Taski

| Task | Okres | Priorytet | Co robi |
|---|---|---|---|
| Fastest | 2 ms | 0 | Dozowanie: otwieranie i zamykanie dysz, liczniki (`worker_flowmeter`) |
| Faster | 4 ms | 1 | Rynienka, centrownik, uszczelnienie dysz do mycia, wydajność |
| TASK_SR_MainMachine | 4 ms | 2 | Wejścia i wyjścia, osie, sekwencja dozowania (`MOTIONS_MAIN`) |
| Fast | 15 ms | 4 | Sygnały cyklu z MC (`worker_mc_filler`) |
| MAST | 15 ms | 15 | Wymiana Ethernet/IP z MC, PackML, zbiornik, mycie, inicjalizacja |
| ETH_CHG | 30 ms | 26 | Dane do PDP i drugiego fillera |
| Task_Modbus | 100 ms | 27 | HMI, alarmy, PSE, OPC UA, PackOS |

Niższy numer oznacza wyższy priorytet.

## Najważniejsze programy

| Program | Rola |
|---|---|
| `worker_Filler_PackML_U2` | Stany i tryby PackML |
| `worker_mcMode` | Przebieg jednego napełnienia: gotowość, start, wynik dla MC |
| `MOTIONS_DOSING`, `FB_FILLER` | Sekwencja ruchów i dozowania |
| `MOTIONS_P1_GUARD` | Blokada kolizji osi P1 obu fillerów |
| `POU_Tank_Main` | Zbiornik, zawory, ciśnienie, mycie, odpowietrzanie, opróżnianie |
| `MAN_INIT` | Inicjalizacja i bazowanie osi |
| `worker_safety` | Stan bezpieczeństwa z PDP |
| `worker_line_config` | Adresy IP, flagi symulacji, warianty zaworów |
| `worker_station` | Kod, który istnieje tylko w jednym fillerze |

## Cykl napełniania

1. MC ustawia `Start[0]`. Filler sprawdza poziom i ciśnienie w zbiorniku, cofa rynienkę i zamyka centrownik.
2. Dysze (N1) zjeżdżają do pozycji dozowania i filler zgłasza `Done[0]`.
3. Trwa dozowanie. Dysze mogą się w tym czasie podnosić. Każda dysza zamyka się osobno po osiągnięciu dawki.
4. Dysze wracają do góry i centrownik się otwiera. Wtedy `xSafeToMoveCarriers` = 1 i MC może ruszyć wózkami.
5. Filler wpisuje wynik każdej z 32 pozycji (`ProductOk`). Po `Start[1]` odpowiada `Done[1]`, a po `Start[2]` odpowiada `Done[2]`.
6. MC zdejmuje wszystkie sygnały `Start`, filler kasuje `Done` i czeka na następny cykl.

Pierwszy cykl po starcie wymaga potwierdzenia na HMI. Skróty cyklu (ruchy na zakładkę) są w programie, ale wyłączone w recepturach: [FIL-02](docs/FIL-02_budzet_cyklu.md).

## Tryby pracy

Tryb wybiera się na HMI („Dosing mode Filler 1/2”), osobno dla każdego fillera. Wartości dla obu przyjmuje FL1 i przekazuje je do FL2.

| Tryb na HMI | Wartość z HMI | Tryb PackML | Co uruchamia Start |
|---|---|---|---|
| Production | 0 | 1 Production | Napełnianie |
| Cleaning | 1 | 5 Cleaning | Mycie automatyczne (CIP) |
| Venting | 2 | 6 Venting | Odpowietrzanie |
| Stop | 3 | 3 Manual | Nic |
| Emptying | 4 | 7 Emptying | Opróżnianie zbiornika |

- **Zmiana trybu** przerywa pracę (Abort). Potem potrzebny jest Reset, a następnie Start.
- **Reset** sprawdza powietrze, bazuje osie i przechodzi do Idle.
- **Start z HMI** działa we wszystkich trybach poza Stop. Start z linii uruchamia tylko produkcję.
- **Koniec** mycia, odpowietrzania lub opróżniania zatrzymuje PackML (Stopped).
- **Oba fillery w trybie Production naraz** dają alarm przy Resecie.

Opis mycia i opróżniania: [FIL-50](docs/FIL-50_sekwencje_mycia.md). Odpowietrzanie: [FIL-53b](docs/FIL-53b_odpowietrzanie.md).

## Interfejsy

| Partner | Połączenie | Co przechodzi | Gdzie w kodzie |
|---|---|---|---|
| MC (multicarrier) | Ethernet/IP | Start/Done, zgoda na ruch wózków, `ProductOk`, komendy i stany PackML | `work_ethIP_mc_in`, `work_ethIP_mc_out` |
| PDP | Zmienne sieciowe UDP: lista 35 (FL1) i 45 (FL2) do PDP, 53 i 54 z PDP | Stan bezpieczeństwa, czujnik HH zbiornika, stan fillera | `WORK_ETH_CHG`, `worker_Filler_mapping`, `worker_safety` |
| Drugi filler | Zmienne sieciowe UDP: lista 37 (FL1 → FL2) i 47 (FL2 → FL1) | Pozycja P1, centrownik, tryby, licznik życia | `WORK_ETH_CHG`, `worker_station` |
| OUT | Zmienne sieciowe UDP: lista 34 i 72, tylko FL1 | Komendy do OUT i stan OUT | `WORK_ETH_CHG` |
| HMI UniTouch | Modbus TCP, rejestry %MW; teksty alarmów przez TCP, port 2002 | Komendy, parametry, stany, alarmy | folder `MODBUS`, `PRESSURE_TANK/TANK_MODBUS` |
| Systemy nadrzędne | OPC UA | Stan PackML, statystyki dozowania | `worker_OpcUA`, `worker_DosingOpcUA`, `worker_UAData` |
| Stacja CIP | **Brak prawdziwego połączenia**, sygnały symuluje `worker_MES_Sim` | Etapy mycia | `worker_CIP_Comm`, [FIL-55](docs/FIL-55_sygnaly_CIP.md) |

Najważniejsze słowa w wymianie z MC (z fillera):

| Słowo | Zawartość |
|---|---|
| QW3, QW4 | Tryb i stan PackML |
| QW5.8–5.10 | `Done[0..2]` |
| QW5.11 | `xSafeToMoveCarriers` |
| QW9–QW12 | `ProductOk` pozycji 1–32 (1 = OK, 2 = NOK, 3 = bez produktu) |
| QW13 | Tryb fillera 0–3; Emptying jest wysyłany jako 3 |

Z MC: `Start[0..2]` w IW8.0–8.2, komendy PackML w IW3.0–3.3.

Rejestry HMI: [Modbus_rejestry.md](docs/Modbus_rejestry.md). Adres w UniTouch to 400001 + numer %MW − offset węzła. Zmiany dotyczące HMI: [HMI_zmiany.md](docs/HMI_zmiany.md).

## Wprowadzanie zmian

Oba projekty mają wspólny kod, a różnić się mogą tylko pliki z listy `tools/fl_sync_wyjatki.txt`.

1. Zmień kod w jednym projekcie, zwykle FL1.
2. Przenieś zmianę do drugiego: `python tools/fl_sync.py przenies`.
3. Otwórz drugi projekt ponownie i skompiluj oba.
4. Sprawdź zgodność: `python tools/fl_sync.py sprawdz`.
5. Jeśli zmiana wymaga testu, dopisz go do `docs/testy_na_maszynie.md`. Jeśli dotyczy HMI, dopisz ją do `docs/HMI_zmiany.md`.

Na nowym komputerze wykonaj raz `python tools/fl_sync.py instaluj`. Kontrola uruchomi się wtedy przed każdym `git push`. Szczegóły: [FIL-30b](docs/FIL-30b_wspolny_kod.md).

Nie zmieniaj plików na dysku, gdy projekt jest otwarty w Machine Expert: program może skompilować część starego kodu.

## Uruchomienie na maszynie

1. Otwórz projekty z gałęzi `main` i skompiluj.
2. Wgraj **oba** programy razem, bo wymieniają między sobą dane.
3. Wgraj na panel aktualną konfigurację HMI.
4. Przejdź rozdział 0 w [testy_na_maszynie.md](docs/testy_na_maszynie.md), potem kolejne rozdziały.

**Przed pierwszym ruchem:**
- Brakuje poprawki A do zgody na ruch wózków. Trzeba ją wdrożyć przed pierwszą pracą z MC: [FIL-29](docs/FIL-29_bezpieczenstwo.md).
- Mycia nie uruchamiać z prawdziwym CIP, dopóki etapy mycia pochodzą z symulacji.
- Zdecydować, czy `machine.config.factorySim` ma zostać włączone.

## Dokumentacja

| Temat | Dokument |
|---|---|
| Testy na maszynie | [testy_na_maszynie.md](docs/testy_na_maszynie.md) |
| Bezpieczeństwo | [FIL-29](docs/FIL-29_bezpieczenstwo.md) |
| Czas cyklu | [FIL-02](docs/FIL-02_budzet_cyklu.md) |
| Alarmy i ostrzeżenia | [FIL-52](docs/FIL-52_spis_alarmow.md) |
| Parametry i receptury | [FIL-47a](docs/FIL-47a_klasyfikacja_parametrow.md) |
| Przepływomierze IO-Link | [FIL-69](docs/FIL-69_przeplywomierze_IO-Link.md) |
| Nazewnictwo (propozycja) | [FIL-14](docs/FIL-14_nazewnictwo.md) |
| Symulacja | `docs/symulacja_produkcji/INSTRUKCJA.md` na gałęzi `twin-simulation` |
