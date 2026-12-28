# FIL-29: przegląd funkcji bezpieczeństwa w PLC

Stan: 28.12.2026, gałąź `main`. Przegląd samego kodu, **bez zmian w programie i bez prób na maszynie**. Dotyczy FL1 i FL2, wspólny kod jest taki sam. Rotator i program PDP nie były sprawdzane.

Właściwe funkcje bezpieczeństwa (E-stop, osłony, rygle, STO) realizuje sterownik safety po stronie PDP. PLC fillera dostaje z niego stany przez sieć i na ich podstawie zezwala na ruch. Poniższe punkty dotyczą tej drugiej warstwy.

## Wynik dla punktów z zadania

| Punkt | Wynik |
|---|---|
| Mapowanie bitów safety z PDP | Spójne w FL1 i FL2. Znaczenie bitów trzeba potwierdzić z programem PDP (pytania niżej) |
| Maskowanie bitów 22–31 w `estopStatus` | Uzasadnione, zostawić. Te bity nie są E-stopami: 22–30 to główne zawory powietrza, 31 to safety napędów PSE. PLC czyta je przed maską (`worker_safety`) |
| `safetySim = FALSE` | OK. Wartość jest wpisywana w każdym cyklu (`config`), nie da się jej zmienić z HMI |
| Blokada `nozzleSafetyPos` | Niepełna, ustalenia 2 i 5 |
| `en_limit := FALSE` przy jogu N1 | Potwierdzone, jog N1 nie ma żadnego limitu, ustalenie 3 |

## Ustalenia

### 1. Zgoda na ruch wózków MC nie sprawdza, czy pozycja dysz jest znana (ważne)

`worker_mc_filler:34–50`. W fillerze produkującym `xSafeToMoveCarriers` wymaga otwartego centrownika i pozycji N1 nie niższej niż oczekiwanie. Nie sprawdza jednak, czy N1 jest zbazowana.

Na początku bazowania PLC wpisuje osi pozycję 0 tam, gdzie akurat stoi (`MAN_INIT`, krok `N1_SET_POS`). Jeśli dysze są wtedy opuszczone, a centrownik otwarty, MC dostaje zgodę na ruch. Podobnie może być po restarcie sterownika, zależnie od pozycji podanej przez napęd.

Potwierdzone 28.12.2026: MC rusza wózkami, gdy dostanie `xSafeToMoveCarriers`. Wózki mogą więc ruszyć przy opuszczonych dyszach. **To najpilniejsza poprawka.**

Propozycja: zgoda tylko przy zbazowanej N1 i bez trwającego bazowania. `axisYhomed` trzeba wtedy kasować także na początku bazowania.

### 2. Jog osi poziomej P1 nie sprawdza wysokości dysz (ważne)

`MOTIONS_JOG:30`, `MOTIONS_P1_GUARD`. Jog sprawdza tylko odległość od drugiego fillera. Ruch P1 z opuszczonymi dyszami jest możliwy. Przy bazowaniu i jeździe do pozycji czujnik góry jest wymagany.

Propozycja: jog P1 tylko przy `nozzleSafetyPos`, ze stopem po utracie sygnału.

### 3. Jog dysz N1 bez limitów i bez warunku trybu ręcznego (ważne)

`MAN_NOZZLES_CENTR`, `MOTIONS_JOG:27`, `XYZ_Jog_FB`:
- Brak limitu pozycji w jogu i programowego limitu osi. P1 ma limit od -1 do 900 mm.
- Polecenie działa niezależnie od trybu ręcznego i pracy fillera. Dotyczy to też jogu P1.
- Taca jest sprawdzana tylko przy naciśnięciu, a czujniki dysz (`xNozzleBarrierOK`) wcale. Jazda do pozycji sprawdza oba przez cały ruch.
- HMI osobno wysyła start i stop. Po utracie połączenia HMI–PLC w trakcie jogu stop nie dojdzie i oś jedzie dalej. PLC nie nadzoruje połączenia z HMI.
- Alarm, wyjście z trybu ręcznego i utrata safety nie kasują polecenia jogu.

Prędkość jogu jest mała, najwyżej ok. 12,5 mm/s.

Propozycja: zezwolenie na jog tylko w trybie ręcznym i poza pracą, kasowanie polecenia po alarmie i utracie zasilania, limity N1, nadzór przycisku (HMI odświeża bit, PLC zatrzymuje po ok. 0,5 s ciszy).

### 4. Po utracie komunikacji z PDP zostaje ostatni stan safety (niski priorytet)

`stSafetyIn`, `worker_mc_filler:68–75`. Jeśli PDP przestanie nadawać, PLC dalej widzi ostatnie `fillerRDY` i `estopComplete`. Po 5 s jest alarm, który zatrzymuje pracę, ale nie zdejmuje zezwolenia z napędów N1 i P1. N1, P1 i PSE mają sprzętowe STO (potwierdzone 28.12.2026), więc E-stop nie zależy od tej komunikacji. Działanie STO sprawdza próba 4.

Propozycja: brak watchdoga PDP traktować jak brak `fillerRDY`, z krótszym czasem.

### 5. Ruch P1 z niepełną kontrolą wysokości dysz (średnie)

- `MAN_AX_PUSH_POS:86`: czujnik góry jest wymagany do startu, ale jego utrata w trakcie ruchu nie zatrzymuje osi.
- `FB_NOZZLE_POS_CLEAN:110–128`: P1 rusza z dyszami w pozycji 0 i bez sprawdzenia czujnika. W innych miejscach wymagane jest -10 mm (`N1_P1_SAFETY_POS`). Zwykle P1 już stoi w pozycji oczekiwania, więc ruchu nie ma.

Propozycja: jeden warunek dla wszystkich ruchów P1 w `MOTIONS_P1_GUARD`.

### 6. Drobne

- `worker_unlock`: `DoorLock` uwzględnia własny filler i MC, bez drugiego fillera. Nie steruje ryglem, w FL2 wpływa na lampki ES12–ES14. W FL1 lampki sprawdzają oba fillery i MC.
- FL1 ma maskę bitów 22–31 w `stSafetyIn` i drugi raz w `worker_safety_hmi`, FL2 tylko w drugim miejscu. Różni się przez to stan wysyłany przez OPC UA.
- `worker_safety_hmi`, kroki 120 i 450: warunek końca okna używa odwróconych stanów rygli, więc okno może zamknąć się za wcześnie. Dotyczy tylko HMI.
- Wyjścia `SafetyReset`, `ExtEstop`, `Latch`, `ResetSafetyValve` są liczone, ale nie są podłączone do modułów wyjść. `KeyReset` i `UnlockDoor` nie mają źródła.
- Osłony `CS40_*` mają na stałe TRUE, a wyłączanie osłon z HMI zmienia tylko wskazania. Pozostałość po starej maszynie.

## Propozycja poprawek 1–3 (niewdrożona)

**Decyzja z 28.12.2026: zapisane, na razie nie wdrażamy.** Do czasu wdrożenia A wózki MC mogą ruszyć przy opuszczonych dyszach, np. na początku bazowania.

Zmiany są takie same w FL1 i FL2. Nie wymagają zmian w HMI.

**A. Zgoda dla MC** (`worker_mc_filler`, `MAN_INIT`)
- Filler produkujący: dodatkowo zbazowana N1 (`axisYhomed`) i działająca komunikacja z jej napędem.
- Filler nieprodukujący i mycie: dodatkowo ważna pozycja P1 (`MOTIONS_P1_GUARD.xPosValid`).
- `axisYhomed` kasowane w kroku `N1_HOME_INIT`, przed wpisaniem pozycji 0. Wraca po udanym bazowaniu.
- Skutek: po restarcie PLC wózki ruszą dopiero po inicjalizacji **obu** fillerów, także tego, który nie produkuje.

**B. Jog P1** (`MOTIONS_P1_GUARD`)
- Oba kierunki tylko przy `nozzleSafetyPos`. Utrata sygnału w trakcie zatrzymuje oś i zgłasza istniejący alarm `xMBErr_HNozzleDriveSafetySensor`.
- Skutek: przed jogiem P1 trzeba podnieść dysze do czujnika.

**C. Jog N1 i P1** (`MOTIONS_JOG`)
- Tylko w trybie ręcznym, poza pracą i inicjalizacją, przy załączonym zasilaniu (`emergencyDelayed`). W innym przypadku polecenie jest kasowane, więc oś nie ruszy sama po powrocie zasilania.
- Jedno naciśnięcie działa najwyżej 10 s (do ok. 12,5 cm), potem trzeba nacisnąć ponownie. To ogranicza ruch po utracie połączenia z HMI.
- N1 w górę: stop na czujniku góry.
- N1 w dół: tylko po bazowaniu, z limitem pozycji i kontrolą tacy przez cały ruch.
- Skutek: alarm wyłącza tryb ręczny. Po skasowaniu alarmu trzeba wyjść z „Nastawy FL1/FL2” i wejść ponownie, żeby użyć jogu.

Do ustalenia: najniższa dopuszczalna pozycja N1. W recepturach największa to 390 mm, stąd propozycja 400 mm na początek. To nie jest wartość z mechaniki.

## Działa poprawnie w kodzie

- N1 i P1 mają zezwolenie tylko przy `estopComplete` i `fillerRDY`. Zanika od razu, wraca po 2 s.
- Utrata `fillerRDY` zatrzymuje dozowanie i cykl, zamyka zawory i spuszcza ciśnienie ze zbiornika.
- Napędy PSE centrownika zatrzymują się po utracie `fillerRDY` w FL1.
- Czujnik góry dysz: brak sygnału oznacza „niebezpiecznie”, więc przerwany przewód blokuje ruch.
- W konfiguracji urządzeń `main` nie ma włączonego trybu symulacji.

## Pytania do osoby od PDP i safety

1. Co oznaczają bity 0–21 `estopStatus`, `doorsStatus` i `traplockStatus`?
2. Z czego składa się `fillerRDY`: E-stop, osłony, rygle? Czy jest wspólny dla FL1 i FL2?
3. ~~Czy N1, P1 i napędy PSE mają sprzętowe STO?~~ Tak, wszystkie (28.12.2026).
4. ~~Czy MC rusza wózkami przy `xSafeToMoveCarriers = 1`?~~ Tak (28.12.2026).

## Lista kontrolna na maszynie

Próby na obu fillerach, bez produktu. Testy 1.5–1.8 i 8.2 są w [testy_na_maszynie.md](testy_na_maszynie.md).

| Nr | Co zrobić | Oczekiwany wynik | FL1 | FL2 |
|---|---|---|---|---|
| 1 | Naciskać po kolei każdy E-stop | Właściwy opis na HMI, napędy bez zezwolenia | | |
| 2 | Otwierać po kolei każdą osłonę i rygiel | Właściwy opis na HMI, napędy bez zezwolenia | | |
| 3 | Zmierzyć STO N1, P1 i PSE przy E-stopie i otwartej osłonie | Napięcie STO zanika niezależnie od PLC | | |
| 4 | Odłączyć sieć od PDP na postoju, potem nacisnąć E-stop | Napędy tracą moment mimo braku sieci | | |
| 5 | Dysze opuszczone, centrownik otwarty, wózki zablokowane: restart PLC i bazowanie. Obserwować `xSafeToMoveCarriers` | Sygnał 0 do końca bazowania. **Obecny kod prawdopodobnie da 1** | | |
| 6 | Dysze opuszczone, bez butelek: krótki jog P1 | Brak ruchu. **Obecny kod pozwala na ruch** | | |
| 7 | Jog N1 w górę z dużym zapasem do końca osi, w trakcie odłączyć HMI. E-stop pod ręką | Oś staje. **Obecny kod prawdopodobnie jej nie zatrzyma** | | |
| 8 | E-stop w trakcie jogu, przycisk trzymany, potem powrót zasilania | Oś nie rusza sama | | |
| 9 | Ruch P1 do pozycji z HMI, w trakcie odłączyć czujnik góry dysz | Oś staje z alarmem. **Obecny kod tego nie sprawdza** | | |

Sprawdził (safety): ____________________  Data: ____________
