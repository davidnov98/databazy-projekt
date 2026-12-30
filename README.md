Formula F1 zavody DBT
# Dataset
[Formula F1](https://github.com/rfordatascience/tidytuesday/tree/main/data/2021/2021-09-07)


# Formula 1: dimenzionálny model a ELT proces v dbt

Projekt z predmetu Databázové systémy, Univerzita Konštantína filozofa v Nitre (UKF).

**Autori:** Andrej Denko, David Novotný

## Obsah

1. [Úvod a popis zdrojových dát](#1-úvod-a-popis-zdrojových-dát)
2. [Dimenzionálny model](#2-dimenzionálny-model)
3. [ELT proces v dbt](#3-elt-proces-v-dbt)
4. [Vizualizácia dát](#4-vizualizácia-dát)
5. [Štruktúra repozitára](#5-štruktúra-repozitára)

---

## 1. Úvod a popis zdrojových dát

Tento projekt vznikol v rámci predmetu Databázové systémy na Univerzite Konštantína filozofa v Nitre (UKF). Cieľom je navrhnúť dimenzionálny model nad dátami z Formuly 1 a vytvoriť automatizovaný ELT proces pomocou nástroja dbt nad databázou PostgreSQL.

### 1.1 Voľba datasetu

Pre projekt sme zvolili dataset **Formula 1 Races** z iniciatívy TidyTuesday (týždeň 37, 2021), ktorého pôvodným zdrojom je databáza **Ergast Motor Racing Data**. Obsahuje kompletnú históriu Majstrovstiev sveta Formuly 1 od sezóny 1950.

Dataset sme si vybrali z týchto dôvodov:

- **Prirodzená relačná štruktúra.** Dáta sú rozdelené do 13 prepojených tabuliek s jasnými primárnymi a cudzími kľúčmi, takže sú vhodné na demonštráciu transformácie do dimenzionálneho modelu.
- **Jasne oddeliteľné fakty a dimenzie.** Výsledky pretekov sú merateľné udalosti (body, kolá, časy), zatiaľ čo jazdci, tímy, okruhy a preteky tvoria popisný kontext.
- **Dostatočný objem a dlhá história.** Dáta pokrývajú viac ako 70 sezón, desiatky tisíc výsledkov a státisíce časov kôl.
- **Zrozumiteľná doména.** Interpretácia výsledkov nevyžaduje špeciálne odborné znalosti.
- **Verejná dostupnosť.** Dáta sú dostupné vo formáte CSV. Databáza Ergast je publikovaná pod licenciou Attribution-NonCommercial-ShareAlike 3.0 Unported, takže ju možno využiť na nekomerčné, školské účely.

Zdroje dát:

- Ergast Motor Racing Data: <https://ergast.com/mrd/db/#csv>
- TidyTuesday 2021, týždeň 37: <https://github.com/rfordatascience/tidytuesday/tree/main/data/2021/2021-09-07>

### 1.2 Podporovaný biznis proces

Dáta podporujú proces **organizácie, vyhodnocovania a evidencie pretekov Formuly 1**. Každá sezóna (`seasons`) pozostáva z pretekov (`races`), ktoré sa konajú na okruhoch (`circuits`). V každom preteku štartujú jazdci (`drivers`) za konkrétne tímy (`constructors`). Najprv prebehne kvalifikácia určujúca štartovú pozíciu, potom samotné preteky, počas ktorých sa merajú časy kôl a evidujú zastávky v boxoch. Výsledkom je konečné poradie a pridelené body. Z nich sa priebežne počítajú poradia jazdcov a konštruktérov v šampionáte.

### 1.3 Typy údajov

| Typ údajov | Príklady |
|---|---|
| Identifikátory a kľúče | `raceId`, `driverId`, `circuitRef` |
| Kategorické / textové | mená jazdcov, názvy tímov, národnosť, status (napr. „Finished", „Engine") |
| Číselné (miery) | `points`, `laps`, `grid`, `position`, `milliseconds` |
| Časové | dátum a čas pretekov, časy kôl, trvanie zastávok |
| Geografické | `lat`, `lng`, `alt` okruhov, krajina, mesto |
| Odkazy | `url` na stránky Wikipédie |

### 1.4 Zameranie analýzy

Analýza je zameraná na **výkonnosť jazdcov a konštruktérov** a využíva faktovú tabuľku výsledkov pretekov. Cieľom je odpovedať na otázky ako:

- Ktorí jazdci a tímy získali najviac bodov a víťazstiev v jednotlivých sezónach?
- Aký vplyv má štartová pozícia na konečné umiestnenie?
- Ako sa líši výkonnosť tímov na rôznych okruhoch a v rôznych krajinách?
- Aké sú najčastejšie dôvody nedokončenia pretekov a ako sa menia v čase?
- Ako sa vyvíjali najrýchlejšie kolá a spoľahlivosť áut naprieč dekádami?

### 1.5 Popis tabuliek zdrojového datasetu

Zdrojový dataset pozostáva z 13 CSV súborov, ktoré zodpovedajú 13 tabuľkám pôvodnej databázy.

| Tabuľka | Obsah a význam v doméne |
|---|---|
| `circuits` | Okruhy: názov, mesto, krajina, GPS súradnice a nadmorská výška. Určuje, kde sa preteky konajú. |
| `constructors` | Konštruktéri (tímy): názov a národnosť. Tím vyvíja a prevádzkuje autá. |
| `drivers` | Jazdci: meno, dátum narodenia, národnosť, stále číslo a trojpísmenový kód. |
| `seasons` | Sezóny (roky) šampionátu s odkazom na Wikipédiu. |
| `races` | Jednotlivé Veľké ceny: sezóna, poradové číslo kola, okruh, dátum a čas štartu. |
| `results` | Výsledky pretekov: jeden riadok pre jazdca v preteku (štartová a cieľová pozícia, body, kolá, čas, najrýchlejšie kolo, status). Základná tabuľka pre analýzu výkonnosti. |
| `status` | Číselník stavov ukončenia („Finished", „Collision", „Engine" a pod.). |
| `qualifying` | Výsledky kvalifikácie: pozícia a časy v segmentoch Q1, Q2, Q3. |
| `lap_times` | Časy jednotlivých kôl každého jazdca v preteku a jeho poradie po kole. |
| `pit_stops` | Zastávky v boxoch: číslo zastávky, kolo, čas a trvanie. |
| `driver_standings` | Priebežné poradie jazdcov v šampionáte po každom preteku (body, pozícia, víťazstvá). |
| `constructor_standings` | Priebežné poradie konštruktérov po každom preteku. |
| `constructor_results` | Body získané konštruktérom v konkrétnom preteku. |

### 1.6 ERD pôvodnej dátovej štruktúry

Diagram znázorňuje všetkých 13 tabuliek zdrojového datasetu a ich vzťahy. Centrom modelu je tabuľka `races`, na ktorú sa viažu všetky tabuľky s údajmi o pretekoch. Jazdci a konštruktéri sa pripájajú cez tabuľky `results`, `qualifying` a ďalšie. Tabuľky `lap_times` a `pit_stops` majú zložený primárny kľúč.

![ERD pôvodnej dátovej štruktúry](diagram/Formula_dbt_model_povodny.png)

*Obrázok 1: ERD pôvodnej dátovej štruktúry (13 tabuliek).*

Zdrojová databáza Ergast nemá vynútené cudzie kľúče. Vzťahy v diagrame sú preto logické a vychádzajú zo zhodných názvov stĺpcov a z popisu v data dictionary datasetu.

---

## 2. Dimenzionálny model

Zdrojové dáta sme transformovali do dimenzionálneho modelu typu **Star Schema**. Model má jednu faktovú tabuľku `fact_race_result` a štyri dimenzie: `dim_driver`, `dim_constructor`, `dim_circuit` a `dim_race`. Dimenzie nie sú medzi sebou prepojené, všetky sa napájajú priamo na fakt, čo zodpovedá definícii hviezdicovej schémy.

![STAR schéma](diagram/Formula_dbt_model_star.png)

*Obrázok 2: Dimenzionálny model (Star Schema).*

### 2.1 Zrnitosť faktovej tabuľky

Jeden riadok faktovej tabuľky predstavuje **výsledok jedného jazdca v jednom preteku**. Zrnitosť zodpovedá zdrojovej tabuľke `results`, do ktorej sme pripojili agregované údaje z kvalifikácie, zastávok v boxoch, časov kôl a priebežného poradia jazdcov. Všetky pripojené údaje sú pred pripojením agregované na úroveň (pretek, jazdec), takže pripojenie nemení počet riadkov faktu.

### 2.2 Faktová tabuľka `fact_race_result`

**Primárny kľúč:** `result_id` (identifikátor výsledku zo zdrojovej tabuľky `results`).

**Cudzie kľúče:**

| Stĺpec | Odkazuje na | Význam |
|---|---|---|
| `dim_race_race_id` | `dim_race.race_id` | preteky |
| `dim_driver_driver_id` | `dim_driver.driver_id` | jazdec |
| `dim_constructor_constructor_id` | `dim_constructor.constructor_id` | tím |
| `dim_circuit_circuit_id` | `dim_circuit.circuit_id` | okruh |

Kľúč okruhu sa do faktu dostáva cez tabuľku pretekov (`races`), kde je uložený v zdroji. Vďaka tomu nie je potrebné reťaziť dimenzie `dim_race` a `dim_circuit`, a model zostáva čistou hviezdicovou schémou.

**Metriky a atribúty:**

| Skupina | Stĺpce | Zdroj |
|---|---|---|
| Štart a cieľ | `grid_position`, `finish_position`, `position_order` | `results` |
| Body a kolá | `points`, `laps` | `results` |
| Čas pretekov | `race_time_ms` | `results` |
| Najrýchlejšie kolo | `fastest_lap_number`, `fastest_lap_rank`, `fastest_lap_time_ms`, `fastest_lap_speed_kmh` | `results` |
| Kvalifikácia | `qualifying_position`, `best_qualifying_ms` | `qualifying` |
| Zastávky v boxoch | `pit_stop_count`, `total_pit_duration_ms` | `pit_stops` |
| Časy kôl | `avg_lap_time_ms`, `laps_led` | `lap_times` |
| Priebežné poradie | `standing_points`, `standing_position`, `standing_wins` | `driver_standings` |
| Odvodené (window functions) | `season_points_cum`, `standing_position_change`, `driver_race_number` | vypočítané |
| Status | `status`, `status_group` | `status` |

Stĺpce `status` a `status_group` sú **degenerované dimenzie**: ide o popisné atribúty uložené priamo vo faktovej tabuľke, pre ktoré sme nevytvárali samostatnú dimenziu. `status_group` zaraďuje výsledok do troch skupín: `Finished` (dokončil), `Lapped` (dokončil s odstupom jedného alebo viacerých kôl) a `Did not finish` (nedokončil).

**Aditivita metrík:**

| Typ | Stĺpce | Poznámka |
|---|---|---|
| Aditívne | `points`, `laps`, `laps_led`, `pit_stop_count`, `total_pit_duration_ms` | možno sčítavať cez všetky dimenzie |
| Neaditívne | `grid_position`, `finish_position`, `qualifying_position`, `standing_position`, `fastest_lap_rank`, `avg_lap_time_ms`, `fastest_lap_time_ms`, `fastest_lap_speed_kmh`, `best_qualifying_ms` | má zmysel priemer, minimum alebo maximum |
| Semi-aditívne | `standing_points`, `standing_wins`, `season_points_cum` | sú kumulatívne, nemožno ich sčítavať naprieč pretekmi jednej sezóny |

Metriky z `qualifying`, `pit_stops`, `lap_times` a `driver_standings` môžu byť `NULL` pre preteky, pri ktorých zdroj tieto údaje neobsahuje (typicky staršie sezóny). Tabuľky sa preto pripájajú cez `LEFT JOIN`, aby sa výsledok pretekov nestratil.

### 2.3 Dimenzie

#### `dim_driver`

Údaje o jazdcoch. Vzťah k faktu: 1 : N (jazdec má veľa výsledkov).

| Stĺpec | Typ | Popis |
|---|---|---|
| `driver_id` | INT (PK) | identifikátor jazdca |
| `driver_ref` | VARCHAR(50) | textový identifikátor (business key) |
| `driver_number` | SMALLINT | stále číslo jazdca |
| `driver_code` | CHAR(3) | trojpísmenový kód (napr. HAM) |
| `first_name`, `last_name` | VARCHAR(50) | meno a priezvisko |
| `full_name` | VARCHAR(101) | celé meno |
| `birth_date` | DATE | dátum narodenia |
| `nationality` | VARCHAR(50) | národnosť |

#### `dim_constructor`

Údaje o konštruktéroch (tímoch). Vzťah k faktu: 1 : N.

| Stĺpec | Typ | Popis |
|---|---|---|
| `constructor_id` | INT (PK) | identifikátor tímu |
| `constructor_ref` | VARCHAR(50) | textový identifikátor (business key) |
| `constructor_name` | VARCHAR(100) | názov tímu |
| `nationality` | VARCHAR(50) | národnosť tímu |

#### `dim_circuit`

Údaje o okruhoch. Vzťah k faktu: 1 : N.

| Stĺpec | Typ | Popis |
|---|---|---|
| `circuit_id` | INT (PK) | identifikátor okruhu |
| `circuit_ref` | VARCHAR(50) | textový identifikátor (business key) |
| `circuit_name` | VARCHAR(100) | názov okruhu |
| `city` | VARCHAR(100) | mesto |
| `country` | VARCHAR(50) | krajina |
| `latitude`, `longitude` | DECIMAL(9,6) | GPS súradnice |
| `altitude_m` | SMALLINT | nadmorská výška v metroch |

#### `dim_race`

Údaje o pretekoch (Veľkých cenách) a ich zaradení v kalendári. Vzťah k faktu: 1 : N.

| Stĺpec | Typ | Popis |
|---|---|---|
| `race_id` | INT (PK) | identifikátor pretekov |
| `season_year` | SMALLINT | sezóna (rok) |
| `season_decade` | SMALLINT | dekáda sezóny, odvodený atribút |
| `round_number` | SMALLINT | poradie pretekov v sezóne |
| `race_name` | VARCHAR(100) | názov Veľkej ceny |
| `race_date` | DATE | dátum pretekov |
| `race_month` | TINYINT | mesiac pretekov, odvodený atribút |
| `race_time` | TIME | čas štartu |

Samostatnú dimenziu `dim_date` sme nevytvárali. Pretek sa koná v jeden deň a časové atribúty potrebné pre analýzu (rok, dekáda, mesiac) sú súčasťou `dim_race`.

Primárne kľúče dimenzií preberáme zo zdrojových identifikátorov zo staging vrstvy. V diagrame sú označené ako auto increment.

### 2.4 Typy SCD (Slowly Changing Dimensions)

| Dimenzia | Typ SCD | Zdôvodnenie |
|---|---|---|
| `dim_race` | **Typ 0** | Preteky sú ukončené historické udalosti. Ich atribúty (dátum, kolo, názov) sa po konaní nemenia. |
| `dim_circuit` | **Typ 1** | Zmeny sú zriedkavé a ide o opravy údajov (názov, súradnice). História nie je pre analýzu potrebná, preto sa hodnota prepíše. |
| `dim_constructor` | **Typ 1** | Zmena názvu tímu je v zdroji vedená ako nový konštruktér s vlastným identifikátorom, takže história sa zachová prirodzene. Pri existujúcom tíme sa údaje len opravujú. |
| `dim_driver` | **Typ 1** | Meno, dátum narodenia a národnosť sú stabilné údaje. Prípadná zmena je oprava chyby. |

Typ 2 sme nepoužili, pretože dataset je historický archív. Zmena atribútov dimenzií v čase nie je súčasťou analyzovaných otázok. Tím, za ktorý jazdec jazdí, je navyše uložený priamo vo faktovej tabuľke (`dim_constructor_constructor_id`), takže história príslušnosti jazdca k tímu sa zachováva bez SCD. Jediný atribút, pri ktorom by Typ 2 dával zmysel, je `driver_number` (jazdci si môžu číslo meniť), no v našich analýzach ho nepoužívame na porovnávanie v čase.

Dimenzie sú v dbt materializované ako tabuľky, ktoré sa pri každom behu `dbt run` prebudujú zo staging vrstvy. Prepísanie hodnôt zodpovedá správaniu SCD Typu 1.

### 2.5 Window functions vo faktovej tabuľke

Faktová tabuľka využíva tri window functions, ktoré počítajú odvodené metriky v CTE `windowed`:

| Stĺpec | Funkcia | Definícia | Účel |
|---|---|---|---|
| `season_points_cum` | `SUM() OVER` | súčet bodov jazdca v sezóne, partícia `driver_id, season_year`, poradie podľa `round_number, result_id` | kumulatívne body jazdca počas sezóny |
| `standing_position_change` | `LAG() OVER` | pozícia v šampionáte po predchádzajúcich pretekoch mínus aktuálna pozícia, rovnaká partícia a poradie | zmena pozície v poradí šampionátu, kladná hodnota znamená zlepšenie, v prvom preteku sezóny je `NULL` |
| `driver_race_number` | `ROW_NUMBER() OVER` | poradové číslo výsledku jazdca naprieč kariérou, partícia `driver_id`, poradie podľa `race_date, race_id, result_id` | koľký pretek v poradí jazdec absolvoval |

Podrobný SQL kód je uvedený v kapitole o transformácii.

---

## 3. ELT proces v dbt

Dáta spracúvame procesom ELT (Extract, Load, Transform) v databáze **PostgreSQL**, ktorú spravujeme cez **pgAdmin 4**. Transformácie sú automatizované nástrojom **dbt**. Nástroj MySQL Workbench sme použili len na vytvorenie diagramov (ERD a STAR schéma), samotné spracovanie prebieha výlučne v PostgreSQL.

Projekt používa medailónovú architektúru s tromi vrstvami a jednou reportovacou vrstvou. Všetky schémy sú v databáze `formula_dbt`.

| Vrstva | Schéma | Materializácia | Obsah | Umiestnenie v repozitári |
|---|---|---|---|---|
| Bronze | `bronze` | tabuľky (skript) | surové dáta z CSV súborov bez úprav | `formula_dbt/ingestion/` |
| Silver | `dbt_silver` | view | vyčistené a pretypované staging modely | `formula_dbt/models/staging/` |
| Gold | `dbt_gold` | tabuľka | dimenzie a faktová tabuľka | `formula_dbt/models/marts/` |
| Reporting | `dbt_reporting` | view | reportovacie modely pre vizualizácie | `formula_dbt/models/reporting/` |

Materializáciu určuje `dbt_project.yml`. Prefix `dbt_` vzniká spojením schémy z pripojenia (`dbt`) s hodnotou `+schema` z projektu (`silver`, `gold`, `reporting`).

```yaml
models:
  formula_dbt:
    staging:
      +materialized: view
      +schema: silver
    marts:
      +materialized: table
      +schema: gold
    reporting:
      +materialized: view
      +schema: reporting
```

Graf závislostí medzi modelmi (lineage) ukazuje tok dát zo zdrojov cez staging modely do dimenzií a faktovej tabuľky a ďalej do reportovacích modelov.

![Lineage graf dbt projektu](diagram/lineage_graph.png)

*Obrázok 3: Lineage graf dbt projektu.*

### 3.1 Extract

#### Zdrojové dáta a databáza

Zdrojové dáta tvorí 13 CSV súborov, ktoré sú súčasťou repozitára v priečinku `formula_dbt/ingestion/data/`. Importujeme ich do databázy **`formula_dbt`**, schémy **`bronze`**.

#### Import do bronze vrstvy

Skript v priečinku `ingestion/` vytvorí schému `bronze`, pre každý CSV súbor jednu tabuľku a naplní ich príkazom `\copy`. Skript sa spúšťa v nástroji `psql` z priečinka `ingestion/`, pretože cesty v príkazoch `\copy` (`./data/...`) sú relatívne k aktuálnemu adresáru.

Každá bronze tabuľka má stĺpce zhodné so zdrojovým CSV a dva technické stĺpce:

- `_source_file` je názov zdrojového súboru (predvolená hodnota),
- `_loaded_at` je čas načítania riadku (`now()`), podľa ktorého neskôr vyberáme najnovší záznam pri deduplikácii.

Príklad pre tabuľku `circuits`:

```sql
CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE bronze.circuits (
    circuitId INT,
    circuitRef VARCHAR(50),
    name VARCHAR(255),
    location VARCHAR(100),
    country VARCHAR(100),
    lat NUMERIC(10,5),
    lng NUMERIC(10,5),
    alt INT,
    url VARCHAR(255),

    _source_file TEXT DEFAULT 'circuits.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

\copy bronze.circuits (circuitId, circuitRef, name, location, country, lat, lng, alt, url)
FROM './data/circuits.csv'
WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
```

Vysvetlenie parametrov príkazu `\copy`:

| Parameter | Účel |
|---|---|
| `FORMAT csv` | súbor je vo formáte CSV (hodnoty v úvodzovkách, oddeľovač čiarka) |
| `HEADER true` | prvý riadok je hlavička a pri importe sa preskočí |
| `NULL '\N'` | zdrojové súbory značia chýbajúce hodnoty textom `\N`, ktorý sa pri importe prevedie na `NULL` |
| `ENCODING 'UTF8'` | súbory sa čítajú v kódovaní UTF-8 |
| zoznam stĺpcov | stĺpce sa mapujú explicitne, takže technické stĺpce `_source_file` a `_loaded_at` dostanú predvolené hodnoty |

PostgreSQL ukladá názvy stĺpcov zapísané bez úvodzoviek malými písmenami, preto sú v bronze vrstve stĺpce dostupné ako `circuitid`, `raceid` a podobne. Staging modely s týmito názvami pracujú.

#### Definícia zdrojov (`sources.yml`)

Bronze tabuľky sú v dbt zaregistrované ako zdroj `bronze` v súbore `models/sources.yml`. Staging modely sa na ne odkazujú funkciou `source()`, vďaka čomu dbt pozná závislosti medzi vrstvami a vie vytvoriť graf pôvodu dát (lineage).

```yaml
sources:
  - name: bronze
    schema: bronze
    tables:
      - name: circuits
        description: "Závodné okruhy"
      - name: races
        description: "Preteky"
      - name: results
        description: "Výsledky pretekov"
      # ... ďalších 10 tabuliek (spolu 13)
```

#### Staging modely (silver vrstva)

Pre každú zdrojovú tabuľku existuje jeden staging model `stg_<tabuľka>` v priečinku `models/staging/`, ktorý je zapísaný do schémy `dbt_silver`. Všetky modely majú rovnakú štruktúru:

1. CTE `source` načíta zdrojovú tabuľku a pomocou `ROW_NUMBER()` očísluje riadky s rovnakým kľúčom podľa `_loaded_at` zostupne (najnovší záznam má `rn = 1`).
2. Záverečný `SELECT` ponechá len riadky s `rn = 1` a nenulovým kľúčom, pretypuje stĺpce, odstráni nadbytočné medzery funkciou `TRIM` a premenuje stĺpce do tvaru `snake_case`.

Príklad `stg_circuits.sql`:

```sql
WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY circuitid ORDER BY _loaded_at DESC) AS rn
    FROM {{ source('bronze', 'circuits') }}
)
SELECT  circuitid::INT AS circuit_id,
        TRIM(circuitref) AS circuit_ref,
        TRIM(name) AS circuit_name,
        TRIM(location) AS city,
        TRIM(country) AS country,
        lat::NUMERIC(10,5) AS latitude,
        lng::NUMERIC(10,5) AS longitude,
        alt::INT AS altitude_m
FROM source
WHERE rn = 1 AND circuitid IS NOT NULL
```

Prehľad všetkých 13 staging modelov:

| Model | Zdroj | Kľúč deduplikácie | Hlavné úpravy |
|---|---|---|---|
| `stg_circuits` | `circuits` | `circuitid` | `TRIM`, premenovanie stĺpcov |
| `stg_constructors` | `constructors` | `constructorid` | `TRIM`, premenovanie stĺpcov |
| `stg_drivers` | `drivers` | `driverid` | `TRIM`, `UPPER` pre kód jazdca, zloženie `full_name` |
| `stg_seasons` | `seasons` | `year` | výber stĺpca `season_year` |
| `stg_status` | `status` | `statusid` | `TRIM`, premenovanie na `status_name` |
| `stg_races` | `races` | `raceid` | pretypovanie dátumu a času, premenovanie |
| `stg_results` | `results` | `resultid` | prevod času najrýchlejšieho kola na milisekundy, `UPPER` pre `position_text` |
| `stg_qualifying` | `qualifying` | `qualifyid` | prevod časov Q1, Q2, Q3 na milisekundy |
| `stg_lap_times` | `lap_times` | `raceid, driverid, lap` | výber stĺpcov a premenovanie |
| `stg_pit_stops` | `pit_stops` | `raceid, driverid, stop` | výber stĺpcov a premenovanie |
| `stg_driver_standings` | `driver_standings` | `raceid, driverid` | `UPPER` pre `position_text`, premenovanie |
| `stg_constructor_standings` | `constructor_standings` | `constructorstandingsid` | `UPPER` pre `position_text`, premenovanie |
| `stg_constructor_results` | `constructor_results` | `constructorresultsid` | `UPPER` a `TRIM` pre `status` |

Modely `stg_constructor_standings` a `stg_constructor_results` sú v silver vrstve k dispozícii, no dimenzionálny model ich nevyužíva, pretože analýza je zameraná na výkonnosť jazdcov a výsledky pretekov.

### 3.2 Load

Load fáza napĺňa gold vrstvu (schéma `dbt_gold`): štyri dimenzie a faktovú tabuľku. Modely sú v priečinku `models/marts/` a čítajú dáta zo staging modelov cez `ref()`.

#### Dimenzie

Dimenzie vychádzajú zo staging modelov takmer 1:1. Chýbajúce hodnoty textových atribútov nahrádzame hodnotou `unknown`, aby sa v reportoch nezobrazovali prázdne hodnoty.

`dim_circuit.sql`:

```sql
SELECT  c.circuit_id, c.circuit_ref, c.circuit_name, c.city, c.country,
        c.latitude, c.longitude, c.altitude_m
FROM {{ ref('stg_circuits') }} c
```

`dim_constructor.sql`:

```sql
SELECT  c.constructor_id, c.constructor_ref, c.constructor_name,
        COALESCE(c.nationality, 'unknown') AS nationality
FROM {{ ref('stg_constructors') }} c
```

`dim_driver.sql`:

```sql
SELECT  d.driver_id, d.driver_ref, d.driver_number,
        COALESCE(d.driver_code, 'unknown') AS driver_code,
        d.first_name, d.last_name, d.full_name, d.birth_date,
        COALESCE(d.nationality, 'unknown') AS nationality
FROM {{ ref('stg_drivers') }} d
```

`dim_race.sql` odvodzuje dekádu sezóny celočíselným delením a mesiac z dátumu. Spojenie so `stg_seasons` zabezpečí, že dimenzia obsahuje len preteky z existujúcich sezón.

```sql
SELECT  r.race_id, r.season_year,
        (r.season_year / 10 * 10)::INT AS season_decade,
        r.round_number, r.race_name, r.race_date,
        EXTRACT(MONTH FROM r.race_date)::INT AS race_month,
        r.race_time
FROM {{ ref('stg_races') }} r
JOIN {{ ref('stg_seasons') }} s ON s.season_year = r.season_year
```

#### Faktová tabuľka `fact_race_result`

Faktová tabuľka je zostavená v niekoľkých CTE:

| CTE | Účel |
|---|---|
| `base` | základ z `stg_results`, doplnený o okruh a sezónu z `stg_races` a o názov statusu zo `stg_status`, vypočíta `status_group` |
| `pit` | agregácia zastávok v boxoch na úroveň (pretek, jazdec): počet a celkové trvanie |
| `laps` | agregácia časov kôl na úroveň (pretek, jazdec): priemerný čas kola a počet kôl na čele |
| `joined` | pripojenie kvalifikácie, zastávok, časov kôl a priebežného poradia cez `LEFT JOIN`, najlepší kvalifikačný čas určuje funkcia `LEAST` |
| `windowed` | výpočet odvodených metrík pomocou window functions (kapitola 3.3.5) |
| záverečný `SELECT` | pripojenie dimenzií cez `JOIN` a výber stĺpcov do výslednej tabuľky |

Funkcia `LEAST` ignoruje hodnoty `NULL`, takže najlepší čas sa určí aj vtedy, ak jazdec nepostúpil do všetkých segmentov kvalifikácie.

Záverečné spojenia s dimenziami zabezpečujú referenčnú integritu: do faktu sa dostanú len riadky, ktoré majú záznam vo všetkých štyroch dimenziách.

Model obsahuje hooky, ktoré na čas behu modelu vypnú v plánovači PostgreSQL používanie vnorených cyklov (`nested loop`):

```sql
{{ config(
    pre_hook="SET enable_nestloop = off",
    post_hook="RESET enable_nestloop"
) }}
```

Bez nich plánovač volil pre spojenie nad window functions vnorené cykly a `dbt build` trval niekoľko minút. Nastavenie platí len pre reláciu, v ktorej sa model buduje, a po dokončení sa vráti na predvolenú hodnotu.

<details>
<summary>Úplný kód modelu fact_race_result.sql</summary>

```sql
{{ config(
    pre_hook="SET enable_nestloop = off",
    post_hook="RESET enable_nestloop"
) }}

WITH base AS (
    SELECT  res.result_id, res.race_id, res.driver_id, res.constructor_id,
            ra.circuit_id, ra.season_year, ra.round_number, ra.race_date,
            res.grid_position, res.finish_position, res.position_order,
            res.points, res.laps, res.race_time_ms, res.fastest_lap_number,
            res.fastest_lap_rank, res.fastest_lap_time_ms, res.fastest_lap_speed_kmh,
            st.status_name AS status,
            CASE
                WHEN st.status_name = 'Finished' THEN 'Finished'
                WHEN st.status_name LIKE '+% Lap%' THEN 'Lapped'
                ELSE 'Did not finish'
            END AS status_group
    FROM {{ ref('stg_results') }} res
    JOIN {{ ref('stg_races') }}  ra ON ra.race_id  = res.race_id
    JOIN {{ ref('stg_status') }} st ON st.status_id = res.status_id
),

pit AS (
    SELECT  race_id, driver_id, COUNT(*)::INT AS pit_stop_count,
            SUM(pit_duration_ms)::BIGINT AS total_pit_duration_ms
    FROM {{ ref('stg_pit_stops') }} GROUP BY race_id, driver_id
),

laps AS (
    SELECT  race_id, driver_id, AVG(lap_time_ms)::INT AS avg_lap_time_ms,
            COUNT(*) FILTER (WHERE lap_position = 1)::INT AS laps_led
    FROM {{ ref('stg_lap_times') }} GROUP BY race_id, driver_id
),

joined AS (
    SELECT  b.*, q.qualifying_position,
            LEAST(q.q1_ms, q.q2_ms, q.q3_ms) AS best_qualifying_ms,
            p.pit_stop_count, p.total_pit_duration_ms, l.avg_lap_time_ms, l.laps_led,
            s.points AS standing_points, s.standing_position, s.wins AS standing_wins
    FROM base b
    LEFT JOIN {{ ref('stg_qualifying') }} q ON q.race_id = b.race_id AND q.driver_id = b.driver_id
    LEFT JOIN pit p ON p.race_id = b.race_id AND p.driver_id = b.driver_id
    LEFT JOIN laps l ON l.race_id = b.race_id AND l.driver_id = b.driver_id
    LEFT JOIN {{ ref('stg_driver_standings') }} s ON s.race_id = b.race_id AND s.driver_id = b.driver_id
),

windowed AS (
    SELECT
        j.*,
        SUM(j.points) OVER (
            PARTITION BY j.driver_id, j.season_year
            ORDER BY j.round_number, j.result_id
        ) AS season_points_cum,
        LAG(j.standing_position) OVER (
            PARTITION BY j.driver_id, j.season_year
            ORDER BY j.round_number, j.result_id
        ) - j.standing_position AS standing_position_change,
        ROW_NUMBER() OVER (
            PARTITION BY j.driver_id
            ORDER BY j.race_date, j.race_id, j.result_id
        )::INT AS driver_race_number
    FROM joined j
)

SELECT  w.result_id, r.race_id AS dim_race_race_id, d.driver_id AS dim_driver_driver_id,
        c.constructor_id AS dim_constructor_constructor_id,
        ci.circuit_id AS dim_circuit_circuit_id,
        w.grid_position, w.finish_position, w.position_order,
        w.points, w.laps, w.race_time_ms,
        w.fastest_lap_number, w.fastest_lap_rank,
        w.fastest_lap_time_ms, w.fastest_lap_speed_kmh,
        w.qualifying_position, w.best_qualifying_ms,
        w.pit_stop_count, w.total_pit_duration_ms,
        w.avg_lap_time_ms, w.laps_led, w.standing_points,
        w.standing_position, w.standing_wins,
        w.season_points_cum, w.standing_position_change,
        w.driver_race_number, w.status, w.status_group
FROM windowed w
JOIN {{ ref('dim_race') }} r ON r.race_id = w.race_id
JOIN {{ ref('dim_driver') }} d ON d.driver_id = w.driver_id
JOIN {{ ref('dim_constructor') }} c ON c.constructor_id = w.constructor_id
JOIN {{ ref('dim_circuit') }} ci ON ci.circuit_id = w.circuit_id
```

</details>

#### Reportovacie modely

Nad gold vrstvou sú v priečinku `models/reporting/` vytvorené reportovacie modely. Sú materializované ako view v schéme `dbt_reporting` a z faktovej tabuľky a dimenzií pripravujú dáta pre vizualizácie v kapitole 4.

| Model | Obsah | Použité tabuľky | Vizualizácia |
|---|---|---|---|
| `rpt_constructor_wins` | pre každého konštruktéra počet štartov, počet víťazstiev a percento víťazstiev | `fact_race_result`, `dim_constructor` | 4.1 |
| `rpt_wins_nationality` | počet víťazstiev podľa národnosti jazdca | `fact_race_result`, `dim_driver` | 4.2 |
| `rpt_winner_age` | víťazi pretekov s vekom v deň pretekov a vekovou skupinou | `fact_race_result`, `dim_race`, `dim_driver` | 4.3 |
| `rpt_race_not_finished_decade` | počet štartov, počet nedokončených štartov a ich percento podľa dekád | `fact_race_result`, `dim_race` | 4.4 |
| `rpt_points_progress` | kumulatívne body a pozícia v šampionáte jazdca po každom kole | `fact_race_result`, `dim_race`, `dim_driver` | 4.5, 4.6 |

Spoločné definície v modeloch:

- **Víťazstvo** je výsledok s `finish_position = 1`. Víťazstvá sa počítajú ako počet rôznych pretekov (`COUNT(DISTINCT race_id)`), takže jeden pretek sa pre tím ani pre národnosť nezapočíta viackrát.
- **Štart** je výsledok jazdca v preteku. Do štartov sa nezapočítavajú výsledky so statusom `Did not qualify`, `Did not prequalify` a `Withdrew`, pretože jazdec v takých prípadoch na pretek nenaštartoval.
- **Nedokončený štart** je výsledok so `status_group = 'Did not finish'`. Jazdci, ktorí dokončili s odstupom kôl (`Lapped`), sa považujú za jazdcov, ktorí pretek dokončili.
- **Vek víťaza** sa určuje v celých rokoch ku dňu pretekov funkciou `AGE(race_date, birth_date)`.

<details>
<summary>Kód reportovacích modelov</summary>

`rpt_constructor_wins.sql`:

```sql
SELECT  c.constructor_name, c.nationality,
        COUNT(DISTINCT f.dim_race_race_id) AS races_started,
        COUNT(DISTINCT f.dim_race_race_id) FILTER (WHERE f.finish_position = 1)
        AS wins,
        ROUND(100.0 * COUNT(DISTINCT f.dim_race_race_id) FILTER (
            WHERE f.finish_position = 1
        ) / COUNT(DISTINCT f.dim_race_race_id), 1) AS win_percentage
FROM {{ ref('fact_race_result') }} f
JOIN {{ ref('dim_constructor') }} c ON c.constructor_id = f.dim_constructor_constructor_id
WHERE f.status NOT IN ('Did not qualify', 'Did not prequalify', 'Withdrew')
GROUP BY c.constructor_id, c.constructor_name, c.nationality
```

`rpt_wins_nationality.sql`:

```sql
SELECT d.nationality, COUNT(DISTINCT f.dim_race_race_id) AS wins
FROM {{ ref('fact_race_result') }} f
JOIN {{ ref('dim_driver') }} d ON d.driver_id = f.dim_driver_driver_id
WHERE f.finish_position = 1
GROUP BY d.nationality
```

`rpt_winner_age.sql`:

```sql
SELECT  r.race_id, r.season_year, r.race_name, r.race_date,
        d.full_name AS driver_name,
        (r.race_date - d.birth_date) AS age_diff,
        EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date))::INT AS age_at_win,
        CASE
            WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 21 THEN 1
            WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 26 THEN 2
            WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 31 THEN 3
            WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 36 THEN 4
            WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 41 THEN 5
            ELSE 6
        END AS age_group_order,
        CASE
            WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 21 THEN '<21'
            WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 26 THEN '21-25'
            WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 31 THEN '26-30'
            WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 36 THEN '31-35'
            WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 41 THEN '36-40'
            ELSE '41+'
        END AS age_group
FROM {{ ref('fact_race_result') }} f
JOIN {{ ref('dim_race') }} r ON r.race_id = f.dim_race_race_id
JOIN {{ ref('dim_driver') }} d ON d.driver_id = f.dim_driver_driver_id
WHERE f.finish_position = 1
```

`rpt_race_not_finished_decade.sql`:

```sql
SELECT  r.season_decade, COUNT(*) AS starts,
        COUNT(*) FILTER (WHERE f.status_group = 'Did not finish') AS dnf,
        ROUND(100.0 * COUNT(*) FILTER (WHERE f.status_group = 'Did not finish')
        / COUNT(*), 1) AS dnf_percentage
FROM {{ ref('fact_race_result') }} f
JOIN {{ ref('dim_race') }} r ON r.race_id = f.dim_race_race_id
WHERE f.status NOT IN ('Did not qualify', 'Did not prequalify', 'Withdrew')
GROUP BY r.season_decade
```

`rpt_points_progress.sql`:

```sql
SELECT  r.season_year, r.round_number, r.race_name,
        d.driver_ref, d.full_name AS driver_name,
        f.season_points_cum, f.standing_position
FROM {{ ref('fact_race_result') }} f
JOIN {{ ref('dim_race') }} r ON r.race_id = f.dim_race_race_id
JOIN {{ ref('dim_driver') }} d ON d.driver_id = f.dim_driver_driver_id
```

</details>

#### Validácia výsledkov

Správnosť dát kontrolujeme testami, ktoré sa spúšťajú príkazom `dbt test`. Projekt obsahuje spolu **54 testov**:

| Typ testu | Počet | Čo overuje |
|---|---|---|
| `not_null` | 33 | kľúče a povinné stĺpce neobsahujú `NULL` |
| `unique` | 15 | hodnoty primárnych kľúčov sa neopakujú |
| `relationships` | 4 | každý cudzí kľúč vo fakte existuje v príslušnej dimenzii |
| `accepted_values` | 1 | `status_group` obsahuje len hodnoty `Finished`, `Lapped`, `Did not finish` |
| singulárny test | 1 | faktová tabuľka je úplná a bez duplicít |

Generické testy sú definované v YAML súboroch v priečinku `models/`. Testy gold vrstvy sú v súbore `models/marts/marts.yml`:

```yaml
- name: fact_race_result
  columns:
    - name: dim_race_race_id
      data_tests:
        - not_null
        - relationships:
            arguments:
              to: ref('dim_race')
              field: race_id
```

**Singulárny test** `tests/assert_fact_rows_equals_results.sql` overuje úplnosť a jedinečnosť faktovej tabuľky. Test je úspešný, ak nevráti žiadny riadok:

```sql
(
    SELECT result_id FROM {{ ref('stg_results') }}
    EXCEPT
    SELECT result_id FROM {{ ref('fact_race_result') }}
)
UNION ALL
(
    SELECT result_id FROM {{ ref('fact_race_result') }}
    GROUP BY result_id HAVING COUNT(*) > 1
)
```

Prvá časť hľadá výsledky zo staging vrstvy, ktoré sa vo fakte nenachádzajú (napríklad kvôli chýbajúcemu záznamu v dimenzii). Druhá časť hľadá duplicitné hodnoty `result_id` vo fakte, teda porušenie zrnitosti.

### 3.3 Transform

Transformačné kroky sú implementované v dbt modeloch. Staging modely (silver) čistia a pretypúvajú dáta, modely gold vrstvy z nich tvoria dimenzionálny model.

#### 3.3.1 Čistenie dát

| Problém | Riešenie | Kde |
|---|---|---|
| Chýbajúce hodnoty zapísané ako `\N` | parameter `NULL '\N'` v príkaze `\copy` | `ingestion/` |
| Nadbytočné medzery v texte | `TRIM(...)` | staging modely |
| Nejednotná veľkosť písmen v kódoch | `UPPER(...)` pre kód jazdca, `position_text`, `status` | `stg_drivers`, `stg_results`, standings |
| Záznamy bez kľúča | `WHERE ... IS NOT NULL` | všetky staging modely |
| Neplatný formát časov | validácia regulárnym výrazom, inak `NULL` | `stg_results`, `stg_qualifying` |
| Chýbajúce textové atribúty v dimenziách | `COALESCE(..., 'unknown')` | `dim_driver`, `dim_constructor` |
| Zlúčenie detailných statusov do skupín | `CASE` výraz `status_group` | `fact_race_result` |

Čistenie textu v `stg_drivers`:

```sql
SELECT  driverid::INT AS driver_id,
        TRIM(driverref) AS driver_ref,
        UPPER(TRIM(code)) AS driver_code,
        TRIM(forename) || ' ' || TRIM(surname) AS full_name
        -- ...
FROM source
WHERE rn = 1 AND driverid IS NOT NULL
```

Zaradenie výsledku do skupiny podľa statusu (`fact_race_result`):

```sql
CASE
    WHEN st.status_name = 'Finished' THEN 'Finished'
    WHEN st.status_name LIKE '+% Lap%' THEN 'Lapped'
    ELSE 'Did not finish'
END AS status_group
```

Statusy typu `+1 Lap` alebo `+2 Laps` označujú jazdca, ktorý dokončil preteky s odstupom jedného či viacerých kôl. Všetky ostatné statusy okrem `Finished` (technická porucha, kolízia, diskvalifikácia a podobne) patria do skupiny `Did not finish`.

Kódovanie sme overili kontrolným dotazom nad `dim_circuit`, ktorý nenašiel žiadne poškodené znaky.

#### 3.3.2 Deduplikácia

Bronze tabuľky môžu obsahovať viac záznamov s rovnakým kľúčom, napríklad pri opakovanom spustení importu. Staging modely preto ponechajú vždy najnovšie načítaný záznam:

```sql
WITH source AS (
    SELECT *, ROW_NUMBER() OVER (
        PARTITION BY raceid, driverid, stop
        ORDER BY _loaded_at DESC
    ) AS rn
    FROM {{ source('bronze', 'pit_stops') }}
)
SELECT ...
FROM source
WHERE rn = 1
```

Kľúč v `PARTITION BY` zodpovedá prirodzenému kľúču tabuľky. Pri tabuľkách s jednoduchým primárnym kľúčom (napríklad `resultid`) je to jediný stĺpec, pri `lap_times` a `pit_stops` ide o zložený kľúč (`raceid, driverid, lap` alebo `raceid, driverid, stop`). Prehľad kľúčov je v tabuľke v kapitole 3.1.

Správnosť kľúča je dôležitá. V počiatočnej verzii `stg_pit_stops` chýbal stĺpec `stop` v `PARTITION BY`, takže zo všetkých zastávok jazdca v preteku zostala len jedna a metrika `pit_stop_count` bola vo fakte vždy 1. Chybu sme odhalili kontrolným dotazom `SELECT MAX(pit_stop_count) FROM dbt_gold.fact_race_result`. Po oprave kľúča vracia dotaz hodnotu 6.

#### 3.3.3 Pretypovanie (casty)

Staging modely explicitne pretypúvajú každý stĺpec, aby mali dáta v ďalších vrstvách definovaný dátový typ:

| Typ | Použitie | Príklad |
|---|---|---|
| `::INT`, `::BIGINT` | identifikátory, počty, milisekundy | `raceid::INT`, `milliseconds::BIGINT` |
| `::NUMERIC(p,s)` | body, súradnice, rýchlosť | `points::NUMERIC(6,2)` |
| `::DATE`, `::TIME` | dátum a čas pretekov | `date::DATE`, `time::TIME` |

Časy kôl a kvalifikácie sú v zdroji textové (napríklad `1:27.452`). Na výpočty ich prevádzame na milisekundy. Najprv regulárny výraz overí tvar `minúty:sekundy.tisíciny`, až potom sa text rozloží funkciou `SPLIT_PART` a prepočíta (`1:27.452` je 1 · 60 + 27,452 = 87,452 s, teda 87 452 ms):

```sql
CASE
    WHEN TRIM(q1) ~ '^[0-9]+:[0-9]{2}\.[0-9]{3}$'
    THEN ROUND((SPLIT_PART(TRIM(q1), ':', 1)::NUMERIC * 60
              + SPLIT_PART(TRIM(q1), ':', 2)::NUMERIC) * 1000)::INT
    ELSE NULL
END AS q1_ms
```

Hodnota, ktorá nezodpovedá formátu (napríklad `NULL` pre jazdca, ktorý nepostúpil do ďalšieho segmentu), sa zmení na `NULL` a nespôsobí chybu pretypovania. Rovnaký postup používa `stg_results` pre `fastest_lap_time_ms` a `stg_qualifying` pre `q1_ms`, `q2_ms` a `q3_ms`.

V gold vrstve pretypúvame výsledky agregácií, napríklad `COUNT(*)::INT`, `SUM(pit_duration_ms)::BIGINT` a `AVG(lap_time_ms)::INT`.

#### 3.3.4 Tvorba dimenzií a SCD

Dimenzie sú v dbt materializované ako tabuľky (`+materialized: table` pre priečinok `marts`) a pri každom behu `dbt run` sa prebudujú zo staging vrstvy. Použité typy SCD:

| Dimenzia | Typ SCD | Implementácia |
|---|---|---|
| `dim_race` | Typ 0 | atribúty pretekov sú odvodené z ukončených udalostí a nemenia sa, dimenzia neobsahuje stĺpce na sledovanie zmien |
| `dim_circuit` | Typ 1 | pri zmene údaju v zdroji sa pri ďalšom behu prepíše nová hodnota |
| `dim_constructor` | Typ 1 | rovnako, prepísanie hodnoty |
| `dim_driver` | Typ 1 | rovnako, prepísanie hodnoty |

Pri Type 1 sa história nezachováva. Dimenzie preto neobsahujú stĺpce `valid_from`, `valid_to` ani `is_current`, ktoré by sme potrebovali pri Type 2 (v dbt by sa realizoval cez snapshot). Zdôvodnenie výberu je v kapitole 2.4.

#### 3.3.5 Window functions vo faktovej tabuľke

Faktová tabuľka počíta tri odvodené metriky pomocou window functions v CTE `windowed`:

```sql
windowed AS (
    SELECT
        j.*,
        -- kumulatívne body jazdca v rámci sezóny
        SUM(j.points) OVER (
            PARTITION BY j.driver_id, j.season_year
            ORDER BY j.round_number, j.result_id
        ) AS season_points_cum,
        -- zmena pozície v šampionáte oproti predchádzajúcim pretekom
        LAG(j.standing_position) OVER (
            PARTITION BY j.driver_id, j.season_year
            ORDER BY j.round_number, j.result_id
        ) - j.standing_position AS standing_position_change,
        -- poradové číslo pretekov jazdca
        ROW_NUMBER() OVER (
            PARTITION BY j.driver_id
            ORDER BY j.race_date, j.race_id, j.result_id
        )::INT AS driver_race_number
    FROM joined j
)
```

| Metrika | Funkcia | Partícia | Poradie | Význam |
|---|---|---|---|---|
| `season_points_cum` | `SUM() OVER` | jazdec a sezóna | kolo, `result_id` | priebežný súčet bodov jazdca od začiatku sezóny po aktuálne preteky |
| `standing_position_change` | `LAG() OVER` | jazdec a sezóna | kolo, `result_id` | pozícia v šampionáte po predchádzajúcich pretekoch mínus aktuálna pozícia, kladná hodnota znamená zlepšenie |
| `driver_race_number` | `ROW_NUMBER() OVER` | jazdec | dátum, `race_id`, `result_id` | koľký pretek v kariére jazdec absolvoval |

Partícia (`PARTITION BY`) určuje, v rámci akej skupiny sa funkcia počíta (pre každého jazdca zvlášť, pri prvých dvoch metrikách aj pre každú sezónu zvlášť). Poradie (`ORDER BY`) určuje, v akom slede sa riadky spracúvajú. Stĺpec `result_id` je v poradí uvedený ako posledný, aby bol výsledok deterministický aj pri zhode v kole alebo dátume.

Pri prvých pretekoch jazdca v sezóne nie je predchádzajúca pozícia známa, preto je hodnota `standing_position_change` `NULL`.

### 3.4 Výsledky behu a použité verzie

Projekt sme spustili v nasledujúcom prostredí:

| Komponent | Verzia |
|---|---|
| dbt Core | 1.13.0-b1 (beta) |
| dbt-postgres | 1.11.0 |
| Databáza | PostgreSQL |

Príkaz `dbt run` úspešne vytvoril všetkých 23 modelov (13 staging, 5 gold a 5 reporting) a príkaz `dbt test` úspešne vykonal všetkých 54 testov bez varovaní.

```
Done. PASS=23 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=23
Done. PASS=54 WARN=0 ERROR=0 SKIP=0 NO-OP=0 REUSED=0 TOTAL=54
```

Počty riadkov v gold vrstve:

| Tabuľka | Počet riadkov |
|---|---|
| `dim_circuit` | 77 |
| `dim_constructor` | 211 |
| `dim_driver` | 853 |
| `dim_race` | 1 058 |
| `fact_race_result` | 25 220 |

---

## 4. Vizualizácia dát

Vizualizácie vychádzajú z reportovacích modelov dbt v schéme `dbt_reporting`, ktoré sú postavené nad faktovou tabuľkou a dimenziami v gold vrstve. Dotazy sme spúšťali v nástroji pgAdmin 4 (Query Tool), grafy sme vytvorili pomocou jeho funkcie Graph Visualiser a exportovali ich ako obrázky PNG. Obrázky aj SQL dotazy sú súčasťou repozitára v priečinku `formula_dbt/analyses/`, všetky dotazy sú v súbore `analytic_queries.sql`.

Dataset pochádza zo septembra 2021, preto je sezóna 2021 v ňom neúplná a končí 13. kolom. Týka sa to najmä vizualizácií 4.4 až 4.6, v ktorých sa sezóna 2021 vyskytuje. Hodnoty v interpretáciách sú odčítané z grafov, a preto sú približné.

### 4.1 Najúspešnejší konštruktéri

**Otázka:** Ktoré tímy majú v histórii Formuly 1 najviac víťazstiev?

**Zdroj dát:** `rpt_constructor_wins`

**Definícia:** Víťazstvom je výsledok na 1. mieste. Pre konštruktéra sa počíta počet rôznych pretekov, ktoré vyhral niektorý z jeho jazdcov.

**SQL dotaz:**

```sql
SELECT constructor_name, wins
FROM dbt_reporting.rpt_constructor_wins
ORDER BY wins DESC
LIMIT 10;
```

**Graf:**

![Víťazstvá konštruktérov](formula_dbt/analyses/rpt_constructor_wins.png)

*Obrázok 4: Desať konštruktérov s najvyšším počtom víťazstiev.*

**Interpretácia:** Graf zobrazuje desať tímov s najvyšším počtom víťazstiev. Najúspešnejšie je Ferrari s približne 240 víťazstvami, s odstupom nasleduje McLaren (približne 180). Mercedes a Williams majú podobný počet (približne 115 až 120), za nimi je Red Bull (približne 70). Zvyšných päť tímov (Team Lotus, Renault, Benetton, Tyrrell a Brabham) dosiahlo menej ako 50 víťazstiev. Ferrari je jediný tím, ktorý štartuje v šampionáte nepretržite od jeho vzniku v roku 1950, čo čiastočne vysvetľuje jeho náskok. Mercedes a Red Bull sa v šampionáte objavili neskôr, takže svoje počty dosiahli za kratšie obdobie.

### 4.2 Víťazstvá podľa národnosti jazdcov

**Otázka:** Z akých krajín pochádzajú víťazní jazdci?

**Zdroj dát:** `rpt_wins_nationality`

**Definícia:** Víťazstvom je výsledok na 1. mieste. Každý pretek sa pre národnosť víťaza počíta najviac raz.

**SQL dotaz:** Dotaz používa window function `RANK()` na zoradenie národností podľa počtu víťazstiev. Šesť najúspešnejších národností ponechá a všetky ostatné spojí do kategórie `Other`.

```sql
WITH ranked AS (
    SELECT nationality AS nat, wins, RANK() OVER (ORDER BY wins DESC) AS rnk
    FROM dbt_reporting.rpt_wins_nationality
)
SELECT
    CASE WHEN rnk <= 6
        THEN nat
    ELSE
        'Other'
    END AS nationality,
    SUM(wins) AS wins
FROM ranked
GROUP BY nationality
ORDER BY wins DESC;
```

**Graf:**

![Víťazstvá podľa národnosti](formula_dbt/analyses/rpt_wins_nationality.png)

*Obrázok 5: Podiel víťazstiev podľa národnosti jazdcov.*

**Interpretácia:** Najväčší samostatný podiel víťazstiev majú britskí jazdci (približne 29 %), nasledujú nemeckí (približne 17 %), brazílski (približne 10 %), francúzski (približne 8 %), fínski (približne 5 %) a talianski jazdci (približne 4 %). Kategória `Other` (približne 28 %) zahŕňa všetky zvyšné národnosti. Výsledok je výrazne ovplyvnený niekoľkými mimoriadne úspešnými jazdcami z Británie a Nemecka, ktorí dosiahli desiatky víťazstiev.

### 4.3 Vek víťazov

**Otázka:** V akom veku jazdci vyhrávajú preteky?

**Zdroj dát:** `rpt_winner_age`

**Definícia:** Model obsahuje len víťazov pretekov. Vek sa určuje v celých rokoch ku dňu pretekov a zaraďuje sa do skupín po piatich rokoch.

**SQL dotaz:**

```sql
SELECT age_group, COUNT(DISTINCT race_id) AS wins
FROM dbt_reporting.rpt_winner_age
GROUP BY age_group, age_group_order
ORDER BY age_group_order;
```

**Graf:**

![Vek víťazov](formula_dbt/analyses/rpt_winner_age.png)

*Obrázok 6: Počet víťazstiev podľa vekovej skupiny víťaza v deň pretekov.*

**Interpretácia:** Najviac pretekov vyhrali jazdci vo veku 26 až 30 rokov (približne 390 víťazstiev) a 31 až 35 rokov (približne 375). Spolu tvoria približne tri štvrtiny všetkých víťazstiev. Mladší jazdci vo veku 21 až 25 rokov vyhrali približne 145 pretekov a víťazstvá jazdcov mladších ako 21 rokov sú len ojedinelé. Staršie vekové skupiny sú menej početné (36 až 40 rokov približne 100 víťazstiev, 41 a viac približne 30). Z grafu vyplýva, že jazdci dosahujú najlepšie výsledky vo veku okolo 30 rokov, keď majú dostatok skúseností a zároveň stále vysokú fyzickú výkonnosť.

### 4.4 Podiel nedokončených pretekov podľa dekád

**Otázka:** Ako sa v čase mení podiel štartov, v ktorých jazdec pretek nedokončil?

**Zdroj dát:** `rpt_race_not_finished_decade`

**Definícia:** Percento je podiel nedokončených štartov (`status_group = 'Did not finish'`) na všetkých štartoch v danej dekáde. Jazdci, ktorí dokončili s odstupom kôl, sa považujú za jazdcov, ktorí pretek dokončili. Do štartov sa nezapočítavajú výsledky `Did not qualify`, `Did not prequalify` a `Withdrew`.

**SQL dotaz:**

```sql
SELECT season_decade, dnf_percentage
FROM dbt_reporting.rpt_race_not_finished_decade
ORDER BY season_decade;
```

**Graf:**

![Podiel nedokončených pretekov](formula_dbt/analyses/rpt_race_not_finished_decade.png)

*Obrázok 7: Podiel nedokončených štartov podľa dekád (v percentách).*

**Interpretácia:** V dekádach 1950 až 1990 neskončil približne každý druhý štart nedokončením (hodnoty medzi 48 % a 50 %), v 80. rokoch podiel vzrástol na približne 56 %. Od 90. rokov podiel výrazne klesá: v 2000. rokoch na približne 32 %, v 2010. rokoch na približne 19 % a v dekáde 2020 na približne 15 %. Pokles pravdepodobne súvisí s vyššou spoľahlivosťou áut a s vývojom bezpečnosti, graf však príčiny priamo nepreukazuje. Posledná dekáda zahŕňa len sezónu 2020 a časť sezóny 2021, preto je jej hodnota menej spoľahlivá ako hodnoty predchádzajúcich dekád.

### 4.5 Priebeh bodov: Verstappen a Hamilton v sezóne 2021

**Otázka:** Ako sa počas sezóny 2021 vyvíjal súboj Maxa Verstappena a Lewisa Hamiltona o titul?

**Zdroj dát:** `rpt_points_progress`, stĺpec `season_points_cum` (kumulatívne body vypočítané window function `SUM() OVER` vo faktovej tabuľke)

**SQL dotaz:**

```sql
SELECT  round_number,
        MAX(season_points_cum) FILTER (WHERE driver_ref = 'max_verstappen')
        AS verstappen,
        MAX(season_points_cum) FILTER (WHERE driver_ref = 'hamilton')
        AS hamilton
FROM dbt_reporting.rpt_points_progress
WHERE season_year = 2021
GROUP BY round_number
ORDER BY round_number;
```

**Graf:**

![Priebeh bodov v sezóne 2021](formula_dbt/analyses/rpt_points_progress_hamilton_verstappen_2021.png)

*Obrázok 8: Kumulatívne body jazdcov v sezóne 2021 po jednotlivých kolách (1. až 13. kolo).*

**Interpretácia:** Graf zobrazuje súčet bodov jazdcov po každom kole. Na začiatku sezóny viedol Hamilton (po 1. kole približne 25 bodov oproti 18), v prvých štyroch kolách si udržiaval mierny náskok. Od 5. kola je vpredu Verstappen a najväčší rozdiel medzi jazdcami je okolo 9. kola (približne 180 oproti 150 bodom). V ďalších kolách Hamilton stratu stiahol a okolo 12. kola sú jazdci takmer vyrovnaní (približne 200 bodov). Po 13. kole vedie Verstappen len minimálne (približne 224 oproti 221 bodom), čo ukazuje mimoriadne tesný priebeh súboja.

### 4.6 Kumulatívne body Verstappena a Hamiltona v rokoch 2016 až 2021

**Otázka:** Ako sa v posledných rokoch vyvíjal celkový počet bodov dvoch najvýraznejších jazdcov?

**Zdroj dát:** `rpt_points_progress`, stĺpec `season_points_cum`

**SQL dotaz:** Najprv sa pre každú sezónu určí konečný počet bodov jazdca (maximum kumulatívnych bodov v sezóne). Potom window function `SUM() OVER` tieto hodnoty sčíta naprieč sezónami.

```sql
WITH season_total AS (
    SELECT  season_year,
            MAX(season_points_cum) FILTER (WHERE driver_ref = 'max_verstappen')
            AS verstappen,
            MAX(season_points_cum) FILTER (WHERE driver_ref = 'hamilton')
            AS hamilton
    FROM dbt_reporting.rpt_points_progress
    WHERE season_year BETWEEN 2016 AND 2021
    GROUP BY season_year
)
SELECT  season_year,
        SUM(verstappen) OVER (ORDER BY season_year) AS verstappen_csum,
        SUM(hamilton) OVER (ORDER BY season_year) AS hamilton_csum
FROM season_total
ORDER BY season_year;
```

**Graf:**

![Kumulatívne body 2016 až 2021](formula_dbt/analyses/rpt_points_progress_hamilton_verstappen_cumsum_2016to2021.png)

*Obrázok 9: Kumulatívny počet bodov jazdcov v rokoch 2016 až 2021.*

**Interpretácia:** Hamilton má počas celého sledovaného obdobia viac bodov ako Verstappen. Na konci sezóny 2016 mal približne 380 bodov oproti približne 200 bodom Verstappena a do roku 2021 jeho súčet vzrástol na približne 2 130 bodov, zatiaľ čo Verstappen dosiahol približne 1 330. Rozdiel medzi jazdcami sa od roku 2019 pohybuje okolo 700 až 800 bodov. Hodnoty za rok 2021 zahŕňajú len prvých 13 kôl, takže konečné súčty oboch jazdcov by boli vyššie.

---

## 5. Štruktúra repozitára

Repozitár obsahuje dbt projekt v priečinku `formula_dbt/`, diagramy v priečinku `diagram/` a dokumentáciu v súbore `README.md`:

```
databazy-projekt/
├── README.md                          # dokumentácia projektu
├── .gitignore
├── diagram/                           # diagramy
│   ├── Formula_dbt_model_povodny.png  # ERD pôvodnej štruktúry
│   ├── Formula_dbt_model_star.png     # STAR schéma
│   ├── lineage_graph.png              # lineage graf dbt projektu
│   └── *.mwb                          # zdrojové súbory modelov (MySQL Workbench)
└── formula_dbt/                       # dbt projekt
    ├── dbt_project.yml                # hlavný konfiguračný súbor projektu a materializácií
    ├── analyses/                      # analytické dotazy a grafy exportované z pgAdmin
    │   ├── analytic_queries.sql       # SQL dotazy použité pre vizualizácie
    │   └── *.png                      # grafy vizualizácií (6 súborov)
    ├── models/
    │   ├── sources.yml                # definícia zdrojových tabuliek (bronze)
    │   ├── staging/                   # silver vrstva: 13 staging modelov (stg_*)
    │   ├── marts/                     # gold vrstva: dimenzie, faktová tabuľka, testy
    │   │   ├── dim_circuit.sql
    │   │   ├── dim_constructor.sql
    │   │   ├── dim_driver.sql
    │   │   ├── dim_race.sql
    │   │   ├── fact_race_result.sql
    │   │   └── marts.yml              # testy dimenzií a faktovej tabuľky
    │   └── reporting/                 # reportovacie modely
    │       ├── rpt_constructor_wins.sql
    │       ├── rpt_points_progress.sql
    │       ├── rpt_race_not_finished_decade.sql
    │       ├── rpt_winner_age.sql
    │       └── rpt_wins_nationality.sql
    ├── tests/                         # singulárne dbt testy
    │   └── assert_fact_rows_equals_results.sql
    └── ingestion/                     # SQL import zdrojových dát do bronze vrstvy cez \copy
        └── data/                      # zdrojové CSV súbory (13 súborov)
```

Priečinky `target/` a `logs/` vytvára dbt pri behu a sú vylúčené súborom `.gitignore`.

### 5.1 Spustenie projektu

Predpoklady: nainštalovaný PostgreSQL, klient `psql` a Python s balíkom `dbt-postgres`.

1. Naklonujte repozitár:
   ```
   git clone https://github.com/davidnov98/databazy-projekt.git
   ```
2. V PostgreSQL vytvorte databázu `formula_dbt`.
3. Spustite import dát do bronze vrstvy v nástroji `psql` z priečinka `formula_dbt/ingestion/` (skript načíta CSV zo zložky `data/`).
4. Vytvorte súbor `profiles.yml` (nachádza sa mimo repozitára, v domovskom adresári používateľa v priečinku `.dbt`) s profilom `formula_dbt`:
   ```yaml
   formula_dbt:
     target: dev
     outputs:
       dev:
         type: postgres
         host: localhost
         port: 5432
         user: <používateľ>
         password: <heslo>
         dbname: formula_dbt
         schema: dbt
         threads: 1
   ```
5. Z priečinka `formula_dbt/` spustite modely a testy:
   ```
   dbt run
   dbt test
   ```

Projekt bol vyvíjaný a testovaný s dbt Core 1.13.0-b1 a dbt-postgres 1.11.0.

---

## Autori

- Andrej Denko
- David Novotný

Projekt vznikol v rámci predmetu Databázové systémy na Univerzite Konštantína filozofa v Nitre (UKF).