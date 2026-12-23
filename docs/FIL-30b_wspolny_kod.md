# FIL-30b: wspólny kod FL1 i FL2

FL1 i FL2 zostają osobnymi projektami Machine Expert. Wspólne pliki mają tę samą treść, a pilnuje tego skrypt `tools/fl_sync.py`.

## Zmiana we wspólnym kodzie

1. Wprowadź zmianę w jednym projekcie (zwykle FL1) i zapisz go w Machine Expert.
2. Przed commitem przenieś ją do drugiego projektu:
   ```
   python tools/fl_sync.py przenies
   ```
3. Otwórz drugi projekt ponownie w Machine Expert i skompiluj oba.

Skrypt sam rozpoznaje, który projekt był zmieniony od ostatniego commitu. Jeśli plik zmieniono w obu, pomija go i prosi o wskazanie źródła (`--z fl1` albo `--z fl2`). Nowy plik trzeba dodać w obu projektach w Machine Expert.

## Kontrola

- `python tools/fl_sync.py sprawdz` pokazuje różnice spoza listy wyjątków.
- `python tools/fl_sync.py instaluj` włącza tę kontrolę przed `git push`. Wykonać raz na każdym komputerze.

## Lista wyjątków

`tools/fl_sync_wyjatki.txt` zawiera pliki, które mogą się różnić, oraz pliki istniejące tylko w jednym projekcie. W etapach 3 i 4 lista ma się skracać.

Jeśli plik z listy zmieniono tylko w jednym projekcie, `przenies` wypisze go jako WYJATEK. Trzeba wtedy samemu sprawdzić, czy drugi projekt potrzebuje tej samej zmiany.

Gałąź twin-simulation ma dodatkową listę `tools/fl_sync_wyjatki_twin.txt` dla kodu symulacji w FL1.

Skrypt nie obejmuje konfiguracji urządzeń, zadań, list zmiennych sieciowych (NVL), trace'ów ani wizualizacji.
