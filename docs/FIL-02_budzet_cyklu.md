# FIL-02: budżet czasu cyklu

Stan: 28.12.2026, propozycja do zatwierdzenia. Czasy **policzone** z kodu (`main`) i receptur FL1 (`L7_fl.sqlite`), nie zmierzone. Program bez zmian.

## Cel

200 szt./min z 32 dysz jednego fillera to cykl **9,6 s**. Podawane dotąd 11,3 s to 32 butelki przy 170 szt./min, czyli przy prędkości projektowej. Nie znaleziono pomiaru, który by to potwierdzał, więc brakujące 1,7 s też jest założeniem. Rzeczywisty czas da FIL-01.

## Wnioski

1. O cyklu decyduje dozowanie: 2,3–10 s w recepturach, najczęściej 4 s. Reszta pracy fillera to ok. 3,5 s.
2. Skróty z FIL-05, FIL-06 i FIL-08 są w programie, ale **wyłączone**: ich pozycje mają w recepturach wartość 0.
3. Włączenie skrótów i zmiana parametrów daje typowo **1,25 s** (0,6–1,4 s), bez zmian w PLC. To mniej niż 1,7 s, resztę trzeba znaleźć w MC lub dozowaniu.
4. Czas MC nie jest znany. Przy założonych 2,0 s w 9,6 s mieści się dziś 15 z 28 receptur, a po skrótach 22.

## Proponowany budżet

| Faza | Dziś, typowo [s] | Budżet [s] | Skąd oszczędność |
|---|---|---|---|
| Od Start z MC do dysz na dole | 1,8 | 1,15 | FIL-05, FIL-10, opóźnienie dysz |
| Start dozowania (zerowanie liczników) | 0,1 | 0 | FIL-06 |
| Dozowanie, do zamknięcia ostatniego zaworu | 4,0 (do 10) | 5,4 | limit dla receptury, FIL-12 |
| Podniesienie dysz i otwarcie centrownika | 1,25 | 0,8 | FIL-08, FIL-10, opóźnienie korekty |
| Wymiana sygnałów z MC po dozowaniu | 0,25 | 0,25 | FIL-09 odrzucone |
| Wymiana wózków przez MC | nieznany | 2,0 | **do uzgodnienia z MC** |
| **Razem** | | **9,6** | bez rezerwy |

Każde 0,1 s krócej w MC to 0,1 s więcej na dozowanie.

## Oszczędności

Każda liczona osobno, wartość typowa. Nakładają się, więc nie można ich sumować: razem dają ok. 1,25 s.

| Zmiana | Parametr | Dziś | Propozycja | Zysk [s] |
|---|---|---|---|---|
| Przyspieszenia N1 (FIL-10) | %MW200–203 | zwykle 1000 mm/s² | 3000 mm/s² | 0,7 |
| Zwolnienie nośnika w ruchu (FIL-08) | %MW130 | 0 (wył.) | po wyjściu dysz z szyjek | 0,25 |
| Zjazd podczas zamykania centrownika (FIL-05) | %MW115 | 0 (wył.) | nad szyjką butelki | 0,25 |
| Opóźnienie dysz względem centrownika | %MW212 | 0,2–0,5 s | 0 | 0,2 |
| Dozowanie w trakcie zjazdu (FIL-06) | %MW128 | 0 (wył.) | tuż nad pozycją dolną | 0,1 |
| Opóźnienie liczenia korekty (FIL-07) | %MW6150 | zwykle 0,6 s | 0,3 s | tylko razem z FIL-08 |

Pozycje FIL-05 i FIL-08 wymagają wymiarów od konstrukcji (FIL-28). Przyspieszenia trzeba sprawdzić na momencie osi, a korektę na wadze. **FIL-08 włączać dopiero po poprawce A z [FIL-29](FIL-29_bezpieczenstwo.md)**, bo dotyczy tej samej zgody na ruch wózków.

## Receptury

Czas fillera bez MC. „Dla MC” to czas, który zostaje do 9,6 s po skrótach.

| Receptura | Dawka | Dozowanie [s] | Filler dziś [s] | Po skrótach [s] | Dla MC [s] | Mieści się przy MC 2,0 s |
|---|---|---|---|---|---|---|
| 23.SUPERNOVA 240 ML | 223 | 10,0 | 13,5 | 12,2 | -2,58 | **nie** |
| 21.TROY 750ML PET | 741 | 6,0 | 9,6 | 8,3 | 1,34 | **nie** |
| 13.1 REEF 400ML ODRZYWKA | 393 | 6,0 | 9,5 | 8,2 | 1,42 | **nie** |
| 27.DOVE 700ML | 700 | 6,0 | 9,4 | 8,2 | 1,45 | **nie** |
| 5.BISNAGA 200ML | 195 | 6,0 | 8,7 | 8,1 | 1,52 | **nie** |
| 12.BABY 400ML szampon | 404 | 6,0 | 8,7 | 7,6 | 1,97 | **nie** |
| 20. BOTTLE 750 ML | 765 | 5,5 | 8,8 | 7,6 | 2,04 | tak |
| 8.TULIP 200ML | 197 | 5,3 | 8,6 | 7,4 | 2,19 | tak |
| 14.SIMPLE 400ML | 402 | 5,0 | 8,6 | 7,3 | 2,34 | tak |
| 11.SUNSILK 350 ml | 345 | 5,0 | 8,3 | 7,1 | 2,50 | tak |
| 17. lux 500ml | 200 | 5,0 | 8,2 | 7,0 | 2,56 | tak |
| 22.RAL 3020 750ML Pump | 500 | 5,0 | 8,2 | 7,0 | 2,56 | tak |
| Mech | 272 | 4,5 | 7,9 | 6,7 | 2,93 | tak |
| 13.REEF 400ML | 393 | 4,0 | 7,5 | 6,2 | 3,42 | tak |
| 9.200ml tulip atomizer | 201 | 4,0 | 7,4 | 6,1 | 3,45 | tak |
| 18.SAIDECAR 675ML | 770 | 4,0 | 7,3 | 6,1 | 3,54 | tak |
| 24.DOVE 90ML | 93 | 4,0 | 7,2 | 6,0 | 3,55 | tak |
| 7.0 SIMPLE 200ml - Bottle TRANSP | 200 | 4,0 | 7,2 | 6,0 | 3,55 | tak |
| 32. ROUND 400ML PUMP | 393 | 4,0 | 6,5 | 5,9 | 3,65 | tak |
| 1.1 GODFATHER 50ml - CZARNA BUTELKA | 52 | 3,0 | 7,2 | 5,9 | 3,72 | tak |
| 28. MINI 55ml | 52 | 3,0 | 7,2 | 5,9 | 3,72 | tak |
| 4.SIMPLE 125ML | 125 | 3,7 | 7,1 | 5,8 | 3,77 | tak |
| 12.1 BABY 400ML CIENKIE DYSZE | 412 | 3,5 | 6,9 | 5,5 | 4,06 | tak |
| 2.1 BABY 75ml - ZOLTA BUTELKA - SZAMPON | 78 | 3,0 | 6,7 | 5,5 | 4,15 | tak |
| 25.DOVE 250ML | 257 | 3,5 | 6,0 | 5,4 | 4,15 | tak |
| 6.BOSTON 200ML | 204 | 3,0 | 6,4 | 5,2 | 4,45 | tak |
| 29. BOSTON 900 ML | 925 | 3,0 | 6,2 | 5,0 | 4,57 | tak |
| 10.BOSTON 300ML | 274 | 2,3 | 5,7 | 4,4 | 5,17 | tak |

Czas dozowania to wartość zadana z receptury (`BURKERT.DOSING.TIME`), do której PLC dostraja zawory. Rzeczywisty może być inny.

## Założenia do sprawdzenia w FIL-01

- Zamknięcie i otwarcie centrownika oraz ruch rynienki: po 0,4 s.
- Przejście sygnałów między taskami: 0,12 s na początku i 0,25 s na końcu. Czas odpowiedzi MC i RPI Ethernet/IP nie są wliczone.
- Zjazd wstępny do 60 % drogi dysz, zwolnienie nośnika na 40 % drogi powrotnej nad pozycją oczekiwania.
- Brak czekania na ciśnienie, poziom zbiornika i butelki.

## Do uzgodnienia z MC

1. Czas od `Done[2]` i `xSafeToMoveCarriers` do następnego `Start[0]` z nową partią. Budżet zakłada 2,0 s.
2. RPI Ethernet/IP i czas odpowiedzi MC na każdy z trzech sygnałów `Done`.
3. Czy MC może ruszyć od razu po `xSafeToMoveCarriers`, bez czekania na `Done[2]`?

Budżet zatwierdził: ____________________  Data: ____________
