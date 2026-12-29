# Testy na maszynie po zmianach w PLC

Lista testów FL1 i FL2 po zmianach od 14.12.2026. Kod się kompiluje, ale **żadnej z tych zmian nie sprawdzono jeszcze na maszynie**.

Stan listy: 28.12.2026, `main` `0f88e20`. Każda kolejna zmiana w PLC, która wymaga testu, trafia tutaj.

**Jak używać**
- Rób testy w kolejności rozdziałów: najpierw bezpieczeństwo i wejścia, potem ruch bez produktu, woda i na końcu produkcja.
- W kolumnie „Wynik” wpisz datę oraz `OK` albo `NOK` z krótkim opisem.
- Numery testów są stałe. Nowy test dostaje kolejny numer w swoim rozdziale.
- Jeśli późniejsza zmiana dotyczy już zaliczonego testu, wynik jest kasowany z dopiskiem „powtórzyć” i numerem zadania.
- „FL1+FL2” oznacza osobny test na każdym fillerze.

## 0. Przed uruchomieniem

| Nr | Filler | Co zrobić | Dlaczego | Zadanie | Wynik |
|---|---|---|---|---|---|
| 0.1 | FL1+FL2 | Wgrać oba programy razem, z gałęzi `main` | Zmieniły się listy zmiennych między fillerami. Gałąź `twin-simulation` jest tylko do symulacji | FIL-30a, FIL-56 | |
| 0.2 | FL1+FL2 | Ustalić źródło sygnałów CIP. Teraz `machine.lineConfig.MES = SIMULATION`: PLC sam udaje stację CIP (`worker_MES_Sim`), a innego trybu nie ma | Bez zmiany mycie ruszy według symulowanych etapów, a nie prawdziwej stacji. **Nie uruchamiać mycia z prawdziwą stacją CIP przed wyjaśnieniem** | FIL-55 | |
| 0.3 | FL1+FL2 | Zdecydować, czy `machine.config.factorySim` ma zostać TRUE | Przy równych pozycjach napełniania i oczekiwania osi P otwiera w produkcji zawór J (dozowanie w kolektor) | – | |
| 0.4 | FL1+FL2 | Zdecydować o `machine.config.enableValveT` (teraz FALSE) | Krańcówki zaworu T nie są sprawdzane, więc nie będzie alarmu tego zaworu | – | |
| 0.5 | FL1 | Potwierdzić czas odświeżania (RPI) osi PSE `FillerCentr_L/M/R` i `RotatorAdj`: 100 ms, wcześniej 10 ms | Wolniejsza komunikacja opóźnia sterowanie tymi osiami | FIL-69 | |
| 0.6 | FL2 | Sprawdzić, czy wyspa TM5 jest jeszcze na pierścieniu Sercos | Usunięto ją z konfiguracji FL2. Jeśli tam jest, Sercos może nie dojść do pracy. Moduły bezpieczeństwa TM5 sprawdzić osobno | FIL-41 | |
| 0.7 | FL1+FL2 | Sprawdzić maksymalne poziomy zbiornika na HMI: %MW3153 (produkcja) i %MW3148 (mycie) | Muszą być wyraźnie poniżej 99 %, bo od 99 % jest alarm przepełnienia | FIL-19 | |
| 0.8 | FL1+FL2 | Sprawdzić w recepturach, czy dawka leży między min i max. Do poprawy znalezione: „6.3.5 OZ”, „5. JAR DV 15z” i kopia, „lux 500ml”, „tulip atomizer”, „SUNSILK”, „SAIDECAR” | Dawka poza zakresem odrzuca wszystkie butelki, teraz także w FL2 | FIL-30a | |
| 0.9 | FL1 | Zmienić w `mechsettings.xml` dwa przyciski Bürkertów FL1 według [HMI_zmiany.md](HMI_zmiany.md) | Do tego czasu przyciski konfiguracji i strojenia FL1 nic nie robią | FIL-30a | |
| 0.10 | FL1+FL2 | Wgrać na panel aktualną konfigurację HMI i otworzyć wszystkie ekrany | Nowe ostrzeżenia, przepływomierze, usunięte zawory i parametry. Pełna lista w [HMI_zmiany.md](HMI_zmiany.md) | FIL-20, 52, 63, 68, 69 | |
| 0.11 | FL2 | Włączyć na HMI kontrolę zamknięcia centrownika (%MW170, bit 14) | Potrzebna do testów 3.10–3.14 | FIL-30a | |
| 0.12 | FL1+FL2 | Zmierzyć rozstaw baz osi P i najmniejszy dopuszczalny dystans osi (z wózkami). Wpisać różnicę w `P1_SUM_MAX` (`MOTIONS_P1_GUARD`), teraz 878 mm | Wartość wzięto z receptur, nie z pomiaru. Suma pozycji dozowania jednej osi i oczekiwania drugiej musi być mniejsza, a pozycja oczekiwania nie większa niż 30 mm | FIL-74 | |

## 1. Bezpieczeństwo, sieć i wejścia

| Nr | Filler | Co zrobić | Oczekiwany wynik | Zadanie | Wynik |
|---|---|---|---|---|---|
| 1.1 | FL1+FL2 | Uruchomić sterownik i sprawdzić Sercos | Faza CP4, bez błędów topologii (w FL2 tylko N1 i P1) | FIL-41 | |
| 1.2 | FL1+FL2 | Monitor tasków w Machine Expert: Fastest, Faster, SR | Fastest średnio wyraźnie poniżej 2 ms, brak przekroczeń watchdog | FIL-03, FIL-04 | |
| 1.3 | FL1+FL2 | Porównać stany wejść z ekranem diagnostyki, wysterować ręcznie po jednym wyjściu z każdego modułu (TM3, Festo) | Reaguje właściwy element, także przesunięte adresy Festo dysz i zaworów według schematu | FIL-24, FIL-30a | |
| 1.4 | FL1+FL2 | Sprawdzić czujnik HH zbiornika z PDP (403029.0) przy niepełnym zbiorniku | Wartość 1. **Sprawdzić przed resztą:** przy 0 alarm zatrzyma filler 2 min po starcie PLC | FIL-19 | |
| 1.5 | FL1+FL2 | E-stop na postoju w stanie Stopped, przy gotowym zbiorniku | Stan Aborted, napędy bez zezwolenia | FIL-30a | |
| 1.6 | FL1+FL2 | E-stop w pracy (najpierw bez produktu) | Stan Aborted, napędy bez zezwolenia | FIL-30a, FIL-29 | |
| 1.7 | FL2 | Otworzyć osłonę w pracy | Maszyna się zatrzymuje | FIL-30a | |
| 1.8 | FL1+FL2 | Po E-stopie przywrócić zasilanie, odczekać 2 s, Reset i start | Przejście przez Clearing do Stopped, potem normalny start bez nowych alarmów. Osie N1 i P1 załączają się ok. 2 s po powrocie zasilania (w FL1 to nowe zachowanie) | FIL-30a, FIL-30b | |
| 1.9 | FL2 | Odłączyć na ponad 5 s komunikację kolejno z MC, PDP i FL1, potem ją przywrócić | Alarm pojawia się i zostaje po powrocie komunikacji. Po skasowaniu znika i nie wraca | FIL-30a | |
| 1.10 | FL1+FL2 | Zdjąć powietrze i safety przy otwartych zaworach zbiornika, potem przywrócić | Brak alarmów pozycji zaworów | FIL-62 | |
| 1.11 | FL1+FL2 | Zablokować mechanicznie jeden zawór zbiornika i wydać polecenie ruchu | Alarm po czasie, przy właściwym zaworze | FIL-58, FIL-62 | |
| 1.12 | FL1+FL2 | Wysterować ręcznie z HMI wszystkie zawory zbiornika | Rusza właściwy zawór, wskazanie zgodne. K w FL1 działa z nowego wyjścia, J1 i J2 z osobnych przycisków (bity 11 i 12) | FIL-58, 59, 63 | |
| 1.13 | FL1 | Sygnalizator przy produkcji FL1, potem tylko FL2 | Pokazuje stan fillera, który produkuje. Kod przeniesiono do `worker_station` | FIL-30b | |
| 1.14 | FL1+FL2 | Zamknąć główny zawór powietrza przy gotowym safety, potem otworzyć i odciąć ciśnienie w trakcie pracy | Zawór zamknięty: brak alarmu ciśnienia w obu fillerach. Zawór otwarty bez ciśnienia: alarm w obu | FIL-30b | |
| 1.15 | FL1 | Alarmy zaworów i ciśnień powietrza zbiorników FL1 i FL2: odłączać czujniki po kolei | Alarm właściwego zaworu lub ciśnienia | FIL-30b | |

## 2. Inicjalizacja, reset i napędy

| Nr | Filler | Co zrobić | Oczekiwany wynik | Zadanie | Wynik |
|---|---|---|---|---|---|
| 2.1 | FL1+FL2 | Zwykły Reset z pełną inicjalizacją | Reset kończy się dopiero po inicjalizacji i ustawieniu zaworów Bürkert | FIL-72, 18b, 44 | |
| 2.2 | FL1+FL2 | Reset w trakcie trwającej inicjalizacji | Czeka na jej koniec, osie nie bazują się drugi raz | FIL-72 | |
| 2.3 | FL1+FL2 | Reset tak, żeby inicjalizacja skończyła się w czasie czekania na powietrze | Rusza nowa inicjalizacja, a reset czeka na jej koniec | FIL-72 | |
| 2.4 | FL1+FL2 | Wywołać alarm w trakcie inicjalizacji | Reset kończy się błędem | FIL-72 | |
| 2.5 | FL1 | Otworzyć ręcznie dyszę w trakcie inicjalizacji | Na końcu inicjalizacji dysza jest zamknięta | FIL-30a | |
| 2.6 | FL1+FL2 | Stop w trakcie mycia i od razu Reset, po przejściu w Stopped ponownie Reset | PackML zostaje w Stopping do końca zatrzymywania: spust kolektora 10 s, uszczelnienia wyłączone, dysze cofnięte. Reset w Stopping nic nie robi. Osie ruszają dopiero po ponownym Reset. Zmierzyć czas Stopping: ma być wyraźnie poniżej limitu 45 s | FIL-30a | |
| 2.7 | FL2 | Reset w trybie produkcji przy opuszczonym centrowniku. Powtórzyć z centrownikiem już na wysokości pracy | Centrownik jedzie na wysokość pracy. Za drugim razem inicjalizacja przechodzi bez ruchu | FIL-30a | |
| 2.8 | FL2 | Reset w trybie mycia | Centrownik stoi | FIL-30a | |
| 2.9 | FL1 | PSE centrownika: bazowanie, pozycja pracy i domowa, stop w trakcie ruchu, zmiana formatu z HMI i z FL2 | Ruchy poprawne, stop bez alarmu | FIL-48, FIL-49 | |
| 2.10 | FL1 | Ruch grupowy PSE przy L/M/R rozjechanych o ponad 1 mm | Błąd różnicy pozycji | FIL-49 | |
| 2.11 | FL1 | Odłączyć zasilanie silnika jednego PSE, potem komunikację z jednym PSE | Alarm właściwego napędu, napęd nie wznawia ruchu sam | FIL-48, FIL-49 | |
| 2.12 | FL1 | Tryb ustawiania zera PSE: zjazd poniżej zera, „Ustaw 0”, wyjście z trybu (potrzebne przyciski na HMI) | Pozycja 0, limity 0–250 mm wracają. Napęd przyjmuje zmianę limitu (Par. 38) i daje się odjechać w górę | FIL-54 | |
| 2.13 | FL1 | Po ustawieniu zera sprawdzić wysokości centrownika z receptur | Zgodne z butelką, inaczej przekalibrować receptury | FIL-54 | |
| 2.14 | FL1 | Odczytać parametr napędu PSE, najlepiej ujemny | Zgodny z wartością w napędzie | FIL-71 | |
| 2.15 | FL1+FL2 | Trace osi N1: moment i błąd nadążania | Brak błędów napędu, moment poniżej 80 % maksymalnego | FIL-10 | |
| 2.16 | FL1+FL2 | Pozycja mycia dysz 2700 (oś P) | Dysze stoją nad właściwym miejscem, bez kolizji. Do weryfikacji po zmontowaniu maszyny | FIL-30a | |
| 2.17 | FL1 | Osie rotatora R1–R4: załączenie po starcie PLC i po E-stopie, ruch, ustawianie zera | Bez zmian względem dawnego działania. Kod przeniesiono do `worker_station` | FIL-30b | |
| 2.18 | FL1 | Wywołać błąd jednego napędu R1–R4, potem Reset | Alarm właściwej osi, po resecie napęd wraca do pracy | FIL-30b | |
| 2.19 | FL2 | Załączenie osi N1 i P1 po starcie PLC | Inicjalizacja napędów kończy się bez czekania na osie rotatora | FIL-30b | |
| 2.20 | FL1+FL2 | Odjazd dysz na zewnątrz z HMI. W FL1 także z alarmem w trakcie | FL1: po odjeździe dysz centrownik PSE wraca do pozycji domowej, alarm zatrzymuje ruch. FL2: sekwencja kończy się po odjeździe dysz | FIL-30b | |
| 2.21 | FL1+FL2 | Rynienka i centrownik: produkuje FL1, potem FL2 | Wyjściami steruje filler, który produkuje, i on zgłasza alarmy czujników centrownika | FIL-30b | |
| 2.22 | FL1+FL2 | Pełna inicjalizacja po starcie PLC (z bazowaniem N1 i P1) w każdym trybie: produkcja, mycie, odpowietrzanie, wyłączony | Kończy się bez błędu. Oś P jedzie na pozycję dozowania tylko w produkcji, w innych trybach na pozycję oczekiwania | FIL-30b | |
| 2.23 | FL1 | Inicjalizacja w produkcji z centrownikiem PSE poza wysokością pracy. Powtórzyć ze Stopem inicjalizacji i z alarmem w czasie jazdy | Centrownik dojeżdża na wysokość pracy. Stop i alarm zatrzymują napędy i przerywają inicjalizację | FIL-30b | |
| 2.24 | FL2 | Jak 2.23, polecenie idzie do FL1. Dodatkowo odłączyć w FL1 zasilanie jednego PSE, przywrócić, skasować alarm i powtórzyć inicjalizację | Jak 2.23. Bez zasilania: alarm pozycji centrownika. Po przywróceniu inicjalizacja przechodzi za pierwszym razem | FIL-30b | |
| 2.25 | FL1+FL2 | Inicjalizacja w produkcji, gdy drugi filler stoi w pozycji dozowania. Powtórzyć, gdy stoi w połowie drogi (np. 400 mm) | Alarm 140 „Filler w pozycji kolizyjnej”, oś P nie rusza | FIL-30b, FIL-74 | |
| 2.26 | FL2 | Otworzyć ręcznie dyszę w trakcie inicjalizacji | Na końcu inicjalizacji dysza jest zamknięta | FIL-30b | |
| 2.27 | FL1+FL2 | Ruch ręczny osi P na pozycję dozowania, gdy drugi filler stoi w pozycji dozowania albo w połowie drogi. Potem ruch na pozycję oczekiwania | Na zewnątrz: alarm 140, oś P i dysze nie ruszają. Do pozycji oczekiwania: ruch działa | FIL-74 | |
| 2.28 | FL1+FL2 | Zatrzymanie w ruchu, mała prędkość, **drugi filler w pozycji oczekiwania**: w czasie wyjazdu odłączyć komunikację między fillerami | Oś P staje po ok. 0,3 s, alarm 132 „collision”. Po alarmie działa powrót do bazy | FIL-74 | |
| 2.29 | FL1+FL2 | Jog osi P w stronę butelek przy zbazowanym drugim fillerze, stojącym w połowie drogi | Jog staje przed przekroczeniem sumy pozycji 878 mm, alarm 132 albo 140. Jog do bazy działa | FIL-74 | |
| 2.30 | FL1+FL2 | Drugi filler wyłączony lub niezbazowany: inicjalizacja w produkcji, ruch ręczny i jog w stronę butelek | Inicjalizacja i ruch ręczny: alarm 140. Jog działa jako serwisowy, **bez kontroli dystansu, obserwować belki** | FIL-74 | |
| 2.31 | FL1+FL2 | Potwierdzić, że bazowanie osi P i jog „in” odsuwają belkę od drugiego fillera | Oba ruchy prowadzą do własnej bazy. Jeśli nie, blokada nie chroni | FIL-74 | |
| 2.32 | FL1 | Ustawienia mechaniczne, menu centrownika z FL1 i z FL2: „Go” wspólne, potem „Stop” w trakcie „Go” jednego napędu | Trzy napędy jadą do pozycji dozowania z receptury. „Stop” zatrzymuje napęd bez alarmu | – | |
| 2.33 | FL1 | Rozsunąć napędy L/M/R przyciskami góra/dół o ponad 1 mm, potem „Go” wyrównania L, M i R | Każdy napęd jedzie sam do wspólnej pozycji dozowania. Potem ruch wspólny działa bez błędu różnicy pozycji | – | |
| 2.34 | FL1+FL2 | „Go” centrownika, gdy jeden z fillerów pracuje, oraz poza trybem ręcznym | Napędy stoją | – | |

## 3. Cykl bez produktu

Najpierw wolno i bez butelek.

| Nr | Filler | Co zrobić | Oczekiwany wynik | Zadanie | Wynik |
|---|---|---|---|---|---|
| 3.1 | FL1+FL2 | Cykl z wyłączonymi skrótami: %MW115, %MW128 i %MW130 = 0 | Pełna sekwencja bez zmian względem dawnego działania | FIL-05, 06, 08, 18a | |
| 3.2 | FL1+FL2 | Ustawić %MW115 (bezpieczny zjazd przed zamknięciem centrownika), mała prędkość | N1 rusza po wycofaniu rynienki i zatrzymuje się na zadanej pozycji, brak kolizji | FIL-05, FIL-28 | |
| 3.3 | FL1+FL2 | Ustawić %MW130 (zwolnienie nośnika przy ruchu w górę) tak, żeby dysze były już poza szyjkami | Nośnik odjeżdża dopiero po potwierdzeniu otwarcia centrownika | FIL-08, FIL-28 | |
| 3.4 | FL1+FL2 | 1000 cykli z MC12 na docelowych ustawieniach | Brak kolizji | FIL-05, FIL-08 | |
| 3.5 | FL2 | Wyłączyć filler na HMI i nacisnąć Start | FL2 nie rusza, tryb pokazuje Manual | FIL-30b | |
| 3.6 | FL2 | Włączyć filler z powrotem na produkcję, Reset i Start | Normalny start | FIL-30b | |
| 3.7 | FL2 | Zatrzymać MC w produkcji, potem uruchomić | Suspended, potem powrót do Execute i dokończenie cyklu | FIL-30a | |
| 3.8 | FL2 | Uruchomić FL2 przy stojącym MC | Execute, potem Suspended. Start linii nie zgłasza błędu | FIL-30a | |
| 3.9 | FL2 | Start przy niezaryglowanej osłonie, potem przy blokadzie UNS | Start odrzucony, rygiel sprawdzany jako pierwszy | FIL-30a, FIL-30b | |
| 3.10 | FL1+FL2 | Cykl z odłączonym czujnikiem zamknięcia centrownika | Alarm po ok. 3 s, dysze nie zjeżdżają do butelek, nośniki stoją | FIL-30a | |
| 3.11 | FL1+FL2 | Cykl z odłączonym czujnikiem otwarcia centrownika | Alarm po ok. 3 s, nośniki nie są zwalniane | FIL-30a | |
| 3.12 | FL1+FL2 | Produkcja na jednym fillerze, drugi w myciu, i odwrotnie | Alarm centrownika zgłasza tylko filler, który nim steruje | FIL-30a | |
| 3.13 | FL1+FL2 | Powtórzyć 3.10 i 3.11 z wyłączoną opcją kontroli zamknięcia | Brak alarmu zamknięcia, kontrola otwarcia działa dalej | FIL-30a | |
| 3.14 | FL2 | Początek i koniec produkcji z kontrolą zamknięcia | Do fillera nie wjeżdżają celowo puste nośniki, inaczej się na nich zatrzyma | FIL-30a | |
| 3.15 | FL1 | Włączyć tryb transparentny | Przy pierwszym dozowaniu pojawia się pytanie o pierwszy cykl | FIL-30b | |
| 3.16 | FL1+FL2 | Reset z MC po Abort. Powtórzyć przy wciśniętym E-stopie | Pierwszy: bez błędu, na końcu potwierdzenie. Drugi: błąd od razu | FIL-30a | |
| 3.17 | FL1+FL2 | Start, Stop, Reset i Abort z przycisków globalnych na HMI | Ustalić, które działają na FL2. Według kodu FL2 wykonuje z nich tylko Abort | FIL-30a | |
| 3.18 | FL1+FL2 | Start, Stop, Reset i Abort (długi Stop) z przycisków fillera na HMI | Reaguje tylko ten filler, każde naciśnięcie działa raz | FIL-30b | |
| 3.19 | FL1 | Start, Stop, Reset i Abort z przycisków rotatora na HMI | Reaguje tylko rotator | FIL-30b | |
| 3.20 | FL1 | Przyciski globalne przy FL2 w trybie innym niż produkcja | Polecenia wykonuje FL1 | FIL-30b | |
| 3.21 | FL2 | Globalny Abort z HMI FL1, FL2 w produkcji. Potem Reset FL2 i ponownie Abort | FL2 przechodzi w Aborted za każdym razem, FL1 kasuje komendę po odpowiedzi | FIL-30b | |
| 3.22 | FL1+FL2 | Przełączyć tryb fillera na HMI: produkcja, mycie, odpowietrzanie, wyłączony | Najpierw Abort, potem właściwy tryb PackML. Drugi filler nie reaguje | FIL-30b | |
| 3.23 | FL1 | Wywołać utratę inicjalizacji FL1 w czasie pracy rotatora i na jego postoju | Pracujący rotator przechodzi w Aborted, stojący w Stopped | FIL-30b | |
| 3.24 | FL1 | Clearing FL1 z kamerą rotatora na pozycji zadanej z ułamkiem milimetra (np. 123,4 mm), potem z kamerą odsuniętą | Na pozycji: rotator bez Abort. Odsunięta o ponad 0,25 mm: Abort rotatora | FIL-30b | |

## 4. Alarmy, ostrzeżenia i HMI

| Nr | Filler | Co zrobić | Oczekiwany wynik | Zadanie | Wynik |
|---|---|---|---|---|---|
| 4.1 | FL1+FL2 | Wywołać ostrzeżenia z listy FIL-52 w [HMI_zmiany.md](HMI_zmiany.md) | Ostrzeżenie widoczne na HMI, maszyna pracuje dalej, kasowanie działa | FIL-52 | |
| 4.2 | FL1+FL2 | Wywołać błąd Festo CPX, np. odłączając czujnik lub zawór | Ostrzeżenie pojawia się razem z opisem. Jeśli bez opisu, wydłużyć 500 ms w `MB_SendAlarm` | FIL-30b | |
| 4.3 | FL1+FL2 | Wywołać błąd napędu osi Y i P | Opis przy alarmie właściwego fillera: FL1 `52A1`/`54A1`, FL2 `56A1`/`58A1` | FIL-30b | |
| 4.4 | FL1 | Wywołać alarm osi R1–R4 i pompy próżniowej rotatora | Opis na panelu PDP przy właściwym alarmie. PLC wysyła numery 11–14 dla osi oraz 10 i 32 dla pomp | FIL-30b | |
| 4.5 | FL1 | Wywołać błąd PSE centrownika L, M i R | Opis przy właściwym alarmie (ALARM.43–45) | FIL-30b | |
| 4.6 | FL1+FL2 | Restart panelu HMI, potem wywołać alarm z opisem | Połączenie wraca, opis dochodzi. Znane ryzyko: tekst wysłany w chwili ponownego łączenia może przepaść | FIL-30b | |
| 4.7 | FL1+FL2 | Ustawić licznik na 65530 i przejść przez 65535 i 65536 | HMI liczy dalej poprawnie | FIL-71 | |
| 4.8 | FL2 | Zatrzymać i uruchomić produkcję | Statystyka wydajności zaczyna od zera | FIL-30b | |
| 4.9 | FL1 | Praca rotatora, pomp próżniowych i PSE kamery rotatora | Bez zmian: ruchy, alarmy i dane pomp na HMI. Kod przeniesiono do `worker_station` i `MB_SendAlarm_PDP` | FIL-30b, 48, 65 | |
| 4.10 | FL1 | Licznik sztuk i wydajność na HMI: produkuje tylko FL1, tylko FL2, potem oba | Tylko FL2: dane FL2. W pozostałych przypadkach dane FL1 | FIL-30b | |
| 4.11 | FL1 | Globalny stan PackML na HMI (%MW1237) przy FL2 w produkcji i w innym trybie | FL2 w produkcji: tryb i stan FL2, w innym trybie: FL1 | FIL-30b | |
| 4.12 | FL1 | Pozycja kamery rotatora na HMI (%MW1247) | Zgodna z rzeczywistą, dokładność 0,1 mm | FIL-30b | |

## 5. Zbiornik, mycie i odpowietrzanie (na wodzie)

Warunek: wyjaśniony punkt 0.2.

| Nr | Filler | Co zrobić | Oczekiwany wynik | Zadanie | Wynik |
|---|---|---|---|---|---|
| 5.1 | FL1+FL2 | Regulacja poziomu w produkcji | Zawór A otwiera się poniżej MIN i zamyka ok. 1 s po MAX | FIL-51 | |
| 5.2 | FL1+FL2 | Stop, alarm i E-stop w trakcie napełniania | Zawór A się zamyka | FIL-51 | |
| 5.3 | FL1+FL2 | Tryb zbiornika 2 „Keep level” | Tylko regulacja poziomu, ciśnienie zrzucone na starcie | – | |
| 5.4 | FL1+FL2 | Zrzut ciśnienia przy pełnym zbiorniku | Odczyt wyraźnie poniżej 0,2 bar. Inaczej mycie i opróżnianie będą czekać bez limitu czasu i bez alarmu | FIL-19 | |
| 5.5 | FL1+FL2 | Zasymulować przepełnienie (czujnik HH = 0) | Alarm, zawory zamknięte, A zamknięty do skasowania. Alarm wraca, jeśli stan trwa | FIL-19 | |
| 5.6 | FL1+FL2 | Tryb Emptying: Stop w trakcie opróżniania. W czasie spustu kolektora nacisnąć Reset, po przejściu w Stopped ponownie Reset i Start | PackML zostaje w Stopping, aż kolektor spuści się przez J (10 s) i wyłączą się uszczelnienia, dopiero potem Stopped. Reset w Stopping nic nie robi, nic się nie rozlewa. Nowe opróżnianie rusza po ponownym Reset i Start | FIL-30a, FIL-75 | |
| 5.7 | FL2 | Start mycia i start odpowietrzania | Sekwencja rusza, HMI nie pokazuje pracy fillera | FIL-30a | |
| 5.8 | FL1+FL2 | Pełne mycie CIP: przyłącze, zbiornik, dysze, przedmuch, dren | Wszystkie etapy po kolei, sygnały zgodne ze stacją CIP | FIL-50, 55, 63 | |
| 5.9 | FL1+FL2 | Stop w różnych krokach mycia | Brak rozlania, mycie można wznowić albo bezpiecznie zakończyć | FIL-50b | |
| 5.10 | FL1+FL2 | Przerwać komunikację ze stacją CIP w trakcie mycia i ją przywrócić | Po 5 s `CIP_CommOk` = FALSE, mycie czeka i potem rusza dalej | FIL-50c | |
| 5.11 | FL1+FL2 | Czasy mycia: jedna sekcja kolektora (%MW475), opróżnianie jedną dyszą (%MW3144), mycie wlotu A (%MW474) | Czasy zgodne z HMI. Uwaga: opróżnianie trwa teraz 32 × ustawiony czas | FIL-50 | |
| 5.12 | FL1+FL2 | Przedmuch | Najpierw 30 s dmuchania przez wlot, potem tyle cykli dysz, ile ustawiono | FIL-50 | |
| 5.13 | FL1+FL2 | Mycie dysz i odpowietrzanie: obserwować grupy wylewek | Grupy i kolejność jak w tabeli FIL-70 w [HMI_zmiany.md](HMI_zmiany.md) | FIL-66, FIL-70 | |
| 5.14 | FL1+FL2 | Odpowietrzanie: ciśnienie, poziom i czas jednej grupy | Stabilne, czas grupy wyraźnie poniżej 180 s | FIL-66, FIL-70 | |
| 5.15 | FL1+FL2 | Odpowietrzanie bez przepływu na jednej dyszy | Alarm braku przepływu po ok. 10 s, odpowietrzanie się kończy | FIL-53b | |
| 5.16 | FL1+FL2 | Mycie lub odpowietrzanie na jednym fillerze i produkcja lub opróżnianie na drugim, w obie strony | Fillery nie blokują się nawzajem, dreny są osobne | FIL-56 | |
| 5.17 | FL1+FL2 | Wybrać na HMI tryb Emptying, Reset, Start | Zmiana trybu: Aborted. Po Resecie Idle, HMI pokazuje „Emptying”. Start uruchamia opróżnianie, po jego końcu PackML sam przechodzi do Stopped | FIL-75 | |
| 5.18 | FL1+FL2 | Alarm, E-stop i zmiana trybu na HMI w trakcie opróżniania | Opróżnianie się kończy, PackML w Aborted. Po Resecie nic nie rusza samo | FIL-75 | |
| 5.19 | FL1+FL2 | Po opróżnianiu wrócić kolejno do trybów Production, Cleaning i Venting | Każdy tryb działa jak wcześniej, zawory Bürkert po Resecie w pozycji dla danego trybu | FIL-75 | |
| 5.20 | FL1+FL2 | Opróżnianie przy podłączonym MC | MC dostaje tryb fillera 3 (Stop) i tryb PackML 7. Wózki stoją albo jadą tylko przy zgodzie `xSafeToMoveCarriers` | FIL-75 | |
| 5.21 | FL1+FL2 | Opróżnianie z różnym czasem spustu przez F (%MW3112: 0, 10 i 60 s), trace ciśnienia w zbiorniku | Spust trwa zadany czas, przy 0 jest pomijany i A się nie otwiera. Podczas spustu zbiornik bez ciśnienia, ciecz z rurociągu spływa do zbiornika. Regulacja ciśnienia rusza dopiero po zamknięciu A | – | |
| 5.22 | FL1+FL2 | Opróżnianie, gdy zbiornik jest pusty już po spuście przez F | Sekwencja się nie zatrzymuje. Sprawdzić, czy ciśnienie zdąży narosnąć przed sekcjami O–S | – | |
| 5.23 | FL1+FL2 | Tryb Emptying: w trakcie opróżniania zmiana trybu albo alarm (e-stop wciśnięty: osobno). Zaraz potem Reset | PackML jest w Aborted, po Reset w Clearing do końca spustu kolektora (J 10 s, uszczelnienia wyłączone), dopiero potem Stopped. Po e-stopie zawory i uszczelnienia wyłączają się od razu, bez czekania | FIL-75 | |
| 5.24 | FL1+FL2 | Pełne mycie do końca, bez Stop. Osobno: alarm albo zmiana trybu w trakcie mycia i zaraz potem Reset | Po końcu mycia PackML jest w Stopping, aż dysze wrócą, potem Stopped. Po alarmie Reset trzyma Clearing do końca spustu kolektora | FIL-50b | |
| 5.25 | FL1+FL2 | Emptying, mycie i odpowietrzanie: Stop w czasie dojazdu dysz do pozycji mycia. Osobno: zmiana trybu w tym czasie i zaraz potem Reset | Dysze kończą dojazd (ruch nie jest przerywany), PackML do tego czasu jest w Stopping albo Clearing, dopiero potem Stopped. Lampki osłon nie pokazują odblokowania, gdy dysze jadą po Stop. Po dojeździe uszczelnienia zostają włączone do Reset | FIL-75 | |
| 5.26 | FL1+FL2 | Zawory J1 i J2: Emptying, mycie i odpowietrzanie, potem odłączyć krańcówkę J2 i powtórzyć otwarcie i zamknięcie | Oba zawory ruszają razem. Bez krańcówki J2 sekwencja czeka i jest alarm J2 (ALARM.52/53), nie J1. Wyjścia i krańcówki J2 zgodne z docs/HMI_zmiany.md | J1 i J2 z powrotem | |

## 6. Dozowanie

| Nr | Filler | Co zrobić | Oczekiwany wynik | Zadanie | Wynik |
|---|---|---|---|---|---|
| 6.1 | FL1+FL2 | Ustawić i sprawdzić pozycje wszystkich 32 zaworów Bürkert | Każdy zawór potwierdza pozycję | FIL-25, FIL-61 | |
| 6.2 | FL1+FL2 | Wysłać parametry Bürkertów po zmianie receptury i po restarcie | Odczyt zwrotny zgodny, bez błędów komunikacji | FIL-61 | |
| 6.3 | FL1+FL2 | Konfiguracja i strojenie Bürkertów z ekranu fillera (FL1 po zmianie z punktu 0.9) | Ruszają się tylko zawory tego fillera, po strojeniu parametry zapisują się ponownie | FIL-30a | |
| 6.4 | FL1+FL2 | To samo polecenie podczas produkcji tego fillera, potem podczas produkcji drugiego | Pierwsze jest ignorowane. Drugie działa i nie wpływa na produkujący filler | FIL-30a | |
| 6.5 | FL1+FL2 | Produkcja 30 min: rozrzut dawki i trend korekty, ważenie próbek z 32 dysz | Dawki w tolerancji, rozrzut nie większy niż przed zmianami | FIL-04, FIL-07 | |
| 6.6 | FL1+FL2 | Ustawić %MW128 (start dozowania podczas zjazdu) i powtórzyć ważenie | Dawka bez zmian, brak rozprysku | FIL-06 | |
| 6.7 | FL1+FL2 | Trace końca dozowania | N1 rusza w górę zaraz po zamknięciu ostatniego zaworu | FIL-07 | |
| 6.8 | FL1+FL2 | Zmiana pozycji Bürkerta w trakcie dozowania (%MW422–424), kilka receptur | Zawór otwiera się dodatkowo w zadanym zakresie dawki i wraca. Krótszy czas, dawka w tolerancji | FIL-60 | |
| 6.9 | FL2 | Zakres min/max: min tuż powyżej dawki, potem powrót | Wszystkie butelki NOK, filler pracuje dalej. Po powrocie OK | FIL-30a | |
| 6.10 | FL1+FL2 | Normalne dozowanie z kontrolą braku impulsów | Brak fałszywych NOT_OK. Bez impulsu przez 500 ms dysza się zamyka i jest ostrzeżenie | FIL-68 | |
| 6.11 | FL1+FL2 | Wykrywanie wycieków: szczelne dysze, mały wyciek, duży wyciek | Bez alarmu; ostrzeżenie z numerem dyszy; alarm 146 i zamknięty zawór N. Dobrać progi 50 i 200 impulsów | FIL-68 | |
| 6.12 | FL1+FL2 | Kapanie z dysz między zwolnieniem nośnika a wyjazdem rynienki | Brak kropel na nośniku i butelkach | FIL-08 | |

## 7. Przepływomierze IO-Link

| Nr | Filler | Co zrobić | Oczekiwany wynik | Zadanie | Wynik |
|---|---|---|---|---|---|
| 7.1 | FL1+FL2 | Odczyt 32 dysz na wodzie | Gęstość ok. 998 g/l, sensowna temperatura i przepływ, wartości ujemne wyświetlane poprawnie | FIL-69 | |
| 7.2 | FL1+FL2 | Próg gęstości > 0, odłączyć jeden przepływomierz, potem kabel Ethernet modułu | Po 10 s ostrzeżenie WARN.8. `xFlowIOL_ModuleOk` = FALSE po odłączeniu modułu | FIL-69 | |
| 7.3 | FL1+FL2 | Próg poniżej gęstości produktu: dozowanie, mycie, odpowietrzanie | Brak ostrzeżenia WARN.7 | FIL-69 | |
| 7.4 | FL1+FL2 | Próg powyżej gęstości produktu | Ostrzeżenie WARN.7 z numerem dyszy, maszyna pracuje dalej | FIL-69 | |

## 8. Test końcowy

| Nr | Filler | Co zrobić | Oczekiwany wynik | Zadanie | Wynik |
|---|---|---|---|---|---|
| 8.1 | FL1+FL2 | Trace czasów faz cyklu | Tabela czasów i porównanie z budżetem cyklu | FIL-01, FIL-02 | |
| 8.2 | FL1+FL2 | E-stop, osłony i rygle przy każdym kroku cyklu | Bezpieczne zatrzymanie, lista kontrolna podpisana | FIL-29 | |
| 8.3 | FL1+FL2 | Praca przez 2 h na docelowej wydajności 200 szt./min | Brak zgubionych sztuk i alarmów krytycznych, dawki w tolerancji | FIL-13 | |

## Historia listy

| Data | Zmiana |
|---|---|
| 23.12.2026 | Pierwsza wersja: testy po zadaniach FIL-03 do FIL-72 i FIL-30b do partii 2 grupy C |
| 23.12.2026 | FIL-30b, partia 3 grupy C: nowe testy 2.17–2.19, uzupełniony 1.8, z 1.3 usunięta emulacja E3D |
| 23.12.2026 | FIL-30b, partia 4 grupy C: nowe testy 3.18–3.21 |
| 23.12.2026 | FIL-30b, partia 5 grupy C: nowe testy 3.22, 3.23, 4.10 i 4.11 |
| 23.12.2026 | FIL-30b, partia 6 grupy C i pozycja kamery rotatora: nowe testy 2.20, 2.21, 3.24 i 4.12 |
| 28.12.2026 | FIL-30b, etap 4 (`worker_machine`, `MAN_INIT`): nowe testy 1.13–1.15 i 2.22–2.26 |
| 28.12.2026 | FIL-74, blokada kolizji osi P: nowe testy 0.12 i 2.27–2.31, zmieniony 2.25 |
| 28.12.2026 | Jedna pozycja dozowania centrownika PSE, „Go” tylko w trybie ręcznym: nowe testy 2.32–2.34 |
| 28.12.2026 | FIL-75, Emptying jako tryb PackML: nowe testy 5.17–5.20, zmieniony 5.6 |
| 29.12.2026 | Opróżnianie: czas spustu z HMI, ciśnienie dopiero po spuście: nowe testy 5.21 i 5.22 |
| 29.12.2026 | Opróżnianie: PackML czeka w Stopping i Clearing na koniec spustu kolektora: zmieniony 5.6, nowy 5.23 |
| 29.12.2026 | Mycie: PackML czeka w Stopping i Clearing na koniec sekwencji: zmieniony 2.6, nowy 5.24 |
| 29.12.2026 | PackML czeka w Stopping i Clearing także na koniec ruchu dysz do pozycji mycia: nowy 5.25 |
| 29.12.2026 | Zawory J1 i J2 z powrotem zamiast jednego J: zmieniony 1.12, nowy 5.26 |
