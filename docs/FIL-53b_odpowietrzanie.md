# FIL-53b: odpowietrzanie, przegląd kodu i zmiany (17.12.2026)

Przegląd kroków na stronie `docs/symulacja_odpowietrzania_FL1.html` (worker_autoVenting, FB_AUTO_VENTING). Zmiany w FL1 i FL2.

| # | Uwaga | Decyzja |
|---|---|---|
| 1 | Odpowietrzanie nie otwiera zaworu N | poprawione: N otwierany dopiero w 100 (wcześniej w 50), warunek `outOK` w 100, zamykany w END i ERROR_END |
| 2 | Tryb dawką stały, parametry trybów czasowych nie działają | usunięte `param.ventingByDose`, `nozzleGroup`, `nozlleOpen`, `nozzleDelay`, `rinseOn`, `rinseOff` i rejestry 400482, 400483, 400485, 400488; tolerancja na brak poziomu niskiego to stała 6 s |
| 3 | `TON_NoFlow` bez wyjścia, alarm braku przepływu nie występuje | poprawione, opis niżej |
| 4 | 110 OPEN_DRAIN_VALVES bez sprawdzania Stop i alarmu | poprawione, także 290 ALL_BY_DOSE_CLOSE |
| 5 | 540: martwe gałęzie i `dosingTimeOk` | 540 idzie do 500 (kolejny cykl) albo do płukania; usunięte wejście `dosingTimeOk` i jego liczenie w worker_autoVenting |
| 6 | END i ERROR_END: dysze tylko `close := TRUE` | poprawione: `open := FALSE` i `close := TRUE` |
| 7 | worker 1000 nie zamyka uszczelnienia i nie odsuwa kolektora po przerwaniu | zostaje |
| 8 | Komentarz w 60 mówił, że gałąź 80 jest nieaktywna | komentarz poprawiony |
| 9 | `inputValve` (wyjście PumpInput bez przypisania) | usunięty z FB_AUTO_VENTING; zawór A steruje `tankVolume` |
| 10 | X nie ma na P&ID | X jest w FL2; bez zmian w kodzie |
| 11 | Martwe kroki | usunięte: FB 10–30, 130, 200–370 (tryby czasowe), 810–840, akcja `nozzlesOrder`; worker 10, 20 |

**Alarm braku przepływu (`ALL_BY_DOSE_WAIT`).** Co 1 s FB porównuje licznik każdej dyszy z poprzednią próbką. Gdy otwarta dysza poniżej dawki nie ma nowych impulsów, a jest Purge ready, poziom niski i otwarte J1, J2, liczy się `TON_NoFlow` (10 s). Po czasie: `state.errNoFlow := TRUE`, przejście do END, worker ustawia `xMBErr_NoFlowDuringVenting`. Liczniki zerowane w `HSC_SYNC`.

**Do sprawdzenia przy uruchomieniu:**
- Symulator ustawia `CIP_Purge_ready` i `CIP_DrainValveOpen` na TRUE. Jeśli liczniki przepływomierzy w symulacji nie rosną, odpowietrzanie skończy się po 10 s alarmem braku przepływu (wcześniej po 180 s błędem czasu dozowania).
- `inputValve` zostaje w FB_FILLER, FB_PLC_DOSING, MAN_WORK_MFILL, WORK_ALL, WORK_CLR, WORK_ERR i worker_actuators (wyjście PumpInput bez przypisania). Usunięcie całości to osobna zmiana.
- Nieużywane parametry `deltaModeStop`, `delayStartVenting`, `setPointSTOP`, `deltaLevel`, `maxTimeWork` są nadal ustawiane w worker_autoVenting.
