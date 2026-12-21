# Symulacja produkcji (cyfrowy bliźniak) – jak uruchomić

Symulator `symulacja_produkcji.html` pokazuje maszynę w 3D oraz panele PLC i HMI. Stan pobiera na żywo z symulacji PLC FL1 w Machine Expert. Pomiędzy nimi działają dwa elementy:

```
Machine Expert (symulacja M262)  ⇄  me_bridge_bg.py (skrypt w ME)  ⇄ UDP 5030/5031 ⇄  twin_relay.py  ⇄ HTTP 8766 ⇄  przeglądarka
```

Gałąź: **`twin-simulation`** (tylko tam jest kod twina w PLC: `TWIN_TEST`, `GVL_Twin`).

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
- Log mostu: `%TEMP%\me_bridge_bg.log`.

## 4. Symulator w przeglądarce

Otwórz `docs\symulacja_produkcji\symulacja_produkcji.html`, np. dwuklikiem. Plik działa także z `file://`, ale musi mieć obok siebie folder `models\`.

1. Wybierz **Model CL200**.
2. Status połączenia widać w górnym pasku i w panelu **PLC na żywo**: czerwony – rozłączony (brak `twin_relay.py`), pomarańczowy – pośrednik OK, brak danych z ME (most nie działa albo aplikacja niezalogowana), zielony – połączony. Klik w znacznik w górnym pasku przewija do panelu. Sekcje panelu PLC zwijają się (stan jest zapamiętywany). Następnie:
   - **Safety: wszystko OK** – wpisuje stany bezpieczeństwa z PDP.
   - **Wejścia z modelu** – potwierdzenia zaworów, centrownika i rynienki, poziom i ciśnienie w zbiorniku.
   - **Osie symulowane** – N1, P1 i rotatory liczone w PLC, bo symulator nie podnosi Sercos.
   - **Maskuj komunikację** – ukrywa alarmy braku PSE, PDP, FL2, MC i CPX.
   - **Model MC + interfejs MC** – symulowany Multicarrier: Start/Done, numery nośników, `xSafeToMoveCarriers`.
3. W panelu **HMI** zostaw zaznaczone **HMI ready**. Panel co 2 s zapisuje gotowość HMI, tak jak prawdziwy UniTouch.
   - Parametry i receptura (jeden system dla symulacji i PLC), lewy panel:
     1. **1. Receptura**: baza z dysku albo przez pośrednik (ścieżka, pusta = `def.sqlite` w repozytorium; zapamiętywana), wybór nalewarki FL1/FL2 i receptury, **Wczytaj recepturę**.
     2. **2. Butelka: profil i dobór nastaw**: profil wnętrza i **Zalecane nastawy** (pozycje i prędkości dozowania dopasowane do butelki).
     3. **3. Parametry**: liczba zmian względem receptury (zmienione suwaki mają pomarańczowe oznaczenie), **Przywróć wartości receptury**, **Wyślij do PLC** (receptura + zmiany; parametry FL2 trafiają do rejestrów FL1), **Odczytaj z PLC** (do suwaków), opcja wysyłki automatycznej po połączeniu.
   - Panel HMI → **Ustawienia → Receptura (z symulatora)** pokazuje ten sam zestaw parametrów w porównaniu z PLC i zapisuje zaznaczone.
   - Popupy, np. e-stopy i osłony, zwiniesz przyciskiem **▾** w nagłówku okna.
4. Wykonaj inicjalizację, a potem start produkcji, z panelu HMI albo przyciskami w panelu PLC.
5. Przycisk **Na żywo z PLC** pod widokiem 3D przełącza animację na stan z PLC: belka N1/P1, centrownik (wysokość i listwy), rynienki, zawory dysz i nośniki MC.

## Zatrzymanie

1. Uruchom ponownie `me_bridge_bg.py` w ME, co zatrzyma most.
2. `Ctrl+C` w oknie `twin_relay.py`.
3. Wyloguj się w ME.

## Typowe problemy

| Objaw | Co zrobić |
|---|---|
| `UDP port 5030 is in use` przy starcie mostu | Most jeszcze działa: uruchom skrypt raz, żeby go zatrzymać, potem drugi raz. Jeśli port trzyma Windows (po zatrzymaniu), odczekaj chwilę i spróbuj ponownie. |
| „aplikacja wylogowana, most czeka na ponowne zalogowanie” | Po ponownym zalogowaniu (np. po pobraniu programu) most wznawia pracę sam. |
| Panel pokazuje „Brak twin_… w PLC” | W PLC jest program bez kodu twina: skompiluj i pobierz FL1 z gałęzi `twin-simulation`. |
| `subscribe refused … Invalid variable reference` dla poprawnych zmiennych | Uchwyt online ME po pobraniu programu jest nieaktualny: most odnawia go sam; jeśli nie pomaga, zatrzymaj i uruchom most ponownie. |
| Wpisana wartość z HMI wraca do 0 | Zmienna nie jest na liście zapisu mostu (`tools\twin_test\hmi_write_vars.txt`, generowana przez `build_hmi_data.py`); błąd jest w oknie pośrednika. |
| Strona nie łączy się z PLC | Sprawdź, czy działa `twin_relay.py` (http://127.0.0.1:8766/status) i czy most w ME jest uruchomiony. |
