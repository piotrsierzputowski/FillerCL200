# Lista kontrolna: zamknięcie FIL-57 i FIL-39c (symulacja)

Stan na 29.12.2026, gałąź `twin-simulation`. Uruchomienie symulacji: [INSTRUKCJA.md](INSTRUKCJA.md).

## 1. Kryteria zadań a stan

| Zadanie | Kryterium z monday | Stan | Czego brakuje |
|---|---|---|---|
| FIL-57 | Pełny cykl produkcji z MC (model) uruchomiony z HMI | Testy B i C OK na FL1 i FL2 | – |
| FIL-57 | Poprawny ruch 3D | Test B7 OK na FL1 i FL2 | – |
| FIL-57 | Bez fałszywych alarmów | Testy B8 i C5 OK. Fałszywy alarm 131 usunięty | – |
| FIL-57 | Instrukcja aktualna | Opisuje oba fillery, Emptying i mycie (29.12.2026) | Potwierdzić opis testami D |
| FIL-57 | Utrata mostu i ponowne połączenie | Testy E OK na FL1 i FL2 (29.12.2026) | – |
| FIL-57 | Decyzja, czy kod symulacji trafia na `main` | Nie trafia, zostaje na `twin-simulation` (D1) | – |
| FIL-39c | Cykl fillera przechodzi na sterowniku bez maszyny | Przechodzi w symulatorze ME na FL1 i FL2, to wystarcza (D2) | – |
| FIL-39c (opis) | Jedna flaga symulacji na moduł | Są cztery: `twin_xSimInputs`, `twin_xSimAxes`, `twin_xSimMC`, `twin_xAlarmMask`; zostają cztery (D3) | – |

## 2. Testy

Wynik: OK / NOK i krótka uwaga. Testy B–D wykonać osobno dla FL1 i FL2. Produkcję uruchamiać na jednym fillerze naraz, bo każdy ma własny model MC.

### A. Przygotowanie

| Nr | Czynność | Oczekiwany wynik | FL1 | FL2 |
|---|---|---|---|---|
| A1 | Oba projekty w ME: symulacja, Login z pobraniem programu, Start. Uruchomić pośrednik i oba mosty | Pośrednik wypisuje `exchange FL1 <-> FL2: running`, panel PLC zielony dla obu | OK | OK |
| A2 | W panelu PLC każdego fillera: „Safety: wszystko OK”, „Wejścia z modelu”, „Osie symulowane”, „Maskuj komunikację”, „Model MC + interfejs MC” | Brak komunikatu „Brak twin_… w PLC” | OK | OK |
| A3 | Wczytać recepturę, skasować alarmy | Brak aktywnych alarmów | OK | OK, receptura wczytana o 15:14 |
| A4 | Online w ME: `CIP_CommOk` i `CIP_Inputs.CIP_Purge_ready` | Oba TRUE. Bez `CIP_Purge_ready` opróżnianie czeka na starcie bez alarmu | OK | OK |

### B. Produkcja

| Nr | Czynność | Oczekiwany wynik | FL1 | FL2 |
|---|---|---|---|---|
| B1 | Tryb Production, inicjalizacja z HMI | Osie zbazowane, PackML w Idle | OK | OK (uwaga 8) |
| B2 | Uruchomić zbiornik | Poziom rośnie do zadanego, ciśnienie równe zadanemu | OK | OK |
| B3 | Start z HMI, potwierdzić pytanie o pierwszy cykl, jeśli się pojawi | PackML w Execute | OK po poprawce modelu MC (uwaga 1) | OK |
| B4 | Co najmniej 10 cykli bez przerwy | Nośniki się zmieniają, żaden krok się nie zatrzymuje | OK, 96 partii | OK, 10 partii bez przerwy |
| B5 | Dawki na HMI | Wszystkie dysze blisko dawki zadanej | OK | OK |
| B6 | Obserwować odjazd nośników | Ruszają dopiero przy `xSafeToMoveCarriers` | OK | OK |
| B7 | Widok 3D „Na żywo z PLC” | Belka, centrownik z listwami, rynienka, zawory dysz i butelki zgodne z krokiem PLC | OK | OK |
| B8 | Lista alarmów po 10 cyklach | Brak alarmów i ostrzeżeń, których nie wywołał test | OK | OK |
| B9 | Stop z HMI, potem Reset i Start | Zatrzymanie do Stopped, produkcja rusza ponownie | OK | OK |

### Uwagi z testów 28.12.2026 (FL1, godz. 14:38–14:55)

1. PackML FL1 był przez całą produkcję w stanie Suspended. Filler przechodzi w Suspended, gdy MC nie zgłasza stanu Execute (`machine.state.suspendCondition`), a model MC (`worker_twinMC`) nie ustawia `ETH_PackMLToFl_MCpackMLState.execute`. To był brak w symulacji, nie w programie fillera. Poprawione w commicie 8907703 i sprawdzone o 15:15: Execute w czasie cykli, Held tylko przy pytaniu o pierwszy cykl.
2. Średni odstęp partii w symulacji to 8,6 s (7–10 s). Nie jest to pomiar wydajności maszyny.
3. Zmiana trybu na Emptying w trakcie produkcji dała Aborted. Po powrocie do Production, Reset i Start produkcja ruszyła.
4. Stara karta przeglądarki pytała o usuniętą zmienną `wMB_DrainWay`. Most odrzucił listę i nie wylogował ME, czyli poprawka z commita 767497f działa. Kartę trzeba odświeżyć.
5. Test B5 (dawki) i B7 (widok 3D) ocenione wzrokowo, pozostałe także na podstawie zapisu zmiennych z PLC.
6. Alarm 131 `HNozzleDriveSafetySensor` przy inicjalizacji FL1: o 15:15:19 i 15:18:42, za każdym razem druga próba przeszła. O 15:18:42 N1 stał w pozycji bezpiecznej (−100), a P1 był w ruchu. Prawdopodobna przyczyna leży w symulacji: `MOTIONS_MAIN_MFILL` najpierw zapisuje stan czujnika z napędu (0), a dopiero potem stan z modelu osi. `MAN_INIT` działa w innym zadaniu i może odczytać to chwilowe 0. Na maszynie jest jeden zapis, więc ten mechanizm tam nie występuje. Poprawione w commicie a4e2e9e, wgrane o 15:27–15:28. Potem 8 inicjalizacji bez alarmu 131 (FL1 5, FL2 3), w tym po jednej z pełnym ruchem P1 na każdym fillerze.
7. Wczytanie receptury ustawia też tryby fillerów (tu FL1 Venting, FL2 Cleaning). Po wczytaniu trzeba wybrać właściwy tryb.
8. FL2, próba o 15:18–15:21: trzy razy alarm 140 `OtherFillerInWrongPos` przy inicjalizacji. To blokada P1 (FIL-74): FL1 stał z P1 nad linią (8170), a potem nie był zbazowany. Przed inicjalizacją FL2 trzeba wycofać i zbazować FL1, np. przez tryb inny niż Production i Reset. Potem FL2 wykonał 3 partie, a po Stop, Reset i Start 10 partii bez przerwy i bez alarmu (15:21:41–15:23:55). Cykl FL2 trwa około 13 s, FL1 około 8,6 s; przyczyna niesprawdzona.
9. C1 na FL1 (29.12.2026, przed 07:55) był przed startem zapisu. W odczycie po E-stopie: Aborted, wyjścia zaworów dysz 0. Wynik według oceny użytkownika.
10. C5 na FL1 zrobiony w trakcie produkcji, nie na postoju: po zdjęciu maski doszedł tylko brak komunikacji z PDP (`wMBErr8` bit 6), a PackML przeszedł w Aborted.
11. C4 na FL1 (08:28): po wyłączeniu wymiany alarm 133 braku komunikacji z drugim fillerem i Aborted. Po włączeniu wymiany, skasowaniu alarmu i Reset FL1 doszedł do Idle. Alarm 133 nie był maskowany, bo przycisk „Wyłącz maskę” w C5 wyzerował maski. Samej blokady P1 (alarm 140) ta próba nie sprawdza: P1 stał już na pozycji docelowej, a blokada działa przy ruchu w stronę linii. Sprawdzić na FL2: „Maskuj komunikację” na obu fillerach, P1 wycofany, wymiana wyłączona, Reset w Production.
12. FL2, 29.12.2026, 08:30–08:36: C1 – Safety o 08:32:56, od razu Aborted i zamknięte zawory dysz; C2 i C3 zgodnie z listą. C5 zrobiony w trakcie produkcji: doszedł brak komunikacji z PDP (`wMBErr8` bit 6) i Aborted. C4: Reset był dopiero po ponownym włączeniu wymiany, więc inicjalizacja przeszła i alarm 140 nie miał kiedy się pojawić. Powtórzyć z Reset przy wyłączonej wymianie.
13. C4 na FL2, powtórka o 08:39: Reset przy wyłączonej wymianie przerwał inicjalizację alarmem 17 `DripTray` w kroku `CHECK_TRAY`, zanim P1 ruszył. FL2 dostaje czujnik rynienki z FL1 (`ETH_FL1ToFL2_TrayInOk`), więc bez wymiany nie dojdzie do ruchu P1 i alarmu 140. Blokadę P1 przy braku danych sprawdzić na FL1: „Maskuj komunikację” na FL1, P1 wycofany, wymiana wyłączona, Reset w Production.
14. Blokada P1 na FL1 (08:42:26): maska komunikacji włączona, wymiana wyłączona, P1 wycofany (120). Reset w Production przerwał inicjalizację alarmem 140 `OtherFillerInWrongPos`, P1 nie ruszył z miejsca.
15. E, 29.12.2026: most FL1 zatrzymany i uruchomiony (08:43:57–08:44:13) bez błędu portu, lista 254 zmiennych znaleziona przez nowy skrypt. Pośrednik wznowił pracę po ok. 10 s. FL1 wylogowany o 08:44:49. Most uruchomiono ponownie ręcznie o 08:45:36, a program nie był pobierany (`.compileinfo` z 07:46), więc samodzielne wznowienie nie jest potwierdzone. W FL2 most i logowanie bez prób.
16. E1 na FL2 OK: most zatrzymany 08:47:27, uruchomiony 08:47:56 bez błędu portu. E3: most nie wznowił pracy (zgłoszenie z testu; FL2 wylogowany 08:48:24, bez wpisu o wznowieniu). Przyczyna: podczas czekania most co 5 s wyrzucał uchwyt online i tworzył nowy, a ME poza uruchomieniem skryptu odmawia tego błędem „Stack empty”. Teraz most przygotowuje 10 zapasowych uchwytów przy starcie. Sprawdzone tylko na atrapie ME; w prawdziwym ME do potwierdzenia, zwłaszcza po pełnym pobraniu programu.
17. E3, most z e848bd7: na FL2 wylogowanie i zalogowanie bez pobrania OK (08:58:04–08:58:09, wznowienie samo). Na FL1 pełne pobranie było blokowane (08:56–08:59). ME zgłasza zalogowanie już w trakcie pobierania, most zaczynał wtedy czytać, a odczyt wstrzymywał IDE do 60 s. Teraz most czeka na koniec pobierania i RUN, a limit czekania skrócono do ok. 3 s. Sprawdzone na atrapie ME, w prawdziwym ME do potwierdzenia na obu fillerach.
18. E3 z mostem 8c3afa1 OK na obu: pełne pobranie przeszło przy działającym moście, a most sam wznowił wymianę po RUN (FL1 09:10:51, FL2 09:12:09). Po każdym pobraniu most zużywa jeden zapasowy uchwyt online, więc po 10 pobraniach trzeba go uruchomić ponownie. Tuż przed pobraniem, po samym zalogowaniu, most zdąży na chwilę ruszyć, stąd pojedyncze błędy w logu.
19. D-3 na FL1, 29.12.2026: Execute 09:27:03, dysze w pozycji mycia i F otwarty 09:27:10, F zamknięty 09:27:50, sekcje O, P, R, S po ok. 5 s, dysze 1–32 po kolei 09:28:14–09:29:10. Potem ok. 30 s przerwy z otwartymi zaworami, powrót dysz i Stopped 09:29:49. Bez alarmów.
20. Przerwania na FL1, 29.12.2026. D-6: zmiany trybu FL2 o 09:33:06–09:33:11 nie zatrzymały FL1. D-4: Stop podczas sekcji O o 09:35:01, N i O zamknięte, J otwarty do 09:35:11, Stopped. Stop podczas spustu przez F (09:33:38) też zamyka F i kończy w Stopped. D-7: Stop o 09:35:59, dysze dojechały do 2800. Po Stop dysze zostają w pozycji mycia, bazuje je dopiero następny Reset. D-5 nie ma w zapisie (tryb FL1 nie był zmieniany).
21. D-3 na FL1 z czasem spustu 0, po zmianie sekwencji, 29.12.2026: dysze w pozycji mycia, F otwarty i start regulacji ciśnienia 10:32:00, A zamknięty przez cały czas, F zamknięty 10:32:10, potem sekcje O, P, R, S po ok. 5 s i dysze. Zbiornik był pusty, więc F był otwarty tylko przez czas po wykryciu pustego zbiornika (10 s). Wcześniejszy przebieg z 10:14 pokazywał F jako zamknięty, bo most czytał stare wartości po online change.
22. Nowa kolejność opróżniania na FL1, 29.12.2026, czas spustu 5 s: A i F otwarte 10:37:57 bez regulacji ciśnienia, A zamknięty 10:38:02, start regulacji 10:38:03, F zamknięty 10:38:13, potem sekcje. Drugi raz tak samo od 10:39:34. Zbiornik był pusty w każdym przebiegu. Zmiana trybu o 10:39:02 była podczas spustu przez F, nie podczas sekcji O–S: F i A zamknięte od razu, PackML w Aborted (J nie był otwarty, więc bez 10 s spustu kolektora). Produkcji po opróżnianiu nie ma w zapisie do 10:40.
23. **Poprawione w PLC i sprawdzone na FL1 29.12.2026.** Stop w Emptying (Stopping 11:27:59–11:28:09 i 11:28:46–11:28:56, uszczelnienia gasną razem z J, potem Stopped, bez Aborting). Zmiana trybu podczas sekcji i Reset: Aborted 11:30:26, Clearing do 11:30:36, uszczelnienia gasną razem ze Stopped. Stop w myciu podczas końcowego drenu: Stopping 11:34:47–11:35:04 (17 s), uszczelnienia gasną po 10 s, dysze wracają 11:35:01–11:35:04, potem Stopped (PackML czeka w Stopping, a po Aborted w Clearing, aż sekwencja opróżniania wróci do IDLE). Wcześniej: Reset w ciągu 10 s po Stop wyłącza uszczelnienia dysz, gdy J jest jeszcze otwarty (Stop 10:36:18, Reset i uszczelnienie OFF 10:36:22, J zamknięty 10:36:28). `MAN_INIT` wyłącza `sealingCleanValve` na początku inicjalizacji, a na koniec spustu kolektora (WAIT_CLEANING_OFF) czeka tylko z ruchem osi.
24. D-8 na FL1, 29.12.2026: po Emptying i myciu powrót do Production, Reset bez alarmu 140 (FL2 wycofany, P1 = 10), Start 11:51:54, 2 partie (64 sztuki), Stop i Stopped 11:52:40. Zbiornik napełnił się do 55 %.
25. D-3 na FL1 z wodą w zbiorniku, 29.12.2026, oba przebiegi do końca, bez Stop i bez alarmów. Czas spustu 10 s, start z 55 %: A i F otwarte 12:51:14, A zamknięty i start ciśnienia 12:51:25 przy 46 %, F zamknięty 12:51:50 przy 6,5 %, sekcje i dysze 1–32 do 12:52:49, Stopped 12:53:27. Czas spustu 0, start z 11,9 %: A nie otwarty, F i ciśnienie od razu 12:54:26, F zamknięty 12:54:30 przy 6,5 %, Stopped 12:56:06. Resztę wody spuszczają sekcje i dysze, w zbiorniku zostaje ok. 1,2 %.
26. Emptying na FL2, 29.12.2026, bez alarmów. D-3 z czasem spustu 10 s i zbiornikiem 33 %: A i F otwarte 13:19:37, A zamknięty i start ciśnienia 13:19:48, F zamknięty 13:20:01 przy 5 %, sekcje i dysze 1–32 do 13:21:04, Stopped 13:21:52. D-4: Stop podczas sekcji P, Stopping 13:22:39–13:22:49. D-6: zmiany trybu FL1 o 13:23:20–13:23:27 nie zatrzymały FL2. D-5: zmiana trybu 13:23:46, zaraz po sekcji P, Reset, Clearing 13:23:52–13:23:56, uszczelnienia gasną razem ze Stopped, 10 s po zmianie trybu. D-8: Start ok. 13:25:02, 3 partie, Stopped 13:25:46, bez alarmu 140.
27. **Poprawione w PLC, Stop sprawdzony na FL1 i FL2 29.12.2026** (PackML czeka w Stopping i Clearing także na koniec ruchu dysz). FL1: Stop 13:41:21 przy 1200, Stopped 13:41:25 razem z dojazdem do 2800. FL2: Stop 13:42:04, uszczelnienia włączone po dojeździe 13:42:07, Stopped 13:42:08. Zmiany trybu podczas dojazdu (Clearing) nie ma w zapisie. Wcześniej, D-7 na FL2, 29.12.2026: Stop 13:24:14, Stopped 13:24:16, ale dysze dojechały do 2800 dopiero 13:24:17 i wtedy włączyły się uszczelnienia. Zostały włączone do następnego Reset (13:24:27). PackML nie czeka na koniec dojazdu dysz, bo sekwencja opróżniania jest już w IDLE.

### C. Alarmy i wymiana między fillerami

| Nr | Czynność | Oczekiwany wynik | FL1 | FL2 |
|---|---|---|---|---|
| C1 | Wyłączyć jeden sygnał Safety w trakcie cyklu | PackML w Aborted, dysze zamknięte | OK (uwaga 9) | OK |
| C2 | Przywrócić sygnał, skasować alarmy, Reset, Start | Produkcja rusza ponownie | OK | OK |
| C3 | Zablokować potwierdzenie jednego zaworu w panelu PLC | Pojawia się alarm tego zaworu | OK | OK |
| C4 | Wyłączyć „Wymiana FL1–FL2”, włączyć ponownie | Blokada P1 reaguje na brak danych, po powrocie wymiany można skasować alarm i pracować | OK (uwagi 11 i 14) | OK, zatrzymuje alarm rynienki (uwaga 13) |
| C5 | Wyłączyć maskę alarmów na postoju | Dochodzą tylko alarmy braku komunikacji (PSE, PDP, drugi filler, MC, CPX, HMI) | OK (uwaga 10) | OK (uwaga 12) |

### D. Emptying (FIL-75)

| Nr | Czynność | Oczekiwany wynik | FL1 | FL2 |
|---|---|---|---|---|
| D-1 | Na HMI wybrać Emptying | PackML w Aborted, tryb EMPTYING w panelu PLC | OK | OK |
| D-2 | Reset, Start | Idle, potem Execute. Dysze jadą do pozycji mycia | OK | OK |
| D-3 | Pełne opróżnianie | Kolejno: F przez czas z HMI (0 = etap pominięty, A się nie otwiera) z otwartym A i bez ciśnienia, zamknięcie A i start regulacji ciśnienia, zbiornik do pustego, sekcje O, P, R, S, dysze 1–32. Kończy się powrotem dysz i stanem Stopped | OK (uwagi 21, 22, 25) | OK (uwaga 26) |
| D-4 | Stop podczas opróżniania sekcji O–S | Zawory zamknięte, J otwarty ok. 10 s, potem zamknięty. PackML w Stopped | OK (uwagi 20 i 23) | OK (uwaga 26) |
| D-5 | Zmiana trybu podczas opróżniania sekcji O–S | Jak D-4, ale PackML w Aborted | OK (uwagi 22 i 23) | OK (uwaga 26) |
| D-6 | Zmiana trybu na drugim fillerze | Opróżnianie trwa dalej | OK (uwaga 20) | OK (uwaga 26) |
| D-7 | Stop podczas dojazdu dysz do pozycji mycia | **Znane zachowanie:** ruch nie zostaje przerwany (`FB_NOZZLE_POS_CLEAN` nie sprawdza `xStopCleanPos`). Poprawka odłożona, nie jest to błąd symulacji | OK, ruch dokończony po Stop (uwaga 27) | OK, ruch dokończony po Stop (uwaga 27) |
| D-8 | Powrót do Production, Reset, Start | Produkcja działa jak przed opróżnianiem | OK (uwaga 24) | OK (uwaga 26) |

D-3 trwa co najmniej 30 s + opróżnienie zbiornika + 4 × czas sekcji + 32 × czas dyszy. Na czas testu warto ustawić na HMI krótkie czasy sekcji i dyszy.

### E. Utrata mostu

| Nr | Czynność | Oczekiwany wynik | FL1 | FL2 |
|---|---|---|---|---|
| E1 | Zatrzymać most w ME i uruchomić go ponownie | Panel pomarańczowy, potem zielony, bez błędu zajętego portu (10048) | OK | OK |
| E2 | Zatrzymać i uruchomić pośrednik | Strona łączy się sama | OK | OK |
| E3 | Wylogować ME i zalogować ponownie z pobraniem programu | Most wznawia pracę sam. Flagi symulacji trzeba włączyć od nowa | OK po poprawce (uwagi 16–18) | OK po poprawce (uwagi 16–18) |

## 3. Decyzje

Wszystkie trzy przyjęte 29.12.2026.

| Nr | Pytanie | Decyzja |
|---|---|---|
| D1 | Czy kod symulacji ma trafić na `main`? | Nie. Poza katalogiem `TWIN_TEST` zmienia też kilkadziesiąt plików programu, m.in. bloki ruchu osi. Zostaje na `twin-simulation`, a poprawki z `main` są tam przenoszone |
| D2 | Czy dla FIL-39c wystarczy symulator ME zamiast sterownika M262? | Tak. Próba na prawdziwym sterowniku wymaga osobnego przygotowania: most nie zapisuje zmiennych poza trybem symulacji |
| D3 | Czy zostają cztery flagi zamiast jednej? | Tak. Pozwalają osobno włączać wejścia, osie, MC i maskę |

## 4. Czego ten test nie potwierdza

- Wydajności: wymiana między fillerami trwa 0,5–1 s, na maszynie 50 ms.
- Regulacji ciśnienia: model podaje od razu wartość zadaną.
- Prawdziwych napędów Sercos, zaworów Bürkert, przepływomierzy, MC i stacji CIP.
- Jednoczesnej produkcji obu fillerów z jednym MC.

Te punkty są w [testach na maszynie](../testy_na_maszynie.md).

## 5. Zamknięcie

1. **FIL-39c**: B1–B6 i B9 OK na FL1 i FL2, decyzje D2 i D3.
2. **FIL-57**: A, B, C i E OK, instrukcja uzupełniona, decyzja D1.
3. Testy D dotyczą FIL-75, które jest już zamknięte. Błąd w nich nie blokuje zamknięcia FIL-57, ale wymaga osobnej poprawki.
