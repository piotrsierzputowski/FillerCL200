# FIL-73: sygnał z MC o braku butelki

Propozycja do uzgodnienia z MC. Kod nie został zmieniony. Stan programu: FL1 = FL2, 29.12.2026.

**Status (29.12.2026): wstrzymane.** Pytania są zapisane dla ownera MC. Do czasu odpowiedzi nie robimy zmian w PLC, a decyzje po naszej stronie zostają otwarte.

**Cel:** MC przekazuje, na których z 32 pozycji nie ma butelki. Filler nie otwiera tam dysz, a pozostałe dysze dozują normalnie.

## Propozycja w skrócie

1. MC wysyła status 32 pozycji w **IW12–IW15**, po 2 bity na pozycję. Te słowa filler ma dziś wolne w obu liniach.
2. Dane są ważne od `Start[0]` do `Done[2]`. Filler zapamiętuje je raz, tuż przed zjazdem dysz.
3. Pominięta pozycja wraca do MC w `ProductOk` jako **3 (bez produktu)**. Dzisiejszy program nie wysyła tej wartości, więc MC musi ją obsłużyć.
4. Funkcję włącza opcja na HMI. Dopóki jest wyłączona, filler działa jak dziś.

## Pytania do MC

Słowa są nazwane od strony fillera: IW = z MC do fillera, QW = z fillera do MC.

### Brak butelki

1. Czy MC zna obecność butelki na każdej z 32 pozycji, zanim ustawi `Start[0]`? Z czego to wynika: z czujnika czy ze śledzenia produktu?
2. Czy słowa IW12–IW15 są wolne także po stronie MC, dla FL1 i dla FL2?
3. Czy pasuje kodowanie takie jak w `ProductOk`?

   | Wartość | Bity (starszy, młodszy) | Znaczenie |
   |---|---|---|
   | 0 | 00 | brak danych |
   | 1 | 01 | butelka jest, dozować |
   | 2 | 10 | butelka jest, ale zła: nie dozować |
   | 3 | 11 | brak butelki: nie dozować |

4. Czy MC będzie wysyłać wartość 2 (zła butelka)? Jeśli tak, w jakich przypadkach?
5. Czy kolejność pozycji może być taka sama jak w `ProductOk`? Pozycja 1 = dysza 1 = bity 0 i 1 pierwszego słowa, w każdym słowie 8 pozycji. Która to pozycja na wózkach względem `FirstCarrierNr` i `LastCarrierNr`?
6. Czy MC może wystawić status najpóźniej razem z `Start[0]` i numerami wózków, a potem nie zmieniać go do `Done[2]`?
7. Jaki status ma wrócić dla pominiętej pozycji: 3 (propozycja) czy 2 (NOK)? Co MC robi dziś z wartością 3?
8. Co MC robi, gdy cała partia jest pusta: pomija filler czy wysyła `Start[0]` ze wszystkimi pozycjami pustymi?

### Czas cyklu (FIL-02)

9. Ile trwa wymiana wózków: od `Done[2]` i `xSafeToMoveCarriers` do następnego `Start[0]`? Budżet zakłada 2,0 s.
10. Jaki jest RPI Ethernet/IP i jak szybko MC odpowiada na `Done[0]`, `Done[1]` i `Done[2]`?
11. Czy MC może ruszyć od razu po `xSafeToMoveCarriers`, bez czekania na `Done[2]`?

### Opróżnianie zbiornika (FIL-75)

12. Tryb fillera (QW13 na FL1, QW12 na FL2) ma dziś wartości 0–3. Opróżnianie ma numer 4, ale filler wysyła je jako 3 (Stop). Czy tak zostaje, czy MC chce dostawać 4?
13. W QW3 filler wysyła przy opróżnianiu tryb PackML 7. Czy MC przyjmuje tę wartość i jak na nią reaguje?

## Słowa w wymianie

| Słowo | Pozycje | FL1 dziś | FL2 dziś |
|---|---|---|---|
| IW12 | 1–8 | wolne | wolne |
| IW13 | 9–16 | wolne | wolne |
| IW14 | 17–24 | wolne | wolne |
| IW15 | 25–32 | wolne | wolne |

- „Wolne” znaczy, że program fillera nie używa tych słów. W konfiguracji Ethernet/IP są już przypisane do zmiennych, więc nie trzeba jej zmieniać.
- W rezerwie są IW17 i IW18, wolne w obu liniach. Wystarczą przy 1 bicie na pozycję, ale wtedy nie da się odróżnić „brak danych” od „butelka jest”.
- Wynik wraca jak dotąd w `ProductOk`: QW9–QW12 na FL1, QW7–QW10 na FL2.

## Proponowane działanie fillera

| Sytuacja | Zachowanie |
|---|---|
| Opcja wyłączona | Jak dziś, IW12–IW15 są pomijane |
| Wartość 1 | Dysza dozuje, wynik OK lub NOK |
| Wartość 2 lub 3 | Dysza się nie otwiera, wynik 3 |
| Opcja włączona, choć jedna wartość 0 | Filler nie zaczyna dozowania i zgłasza brak danych z MC |
| Wszystkie pozycje 2 lub 3 | Dysze nie zjeżdżają, filler od razu kończy cykl z wynikiem 3 |
| Utrata komunikacji w trakcie dozowania | Alarm komunikacji jak dziś. Status jest już zapamiętany, więc się nie zmieni |

Status jest odczytywany przy starcie fillera, czyli po potwierdzeniu pierwszego cyklu na HMI. Przy odpowietrzaniu, myciu i opróżnianiu jest pomijany.

## Co trzeba zmienić w PLC

Program ma już wyłącznik pojedynczej dyszy (`nozzleON`), ale samo jego użycie nie wystarczy:

1. **Wynik.** Wyłączona dysza zwraca dziś OK. Przy kontroli min/max oceniana jest jej dawka z poprzedniego cyklu. Trzeba wysyłać 3 (`worker_mcMode`).
2. **Za wczesny ruch dysz.** Gdy pominięte jest ponad 16 pozycji, filler od razu uznaje, że główny przepływ trwa, i może podnosić dysze, zanim pozostałe zaczną dozować. Wyłączone dysze trzeba wyjąć z tego liczenia (`FB_PLC_DOSING`, `iNozzleWC_Count`).
3. **Korekta Bürkertów.** Korekta liczy się po każdym cyklu z czasu otwarcia dyszy. Pominięta dysza ma czas z poprzedniego cyklu, więc jej korekta rosłaby lub malała bez dozowania. Takie dysze trzeba pominąć (`FB_POS_CORRECTION`).
4. **Zapamiętanie statusu.** `nozzleON` jest zapisywany w każdym obiegu, więc status musi być zatrzaśnięty na cały cykl (`worker_flowmeter`).
5. **HMI.** Opcja włączenia, ostrzeżenie o braku danych i podgląd pominiętych pozycji. Ekran dozowania pokazuje dla pominiętej dyszy dawkę z poprzedniego cyklu.

Bez zmian zostają: koniec cyklu (nie czeka na wyłączone dysze), statystyka dawek dyszy (liczy tylko wykonane dozowania) i wykrywanie przecieków.

**Do sprawdzenia na maszynie:** przy mniejszej liczbie dysz ciśnienie i przepływ na dyszę mogą być inne, więc dawka może się różnić.

## Decyzje po naszej stronie

1. Brak danych z MC: zatrzymać dozowanie (propozycja) czy dozować wszystkie pozycje jak dziś?
2. Cała partia pusta: pominąć zjazd dysz (propozycja) czy wykonać cykl bez dozowania?
3. Czy licznik cykli ma liczyć cykl bez dozowania?

## Testy po wdrożeniu

1. Brak jednej butelki w środku.
2. Brak kilku butelek, także na pozycjach 1 i 32.
3. Brak ponad 16 butelek: dysze nie podnoszą się przed początkiem dozowania.
4. Cała partia pusta, a po niej pełna.
5. Brak danych z MC i utrata komunikacji w trakcie cyklu.
6. Ważenie sąsiednich butelek przy 32, 16 i 4 dozujących dyszach.
7. Kilkanaście cykli z tą samą pustą pozycją: korekta Bürkerta tej dyszy się nie zmienia.
