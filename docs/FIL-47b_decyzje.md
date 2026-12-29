# FIL-47b: parametry do decyzji

Aktualizacja klasyfikacji z [FIL-47a](FIL-47a_klasyfikacja_parametrow.md). Stan: 29.12.2026, kod `main`, `HMI config/menu.xml`, receptury z `def.sqlite` (7) i `L7_fl.sqlite` (28). Niczego jeszcze nie zmieniono.

## Najważniejsze wnioski

1. **17 parametrów widocznych na HMI nic nie robi.** PLC ich nie czyta albo czyta i nigdzie nie używa. Można je ukryć bez wpływu na maszynę.
2. **Podziału na „receptura” i „globalne” z FIL-47a nie należy wdrażać.** Powstał na 5 recepturach. W bazie L7 z 28 recepturami 31 z 50 parametrów uznanych za globalne ma różne wartości, np. przyspieszenia dysz i minimalny poziom zbiornika.
3. **Tryb pracy jest zapisany w recepturze.** W bazie L7 tryb Production ma tylko 2 z 28 receptur, i to na każdym fillerze. Zmiana trybu przerywa pracę fillera (Abort), więc wczytanie receptury może go zatrzymać albo przełączyć na mycie.

## Decyzje

| Nr | Pytanie | Propozycja |
|---|---|---|
| D1 | Ukryć 17 parametrów bez działania (tabela A)? | Tak |
| D2 | Co z 6 przełącznikami, które działają, ale prawie zawsze mają tę samą wartość (tabela B)? | 3 ukryć, 3 zostawić |
| D3 | Usunąć z PLC zmienne i kod po parametrach z tabeli A? | Tak, po D1 |
| D4 | Wyjąć tryby pracy z receptury (tabela C)? | Tak, ale najpierw pytanie do osoby od UniTouch |
| D5 | Przenosić parametry „globalne” poza recepturę? | Nie, zostają w recepturze |
| D6 | Korekty dysz 1–32 (K1): receptura czy filler? | Zostają w recepturze. W bazie L7 niezerowych jest 9 z 1792 wartości |
| D7 | Usuwać zbędne kolumny z bazy receptur? | Nie. Nie przeszkadzają, a usuwanie grozi utratą danych |

Przy tych odpowiedziach zmian jest dużo mniej niż w opisie zadania: bez migracji receptur i bez nowych struktur parametrów w PLC.

## A. Widoczne na HMI, bez działania w PLC (17)

| Nazwa na HMI | Menu | FL | Adres | Dlaczego nie działa |
|---|---|---|---|---|
| Operation of flowmeters by plc | Dosing | FL1, FL2 | `[FLn]400949.0` | brak zmiennej |
| Nozzles number before | Dosing | FL1 | `[DOS1]400156` | nieużywana |
| Nozzles number after | Dosing | FL1 | `[DOS1]400149` | brak zmiennej |
| Sequential nozzles opening - time difference | Dosing | FL1 | `[DOS1]400148` | brak zmiennej |
| Nozzle closure mode | Nozzles | FL1, FL2 | `[FLn]400100.7` | nieużywana |
| Synchronization of filling nozzles and pump | Nozzles | FL1, FL2 | `[FLn]400100.10` | nieużywana |
| Nozzles positioning time limit | Nozzles | FL1, FL2 | `[FLn]400108` | przeliczana, nieużywana |
| Nozzles start delay relative to positioner **[mm]** | Centering device | FL1, FL2 | `[FLn]400212` | przeliczana, nieużywana. Ten sam parametr w sekundach działa |
| **Maximum medium level in tank** | Pressure tank | FL1, FL2 | `[PTANKn]400126` | przeliczana, nieużywana |
| Dosing speed | Pressure tank | FL1, FL2 | `[PTANKn]400115` | nieużywana |
| Delay of closing valves after emptying the tank | Pressure tank | FL1, FL2 | `[PTANKn]400123` | nieużywana |
| Cycles number after emptying the tank | Pressure tank | FL1, FL2 | `[PTANKn]400114` | licznik nigdy nie maleje, więc warunek się nie spełnia |
| Maximal working time of the pump: h, min, s (3 parametry) | Pressure tank | FL1, FL2 | `[PTANKn]400101–400103` | przeliczane, nieużywane |
| Feeding source | Pressure tank, także w Mechanical settings | FL1, FL2 | `[PTANKn]400100.1` | PLC nie czyta tego bitu |
| Time after emptying | Tank emptying | FL2 | `[PTANK2]400128` | nieużywana |

- **Maximum medium level in tank** wygląda na zabezpieczenie, ale nim nie jest. Przed przepełnieniem chronią czujnik HH i próg 99 %.
- Przy okazji do usunięcia: dwa ukryte wpisy „Nozzles number before” na `[DOS1]400155` i `[DOS2]400155`. Pod tym adresem działa „First cycle dose deficiency”, więc ukryty wpis może nadpisać jego wartość. Trzeba sprawdzić, czy UniTouch wysyła też wpisy ukryte.

## B. Działają, ale prawie zawsze mają tę samą wartość (6)

| Nazwa na HMI | Wartość w 28 recepturach | Co robi | Propozycja |
|---|---|---|---|
| Machine operation mode | On | Off wyłącza filler | ukryć, stała On w PLC |
| Filling cycle delay | 0 | opóźnia każde dozowanie | ukryć, stała 0 w PLC |
| Nozzles operation mode | With motion | „Without motion” pozwala ręcznie ruszyć rynienką przy dowolnej pozycji dysz | ukryć, stała With motion w PLC |
| Centering device | On | Off wyłącza centrownik w cyklu | zostawić na uruchomienie |
| Leak detection error | Off | przeciek jako alarm zamiast ostrzeżenia | zostawić |
| Correction active | różna (On w 51 z 56 wartości) | automatyczna korekta Bürkertów | zostawić |

## C. Tryby zapisane w recepturze (4)

| Nazwa na HMI | Wartości w bazie L7 | Skutek wczytania receptury |
|---|---|---|
| Dosing mode Filler 1 / 2 | FL1: Production 2, Cleaning 15, Venting 3, Stop 8. FL2: 2, 12, 4, 10 | zmiana trybu fillera |
| Pressure tank operation mode | 0, 1, 2 | zmiana trybu zbiornika |
| Fluid filling with flowmeters | On, w 5 wartościach Off | włączenie lub wyłączenie dozowania |
| Test cycles only | Off, w 8 wartościach On | skrócone odpowietrzanie |

**Pytanie do osoby od UniTouch:** czy parametr może być zapisywany w PLC, ale nie w recepturze i bez wysyłania przy jej wczytaniu? Jeśli nie, zostaje rozwiązanie po stronie PLC, do osobnego uzgodnienia.

## Kolejność prac

1. HMI: ukryć tabelę A i trzy pozycje z tabeli B, usunąć dwa wpisy z `400155`. Zmianę można łatwo cofnąć.
2. PLC, FL1 = FL2: trzy stałe z tabeli B i usunięcie martwych zmiennych z tabeli A.
3. Test: wczytać kilka receptur i porównać wartości w PLC przed zmianą i po niej.
4. Tryby pracy po odpowiedzi w sprawie UniTouch.
