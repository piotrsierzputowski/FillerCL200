# Symulacja produkcji (cyfrowy bliźniak) – jak uruchomić

Symulator `symulacja_produkcji.html` pokazuje maszynę w 3D oraz panele PLC i HMI. Stan pobiera na żywo z symulacji PLC FL1 i FL2 w Machine Expert. Pomiędzy nimi działają dwa elementy:

```
Machine Expert (symulacja M262)  ⇄  me_bridge_bg.py (skrypt w ME)  ⇄ UDP 5030/5031 ⇄  twin_relay.py  ⇄ HTTP 8766 ⇄  przeglądarka
```

Gałąź: **`twin-simulation`** (tylko tam jest kod twina w PLC: `TWIN_TEST`, `GVL_Twin`). Kod twina jest wspólny dla FL1 i FL2, różnice stacji są w akcjach `worker_twinStation`.

## 1. Machine Expert

1. Przełącz repozytorium na gałąź `twin-simulation`.
2. Otwórz projekt **FL1** (`fl1_unilever_CL200`). Jeśli doszły nowe obiekty (np. po aktualizacji gałęzi), zamknij projekt i otwórz go ponownie.
3. Skompiluj projekt (**Build**).
4. Włącz **Online → Simulation**, zaloguj się (**Login**, z pobraniem programu) i uruchom sterownik (**Start**).

## 2. Pośrednik (twin_relay.py)

W terminalu, w katalogu repozytorium:

```powershell
python tools\twin_test\twin_relay.py
```

Okno zostaw otwarte. Wypisuje subskrypcje, zapisy i błędy mostu. Zatrzymanie: `Ctrl+C`.

## 3. Most w Machine Expert (me_bridge_bg.py)

W ME wybierz **Tools → Scripting → Execute Script File…** i wskaż `tools\twin_test\me_bridge_bg.py`.

- Pierwsze uruchomienie startuje most. W oknie komunikatów pojawi się „Bridge started”.
- Drugie uruchomienie tego samego skryptu zatrzymuje most.
- ME działa normalnie, bo most nie blokuje IDE.
- Log mostu: `%TEMP%\me_bridge_bg.log` (FL1), `%TEMP%\me_bridge_bg_FL2.log` (FL2).
- Most zapisuje zmienne tylko wtedy, gdy sterownik jest w trybie symulacji. Przy prawdziwym sterowniku działa sam odczyt.

Jeśli uruchamiasz most przyciskiem **ME Bridge - Start/Stop**, po każdej zmianie skryptu skopiuj go do folderu przycisków ME:

```powershell
Copy-Item tools\twin_test\me_bridge_bg.py "C:\Program Files\Schneider Electric\EcoStruxure Machine Expert\V2.6\LogicBuilder\Script Commands\"
```

## 4. Symulator w przeglądarce

Otwórz `docs\symulacja_produkcji\symulacja_produkcji.html`, np. dwuklikiem. Plik działa także z `file://`, ale musi mieć obok siebie folder `models\`.

1. Wybierz **Model CL200**.
2. Status połączenia widać w górnym pasku i w panelu **PLC na żywo**: czerwony – rozłączony (brak `twin_relay.py`), pomarańczowy – pośrednik OK, brak danych z ME (most nie działa albo aplikacja niezalogowana), zielony – połączony. Klik w znacznik w górnym pasku przewija do panelu. Sekcje panelu PLC zwijają się (stan jest zapamiętywany). Następnie:
   - **Safety: wszystko OK** – wpisuje stany bezpieczeństwa z PDP.
   - **Wejścia z modelu** – potwierdzenia zaworów, centrownika i rynienki, poziom i ciśnienie w zbiorniku.
     Zbiornik jest modelem z wodą: napełnia się, gdy otwarty jest A i pracuje pompa zewnętrzna (`ExternalPump`). Opróżnia się przez F albo przez N razem z O/P/R/S lub z otwartymi dyszami. Przepływ zależy od ciśnienia w zbiorniku i słupa wody; dysza jest skalibrowana na 500 ml w 3 s przy 0,2 bar i pozycji Bürkerta 50 %. Przepływ każdej dyszy zależy od pozycji jej zaworu Bürkert 8694: do 12 % nie płynie nic (testy na maszynie), dalej Kv rośnie liniowo. Parametry (`twin_rTankVolume`, `twin_rBurkClosed`, `twin_rBurkKvs`, `twin_rNozKRest`, `twin_rPumpFlow`, średnice zaworów) są w `GVL_Twin`.
   - **Osie symulowane** – N1, P1 i rotatory liczone w PLC, bo symulator nie podnosi Sercos.
   - **Maskuj komunikację** – ukrywa alarmy braku PSE, PDP, FL2, MC i CPX.
   - **Model MC + interfejs MC** – symulowany Multicarrier: Start/Done, numery nośników, `xSafeToMoveCarriers`.
3. W panelu **HMI** zostaw zaznaczone **HMI ready**. Panel co 2 s zapisuje gotowość HMI, tak jak prawdziwy UniTouch.
   - Recepturę wczytasz w zakładce **Ustawienia → Receptura z pliku SQLite**.
   - Popupy, np. e-stopy i osłony, zwiniesz przyciskiem **▾** w nagłówku okna.
4. Wykonaj inicjalizację, a potem start produkcji, z panelu HMI albo przyciskami w panelu PLC.
5. Przycisk **Na żywo z PLC** pod widokiem 3D przełącza animację na stan z obu PLC (belka B = FL1, belka A = FL2): belki N1/P1, centrownik (wysokość i listwy), rynienki, zawory dysz i nośniki MC. Dysza pracującej belki jest zielona, gdy jej zawór jest otwarty (w symulacji i na żywo). W modelu CL200 na zielono świecą też otwarte zawory A, T, D, F (przy zbiorniku), N (zasilanie kolektora przepływomierzy, tylko FL1 – w modelu FL2 go nie ma), O, P, R, S (spusty sekcji kolektora), J (oba zawory spustu kolektora myjącego do drenu) oraz Y, Z (płukanie, drugi koniec kolektora myjącego; Y przyjęty na rurze bliżej zbiornika): na żywo dla FL1 (polecenia z `twin_dwCmd`, F z wyjścia `F_V4_TankDrainValve`), w zakładkach Odpowietrzanie i Mycie CIP według kroku sekwencji dla linii myjącej belki. Gniazda uszczelniające dysz na kolektorze myjącym świecą na jasnozielono, gdy włączony jest zawór uszczelnienia (`NozzleSealingCleanValve`): na żywo osobno dla FL1 i FL2, w zakładkach Odpowietrzanie i Mycie CIP według kroku sekwencji. Warstwy „Zbiorniki i rurociągi” oraz „Centrownik i kolektor myjący” muszą być włączone.
   Strumień z dyszy pokazuje charakter przepływu według liczby Reynoldsa w rurce wylewki (Re = 4·ṁ/(π·d·μ)). Poniżej 2300 strumień jest laminarny: gładki, turkusowy. Od 2300 do 4000 jest przejściowy: lekko rozszerzony. Powyżej 4000 jest turbulentny: jasny, rozstrzelony stożek. W symulacji liczba Reynoldsa wynika z przepływu dyszy, średnicy wylewki i lepkości z parametrów. Na żywo przyjmowana jest woda i przepływ z modelu twin (`twin_rFlowRate`). Charakter strumienia i Re widać w polu „Pozycja i centrownik”.

## Dwa sterowniki: FL1 i FL2

```
ME z FL1 ⇄ me_bridge_bg.py ⇄ UDP 5030/5031 ⇄┐
                                            twin_relay.py ⇄ HTTP 8766 ⇄ przeglądarka
ME z FL2 ⇄ me_bridge_bg.py ⇄ UDP 5040/5041 ⇄┘
```

1. Otwórz FL1 i FL2 w dwóch oknach ME. W obu włącz **Online → Simulation**, zaloguj się i uruchom sterownik.
2. Uruchom jeden `twin_relay.py`.
3. W obu oknach ME uruchom ten sam skrypt `me_bridge_bg.py`. Filler rozpoznaje po nazwie otwartego projektu.
4. Gdy oba mosty działają, pośrednik wypisuje `exchange FL1 <-> FL2: running`. Kopiuje wtedy zmienne sieciowe `ETH_FL1ToFL2…` i `ETH_FL2ToFL1…`, bo symulatory ME nie wysyłają UDP. Listę bierze z projektów PLC.
5. Stan obu mostów: http://127.0.0.1:8766/status. Start bez wymiany: `python tools\twin_test\twin_relay.py --no-exchange`.

- Opóźnienie między fillerami to ok. 0,5–1 s (na maszynie 50 ms). Symulacja nadaje się do sprawdzania logiki, nie do pomiaru wydajności.
- Dlatego w symulacji FL2 dłużej czeka na przyjęcie ruchu centrownika PSE (10 s zamiast 3 s) i dłużej trzyma impuls Stop (2 s zamiast 0,5 s).
- Sterownik wybierasz przyciskami **FL1 / FL2** w nagłówku panelu **PLC na żywo**. Modele, Safety i maskę alarmów włącz osobno dla każdego filleru.
- Przycisk **Wymiana FL1–FL2** obok pokazuje stan wymiany i ją wyłącza albo włącza.
- Centrownik, rynienka i zawory powietrza są podłączone do FL1. FL2 dostaje ich czujniki przez wymianę, więc dla FL2 musi działać też symulacja FL1 z włączonymi modelami.
- Replika HMI obsługuje oba fillery, jak prawdziwy UniTouch: każda pozycja czyta i zapisuje swój sterownik. Inicjalizacja jest na ekranie **Praca**: kafelek **Initialization**, przycisk **Start FL1** w części Filler 1 i **Start FL2** w części Filler 2.
- Widok 3D „Na żywo z PLC” pokazuje obie belki, każdą ze swojego sterownika, razem z zaworami dysz i zaworami procesowymi. Butelki i nośniki są wspólne, centrownik i taca pochodzą z FL1. Belka bez danych stoi w pozycji wyjściowej. Gdy obie belki są wysunięte nad linię, pojawia się ostrzeżenie.
- Każdy filler ma na razie własny model Multicarriera. Partia przesuwa się na sygnał dowolnego z nich, więc produkcję sprawdzaj na jednym fillerze naraz.
- Test pośrednika bez ME: `python tools\twin_test\test_twin_relay.py`.

## Emptying i mycie (CIP)

Opis powstał na podstawie programu PLC. Pełny przebieg w symulacji nie był jeszcze sprawdzony (testy D w [liście kontrolnej](lista_kontrolna_FIL-57_FIL-39c.md)).

Przygotowanie, dla wybranego filleru:

1. Włącz modele i **Safety: wszystko OK**, jak do produkcji. Wczytaj recepturę.
2. Stacji CIP nie trzeba uruchamiać: PLC sam ją symuluje (`worker_MES_Sim`).
3. Na czas testu skróć czasy na HMI, np. sekcji kolektora i jednej dyszy. Przy 32 dyszach po 30 s samo opróżnianie dysz trwa 16 min.

**Emptying (opróżnianie zbiornika)**

1. Wybierz tryb **Emptying** na HMI. PackML przechodzi w Aborted.
2. **Reset**, poczekaj na Idle, potem **Start**.
3. Kolejność: dysze do pozycji mycia, spust przez F przy otwartym A i bez ciśnienia w zbiorniku (czas z HMI: „Czas spustu przez zawór F”, 0 = etap pominięty), zamknięcie A i start regulacji ciśnienia, zbiornik do pustego, sekcje O, P, R, S, dysze po kolei. Na końcu dysze wracają i PackML przechodzi w Stopped.
4. **Stop** albo zmiana trybu przerywa opróżnianie: zawory się zamykają, a J1 i J2 zostają otwarte jeszcze ok. 10 s. Po Stop PackML jest przez ten czas w Stopping, potem Stopped. Po zmianie trybu jest Aborted, a Reset trzyma Clearing do końca spustu. Reset naciśnięty w Stopping nic nie robi.

**Mycie automatyczne**

1. Wybierz tryb **Cleaning**, zrób **Reset**, poczekaj na Idle i naciśnij **Start**.
2. Dysze jadą do pozycji mycia. Potem symulowana stacja CIP podaje kolejne etapy. W każdym etapie filler myje po kolei przyłącze, zbiornik i dysze.
3. Po ostatnim etapie filler opróżnia układ, przedmuchuje go i wraca dyszami z pozycji mycia. Po końcu mycia i po Stop PackML jest w Stopping, aż skończy się spust kolektora (10 s) i dysze wrócą, dopiero potem w Stopped.
4. Długość etapu wynika z czasów mycia dysz na HMI, ale nie jest krótsza niż `tSimCipStageTimeMin`. Tę zmienną i liczbę etapów `iSimCipStages` można zmienić online w ME.

Znane ograniczenie: Stop ani zmiana trybu nie przerywają dojazdu dysz do pozycji mycia (`FB_NOZZLE_POS_CLEAN`). PackML czeka wtedy w Stopping albo Clearing, aż dysze dojadą. Uszczelnienia zostają włączone do Reset. Zatrzymuje go alarm, bariera albo czujnik rynienki.

## Test wykrywania wycieków (FIL-68)

Zmienne wpisuje się online w ME:

1. Włącz „Leak detection” (HMI, `400100.15`) i uruchom zbiornik (otwarty N, woda w zbiorniku > 5 l).
2. Poczekaj, aż ciśnienie w zbiorniku będzie w tolerancji od co najmniej 3 s (`TON_LeakPressureOk.Q` w `worker_flowmeter`). Progi `rLeakLevel` = 50 i `rLeakFlow` = 200 są już ustawione.
3. Ustaw `twin_iLeakNozzle` = numer dyszy.
   - `twin_rLeakFlow` = 20 (2 g/s): po ok. 4 s ostrzeżenie `wMBWarn0.6`, maszyna pracuje dalej.
   - `twin_rLeakFlow` = 300 (30 g/s): po ok. 2 s alarm 146, zamknięty zawór N.
   - `wMB_LeakNozzleNR` pokazuje numer dyszy.
4. Zakończ: `twin_iLeakNozzle` = 0 i skasuj alarmy.

## Test zapowietrzenia na podstawie gęstości (FIL-69)

1. Ustaw próg gęstości: `wMB_DensityLimit` = 950 (`400426`). 0 wyłącza funkcję.
2. Uruchom produkcję i ustaw `twin_iAirNozzle` = numer dyszy (gęstość 850 zamiast 998 kg/m³).
3. Po 3 s dozowania (sumowane przez cykle): ostrzeżenie `wMBWarn0.7`, numer dyszy w `wMB_LowDensityNozzleNR`. Poza dozowaniem i w odpowietrzaniu ostrzeżenie się nie pojawia.
4. `twin_xFlowIOL_NoComm` = TRUE: po 10 s ostrzeżenie `wMBWarn0.8`.
5. Zakończ: `twin_iAirNozzle` = 0, `twin_xFlowIOL_NoComm` = FALSE, `wMB_DensityLimit` = 0 i skasuj ostrzeżenia.

## Zatrzymanie

1. Uruchom ponownie `me_bridge_bg.py` w ME, co zatrzyma most.
2. `Ctrl+C` w oknie `twin_relay.py`.
3. Wyloguj się w ME.

## Typowe problemy

| Objaw | Co zrobić |
|---|---|
| `UDP port 5030 is in use` przy starcie mostu | Most jeszcze działa: uruchom skrypt raz, żeby go zatrzymać, potem drugi raz. Jeśli port trzyma Windows (po zatrzymaniu), odczekaj chwilę i spróbuj ponownie. |
| „aplikacja wylogowana, most czeka na ponowne zalogowanie” | Po ponownym zalogowaniu (np. po pobraniu programu) most ma wznowić pracę sam w kilka sekund od uruchomienia PLC (RUN). W trakcie pobierania i do RUN niczego nie czyta („most czeka na koniec pobierania i RUN w PLC”). Jeśli tego nie zrobi, zatrzymaj go i uruchom ponownie. |
| „most zatrzymany: kliknij ME Bridge - Start/Stop w ME” | Skończyły się zapasowe uchwyty online (20 na jedno uruchomienie mostu) albo wymiana nie działała ok. minuty. Uruchom most ponownie. |
| Panel pokazuje „Brak twin_… w PLC” | W PLC jest program bez kodu twina: skompiluj i pobierz projekt wybranego filleru z gałęzi `twin-simulation`. |
| Część wartości stoi po pobraniu programu lub online change (np. PackML pokazuje inny stan niż `workState`, zawór F nie świeci) | Stary uchwyt online czyta adresy poprzedniego programu bez błędu. Most sam bierze nowy uchwyt ok. 5 s po pobraniu. Jeśli wartości dalej stoją, zatrzymaj i uruchom most ponownie. |
| `subscribe refused … Invalid variable reference` dla poprawnych zmiennych | Uchwyt online ME po pobraniu programu jest nieaktualny: most bierze zapasowy, przygotowany przy starcie; jeśli nie pomaga, zatrzymaj i uruchom most ponownie. |
| Wpisana wartość z HMI wraca do 0 | Zmienna nie jest na liście zapisu mostu (`tools\twin_test\hmi_write_vars.txt`, generowana przez `build_hmi_data.py`); błąd jest w oknie pośrednika. |
| `write refused (not allowed)` dla wszystkich parametrów | Most nie znalazł listy zapisu. W oknie komunikatów ME jest wtedy `HMI write list: 0 variables`, a pod nim miejsca, w których szukał. Uruchom pośrednika z katalogu repo, a potem most ponownie. Po naprawie wczytaj recepturę jeszcze raz. |
| Strona nie łączy się z PLC | Sprawdź, czy działa `twin_relay.py` (http://127.0.0.1:8766/status) i czy most w ME jest uruchomiony. |
