# Cum adaugi un articol nou în shop

Ca să adaugi o hăinuță, o pălărie sau o culoare de pisică, pui o imagine și un fișier în proiect.

## Pașii

1. **Pune imaginea PNG** în `assets/Cat_clothes/`.
2. **Duplică un articol existent.** În Godot, în panoul FileSystem, deschide `items/`, dă clic dreapta pe `joben.tres`, alege **Duplicate** și dă-i un nume nou, de exemplu `fular_rosu.tres`.
3. **Deschide copia** și completează câmpurile în Inspector (vezi tabelul de mai jos).
4. **Salvează**.
5. **Pornește jocul** și deschide shop-ul. Articolul apare în tab-ul lui, ordonat după preț.

## Câmpurile

| Câmp | Ce pui | Exemplu |
| --- | --- | --- |
| Id | Un nume unic, fără spații sau diacritice | `fular_rosu` |
| Display Name | Numele afișat când ții mouse-ul pe articol | Fular roșu |
| Category | Tab-ul: Clothes (haine), Hats (pălării și accesorii) sau Color (culoarea pisicii) | Hats |
| Price | Prețul în pești; 0 înseamnă că jucătorul îl are de la început | 25 |
| Icon | Lasă gol: iconița se decupează automat din imagine | gol |
| Layer | Imaginea de la pasul 1, trasă din FileSystem | `fular_rosu.png` |

!! Salvarea reține articolele după Id, deci cei care l-au cumpărat l-ar pierde, dacă s-ar schimba Id-ul.

Pisica poartă câte un singur articol din fiecare tab. Un tab complet nou, de exemplu pentru pantofi, are nevoie de cod.

## Dacă ceva nu merge

Un articol completat greșit nu apare în shop, iar Godot afișează o eroare cu numele fișierului.

| Ce vezi | Ce faci |
| --- | --- |
| „articolul are nevoie de id si layer” | Completează Id și Layer |
| „id-ul … este deja folosit” | Schimbă Id-ul; de obicei a rămas cel al articolului duplicat |
| Articolul nu apare și nu e nicio eroare | Verifică dacă fișierul `.tres` este direct în `items/` și uită-te în celelalte tab-uri |
| Haina stă strâmb pe pisică | Imaginea nu e pe pânza de 1920×1080 sau desenul e mutat față de pisică |
| Iconița e foarte mică | Au rămas pixeli rătăciți în imagine; șterge-i sau pune o iconiță în câmpul Icon |
