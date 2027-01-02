# Formula 1: dimenzionálny model a ELT proces v dbt

## Obsah

1. [Úvod a popis zdrojových dát](#1-úvod-a-popis-zdrojových-dát)
2. [Dimenzionálny model](#2-dimenzionálny-model)
3. [ELT proces v dbt](#3-elt-proces-v-dbt)
4. [Vizualizácia dát](#4-vizualizácia-dát)
5. [Štruktúra repozitára](#5-štruktúra-repozitára)

---

## 1. Úvod a popis zdrojových dát

Cieľom projektu je navrhnúť dimenzionálny model nad dátami z Formuly 1 a vytvoriť automatizovaný ELT proces pomocou nástroja dbt nad databázou PostgreSQL.

### 1.1 Výber datasetu

Zvolili sme dataset **Formula 1 Races** z repozitára TidyTuesday (týždeň 37, 2021) [Formula F1](https://github.com/rfordatascience/tidytuesday/tree/main/data/2021/2021-09-07),
ktorý obsahuje dataset vo formáte CSV. Tento dataset obsahuje históriu Majstrovstiev sveta Formuly 1 od sezóny 1950. Vybrali sme ho z dôvodu, že na prvý pohľad je poznať, že faktová tabuľka
sú preteky. Tabuľky ako tímy, okruhy a sezóny k nej dopĺňajú informácie kto kde závodil.

### 1.2 Biznis proces

Dáta podporujú vyhodnocovanie výsledkov pretekov Formuly F1.
V každých pretekoch štartujú jazdci za svoje tímy, na konci vznikne poradie a podľa neho sa rozdelia body. Jeden riadok
faktovej tabuľky je výsledok jedného jazdca v preteku.
K výsledku sú pripojené údaje ako kvalifikácia, časy kôl,
zastávky v pite a poradie jazdcov v šampionáte.

### 1.3 Typy údajov

Dataset obsahuje viacero druhov údajov ako sú 
- Cudzie a primárne kľúče (raceId, driverRef),
- Popisné texty (mená jazdcov, názvy tímov, národnosti a stavy dokončenia ako napríklad "Finished" alebo "Engine")
- Číselné a časové údaje (štartovacia pozícia, dátum a čas pretekov)
- Geografické údaje (súradnice a nadmorská výška)
- Chýbajúce hodnoty sú v datasete reprezentované ako `\N`

### 1.4 Zameranie analýzy

Analýza sa zameriava na výkonnosť jazdcov a tímov. 
- Sledujeme ktoré tímy získali najviac víťazstiev
- Ako sa vyvíjajú body Verstappena a Hamiltona v súboji o titul v roku 2021 aj za celé roky 2016-2021
- Podiel jazdcov v jednotlivých dekádach nedokončilo preteky
- Vek v ktorom jazdci najčastejšie vyhrávajú
- Krajiny najúspešnejších jazdcov

### 1.5 Popis tabuliek zdrojového datasetu

| Tabuľka | Obsah a význam v doméne |
|---|---|
| `circuits` | okruhy: názov, mesto, krajina, GPS súradnice, nadmorská výška |
| `constructors` | tímy: názov a národnosť |
| `drivers` | jazdci: meno, dátum narodenia, národnosť, číslo a kód |
| `seasons` | sezóny (roky) šampionátu |
| `races` | jednotlivé závody: sezóna, kolo, okruh, dátum a čas štartu |
| `results` | výsledky pretekov: jeden riadok pre jazdca v preteku (štart, cieľ, body, kolá, čas, najrýchlejšie kolo, status) |
| `status` | stavy ukončenia („Finished", „Collision", „Engine" a pod.) |
| `qualifying` | výsledky kvalifikácie: pozícia a časy Q1, Q2, Q3 |
| `lap_times` | časy jednotlivých kôl jazdca v preteku |
| `pit_stops` | zastávky v boxoch: číslo, kolo, trvanie |
| `driver_standings` | priebežné poradie jazdcov v šampionáte po každom preteku |
| `constructor_standings` | priebežné poradie tímov po každom preteku |
| `constructor_results` | body tímu v konkrétnom preteku |

### 1.6 ERD pôvodnej dátovej štruktúry

![ERD pôvodnej dátovej štruktúry](diagram/Formula_dbt_model_povodny.png)

*Obrázok 1: ERD pôvodnej dátovej štruktúry (13 tabuliek).*

---

## 2. Dimenzionálny model

Zdrojové dáta sme transformovali do modelu typu **Star Schema** s jednou faktovou tabuľkou `fact_race_result` a štyrmi tabuľkami dimenzií. Dimenzie nie sú medzi sebou prepojené, všetky sa napájajú na faktovú tabuľku.

![STAR schéma](diagram/Formula_dbt_model_star.png)

*Obrázok 2: Dimenzionálny model (Star Schema).*

### 2.1 Faktová tabuľka `fact_race_result`

**Zrnitosť:** jeden riadok je výsledok jazdca v jednom preteku (zodpovedá tabuľke `results`, s agregovanými údajmi z kvalifikácie, zastávok, časov kôl a poradia).

**Primárny kľúč:** `result_id`.

**Cudzie kľúče:** `dim_race_race_id` (→ `dim_race`), `dim_driver_driver_id` (→ `dim_driver`), `dim_constructor_constructor_id` (→ `dim_constructor`), `dim_circuit_circuit_id` (→ `dim_circuit`). Každý vzťah dimenzie s faktom je 1 : N.

**Hlavné metriky:**

| Skupina | Stĺpce |
|---|---|
| Štart a cieľ | `grid_position`, `finish_position`, `position_order` |
| Body a kolá | `points`, `laps`, `race_time_ms` |
| Najrýchlejšie kolo | `fastest_lap_number`, `fastest_lap_rank`, `fastest_lap_time_ms`, `fastest_lap_speed_kmh` |
| Kvalifikácia | `qualifying_position`, `best_qualifying_ms` |
| Zastávky a kolá | `pit_stop_count`, `total_pit_duration_ms`, `avg_lap_time_ms`, `laps_led` |
| Priebežné poradie | `standing_points`, `standing_position`, `standing_wins` |
| Odvodené (window functions) | `season_points_cum`, `standing_position_change`, `driver_race_number` |

Stĺpce `status` a `status_group` (`Finished`, `Lapped`, `Did not finish`) sú uložené priamo vo fakte. Metriky z kvalifikácie, zastávok, časov kôl a poradia môžu byť `NULL` ak zdroj tieto údaje pre pretek neobsahuje, preto sa pripájajú cez `LEFT JOIN`.

### 2.2 Dimenzie a typy SCD

| Dimenzia | Atribúty | SCD |
|---|---|---|
| `dim_driver` | `driver_id` (PK), `driver_ref`, `driver_number`, `driver_code`, `first_name`, `last_name`, `full_name`, `birth_date`, `nationality` | Typ 1 |
| `dim_constructor` | `constructor_id` (PK), `constructor_ref`, `constructor_name`, `nationality` | Typ 1 |
| `dim_circuit` | `circuit_id` (PK), `circuit_ref`, `circuit_name`, `city`, `country`, `latitude`, `longitude`, `altitude_m` | Typ 1 |
| `dim_race` | `race_id` (PK), `season_year`, `season_decade`, `round_number`, `race_name`, `race_date`, `race_month`, `race_time` | Typ 0 |

**Zdôvodnenie SCD:** Preteky (`dim_race`) sú ukončené historické udalosti, takže sa ich atribúty nemenia (Typ 0). Atribúty jazdcov, tímov a okruhov sa menia len opravou údajov a história nie je pre naše analýzy potrebná, preto stačí prepísanie hodnoty (Typ 1). Typ 2 sme nepoužili, pretože dataset je historický archív. Príslušnosť jazdca k tímu je uložená priamo vo faktovej tabuľke, takže sa zachováva aj bez SCD. Samostatnú dimenziu `dim_date` sme nevytvárali, časové atribúty (rok, mesiac...) sú súčasťou `dim_race`.

---

## 3. ELT proces v dbt

Dáta spracúvame procesom ELT v databáze **PostgreSQL** (správa cez **pgAdmin 4**), transformácie automatizuje **dbt**. MySQL Workbench sme použili len na vytvorenie diagramov. Všetky schémy sú v databáze `formula_dbt`.

| Vrstva | Schéma | Materializácia | Obsah | Priečinok |
|---|---|---|---|---|
| Bronze | `bronze` | tabuľky (skript) | surové dáta z CSV | `formula_dbt/ingestion/` |
| Silver | `dbt_silver` | view | vyčistené staging modely | `models/staging/` |
| Gold | `dbt_gold` | tabuľka | dimenzie a fakt | `models/marts/` |
| Reporting | `dbt_reporting` | view | modely pre vizualizácie | `models/reporting/` |

Tabuľky `stg_constructor_results` a `stg_constructor_standings`
nepokračujú do gold vrstvy. Očistia sa v silver ale ďalej sa už do
gold vrstvy nezaraďujú nakoľko majú inú zrnitosť (1 riadok je tím v preteku) ako `fact_race_result` (1 riadok je jazdec v preteku).
Ak by sme tieto tabuľky pripojili body tímu by sa opakovali a
pri každom jazdcovi by sa započítali dvakrát.

![Lineage graf dbt projektu](diagram/lineage_graph.png)

*Obrázok 3: Lineage graf dbt projektu.*

### 3.1 Extract

**Zdrojové dáta a databáza.** 13 CSV súborov je súčasťou repozitára v `formula_dbt/ingestion/data/`. Importujeme ich do databázy `formula_dbt`, schémy `bronze`. Oddelovač je čiarka a prázdne hodnoty majú hodnotu
`\N`.

**Import do bronze.** Skript v `ingestion/` vytvorí schému `bronze`, pre každý CSV jednu tabuľku a naplní ich príkazom `\copy` (spúšťa sa v `psql` z priečinka `ingestion/` alebo spustením skriptu `import.bat` v konzoli). Každá tabuľka má okrem stĺpcov z CSV aj dodatočné stĺpce `_source_file` a `_loaded_at`, podľa ktorého neskôr vyberáme najnovší záznam pri deduplikácii.

```sql
CREATE TABLE bronze.circuits (
    circuitId INT, circuitRef VARCHAR(50), name VARCHAR(255),
    location VARCHAR(100), country VARCHAR(100),
    lat NUMERIC(10,5), lng NUMERIC(10,5), alt INT, url VARCHAR(255),
    _source_file TEXT DEFAULT 'circuits.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);

\copy bronze.circuits (circuitId, circuitRef, name, location, country, lat, lng, alt, url)
FROM './data/circuits.csv'
WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
```

Parameter `NULL '\N'` prevedie neplatné hodnoty označované ako `'\N'`
na `NULL`.

**Zdroje a staging modely.** Bronze tabuľky sú v dbt zaregistrované ako zdroj `bronze` v `models/sources.yml`. Pre každú z nich existuje staging model `stg_<tabuľka>` (silver vrstva) s rovnakou štruktúrou: `ROW_NUMBER()` ponechá najnovší záznam pre každý kľúč, riadky bez kľúča sa vyradia, stĺpce sa pretypujú a očistia.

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

| Model | Kľúč deduplikácie | Hlavné úpravy |
|---|---|---|
| `stg_circuits`, `stg_constructors`, `stg_status` | `circuitid`, `constructorid`, `statusid` | `TRIM`, premenovanie |
| `stg_drivers` | `driverid` | `TRIM`, `UPPER` pre kód, zloženie `full_name` |
| `stg_seasons`, `stg_races` | `year`, `raceid` | pretypovanie, premenovanie |
| `stg_results` | `resultid` | prevod času najrýchlejšieho kola na ms |
| `stg_qualifying` | `qualifyid` | prevod časov Q1, Q2, Q3 na ms |
| `stg_lap_times` | `raceid, driverid, lap` | výber a premenovanie stĺpcov |
| `stg_pit_stops` | `raceid, driverid, stop` | výber a premenovanie stĺpcov |
| `stg_driver_standings` | `raceid, driverid` | `UPPER` pre `position_text` |
| `stg_constructor_standings`, `stg_constructor_results` | vlastný `*id` | `UPPER`, `TRIM`, premenovanie |

### 3.2 Load

Gold vrstva (`models/marts/`) obsahuje štyri dimenzie a faktovú tabuľku, ktoré čítajú zo staging modelov cez `ref()`. V `dim_driver` nahrádzame
chýbajúci kód jazdca hodnotou unknown (kód chýba pri väčšine jazdcov).
Rovnaké ošetrenie je aj pri národnosti jazdcov a tímov.

```sql
-- dim_driver.sql
SELECT  d.driver_id, d.driver_ref, d.driver_number,
        COALESCE(d.driver_code, 'unknown') AS driver_code,
        d.first_name, d.last_name, d.full_name, d.birth_date,
        COALESCE(d.nationality, 'unknown') AS nationality
FROM {{ ref('stg_drivers') }} d
```

**Faktová tabuľka** `fact_race_result` je zostavená pomocou CTE:

| CTE | Popis |
|---|---|
| base | zoberie výsledky a doplní okruh, sezónu a názov statusu |
| pit, laps | spočítajú zastávky a kolá jazdca v preteku (počet a trvanie zastávok, priemerný čas kola, vedené kolá) |
| joined | pripojí kvalifikáciu a poradie v šampionáte |
| windowed | dopočíta window functions |

### 3.3 Transform

#### 3.3.1 Čistenie dát

| Problém | Riešenie | Kde |
|---|---|---|
| Chýbajúce hodnoty zapísané ako `\N` | `NULL '\N'` v `\copy` | `ingestion/` |
| Nadbytočné medzery, nejednotná veľkosť písmen | `TRIM`, `UPPER` | staging modely |
| Záznamy bez kľúča | `WHERE ... IS NOT NULL` | staging modely |
| Neplatný formát časov | regulárny výraz, inak `NULL` | `stg_results`, `stg_qualifying` |
| Chýbajúce textové atribúty | `COALESCE(..., 'unknown')` | dimenzie |
| Detailné statusy | `CASE` výraz `status_group` | `fact_race_result` |

```sql
CASE
    WHEN st.status_name = 'Finished' THEN 'Finished'
    WHEN st.status_name LIKE '+% Lap%' THEN 'Lapped'
    ELSE 'Did not finish'
END AS status_group
```

Statusy `+1 Lap`, `+2 Laps` označujú jazdca, ktorý dokončil s odstupom kôl. Všetky ostatné statusy okrem `Finished` patria do skupiny `Did not finish`.

#### 3.3.2 Deduplikácia

Bronze tabuľky môžu pri opakovanom importe obsahovať duplicity, preto každý staging model ponechá najnovšie načítaný záznam pre kľúč: `ROW_NUMBER() OVER (PARTITION BY <kľúč> ORDER BY _loaded_at DESC)` a filter `rn = 1`. Pri `lap_times` a `pit_stops` je kľúč zložený (`raceid, driverid, lap`).

#### 3.3.3 Pretypovanie

Staging modely pretypúvajú každý stĺpec (`::INT`, `::BIGINT`, `::NUMERIC(p,s)`, `::DATE`, `::TIME`). Časy kôl a kvalifikácie sú v zdroji text (`1:27.452`), preto ich po overení formátu regulárnym výrazom prevádzame na milisekundy (1 · 60 + 27,452 s = 87 452 ms):

```sql
CASE
    WHEN TRIM(q1) ~ '^[0-9]+:[0-9]{2}\.[0-9]{3}$'
    THEN ROUND((SPLIT_PART(TRIM(q1), ':', 1)::NUMERIC * 60
              + SPLIT_PART(TRIM(q1), ':', 2)::NUMERIC) * 1000)::INT
    ELSE NULL
END AS q1_ms
```

Hodnota ktorá nezodpovedá formátu sa zmení na `NULL` a nebude spôsobovať chybu. Rovnaký postup používa `stg_results` pre `fastest_lap_time_ms`.

#### 3.3.4 Tvorba dimenzií a SCD

Dimenzie sú materializované ako tabuľky a pri každom `dbt run` sa prebudujú zo staging vrstvy. `dim_circuit`, `dim_constructor` a `dim_driver` tak zodpovedajú **SCD Typu 1**, `dim_race` je **Typ 0**. Dimenzie neobsahujú žiadne stĺpce (napr. `valid_from`, `valid_to`, `is_current`...), ktoré by vyžadoval Typ 2.

#### 3.3.5 Window funkcie vo faktovej tabuľke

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

| Metrika | Funkcia | Význam |
|---|---|---|
| `season_points_cum` | `SUM() OVER` | priebežný súčet bodov jazdca od začiatku sezóny |
| `standing_position_change` | `LAG() OVER` | pozícia po predchádzajúcich pretekoch mínus aktuálna, kladná hodnota znamená zlepšenie, v prvom preteku sezóny je `NULL` |
| `driver_race_number` | `ROW_NUMBER() OVER` | koľký pretek v kariére jazdec absolvoval |

`PARTITION BY` určuje skupinu, v rámci ktorej sa funkcia počíta, `ORDER BY` poradie riadkov. Stĺpec `result_id` je v poradí posledný, aby bol výsledok deterministický.

---

## 4. Vizualizácia dát

Vizualizácie vychádzajú z reportovacích modelov v schéme `dbt_reporting`. Dotazy sme spúšťali v pgAdmin 4 pomocou Query Tool a grafy sme vytvorili pomocou Graph Visualiser a exportovali ako PNG. Obrázky aj dotazy sú v `formula_dbt/analyses/`, všetky dotazy sú v jednom súbore `analytic_queries.sql`.

Dataset pochádza zo septembra 2021, preto je sezóna 2021 v ňom neúplná a končí 13. kolom.

### 4.1 Najúspešnejšie tímy

**Otázka:** Ktoré tímy majú najviac víťazstiev?

```sql
SELECT constructor_name, wins
FROM dbt_reporting.rpt_constructor_wins
ORDER BY wins DESC
LIMIT 10;
```

![Víťazstvá tímov](formula_dbt/analyses/rpt_constructor_wins.png)

*Obrázok 4: Desať tímov s najvyšším počtom víťazstiev.*

**Interpretácia:** Najúspešnejšie je Ferrari s 238 víťazstvami, po ňom nasleduje McLaren s 178 víťazstvami. Mercedes a Williams majú podobný počet (119 a 114), po nich Red Bull so 72. Ostatní z desiatky (Team Lotus, Renault, Benetton, Tyrrell, Brabham) majú menej ako 50 víťazstiev. Ferrari štartuje v šampionáte nepretržite od roku 1950, čo čiastočne vysvetľuje jeho náskok. Mercedes a Red Bull sa v ňom objavili neskôr.

### 4.2 Víťazstvá podľa národnosti jazdcov

**Otázka:** Z akých krajín pochádzajú víťazní jazdci?

Dotaz používa window function `RANK()`, ponechá šesť najúspešnejších národností a ostatné spojí do kategórie `Other`.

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

![Víťazstvá podľa národnosti](formula_dbt/analyses/rpt_wins_nationality.png)

*Obrázok 5: Podiel víťazstiev podľa národnosti jazdcov.*

**Interpretácia:** Najväčší samostatný podiel majú britskí jazdci (303 = ~29%), nasledujú nemeckí (179 = ~17%), brazílski (101 = ~10%), francúzski (81 = ~8%), fínski (56 = ~5%) a talianski jazdci (43 = ~4%). Kategória `Other` (287 = ~28%) zahŕňa všetky zvyšné národnosti. Výsledok je výrazne ovplyvnený niekoľkými mimoriadne úspešnými jazdcami z Británie a Nemecka.

### 4.3 Vek víťazov

**Otázka:** V akom veku jazdci vyhrávajú preteky?

```sql
SELECT age_group, COUNT(DISTINCT race_id) AS wins
FROM dbt_reporting.rpt_winner_age
GROUP BY age_group, age_group_order
ORDER BY age_group_order;
```

![Vek víťazov](formula_dbt/analyses/rpt_winner_age.png)

*Obrázok 6: Počet víťazstiev podľa vekovej skupiny víťaza v deň pretekov.*

**Interpretácia:** Najviac pretekov vyhrali jazdci vo veku 26 až 30 rokov (393) a 31 až 35 rokov (377), spolu približne tri štvrtiny všetkých víťazstiev. Jazdci vo veku 21 až 25 rokov vyhrali 145 pretekov, víťazstiev jazdcov mladších ako 21 rokov je len 4. Staršie skupiny sú menej početné - 36 až 40 rokov má 102 víťazstiev a 41 a viac len 30). Štatisticky teda jazdci dosahujú najlepšie výsledky vo veku okolo 30 rokov.

### 4.4 Podiel nedokončených štartov podľa dekád

**Otázka:** Ako sa v čase mení podiel štartov, v ktorých jazdec pretek nedokončil?

```sql
SELECT season_decade, dnf_percentage
FROM dbt_reporting.rpt_race_not_finished_decade
ORDER BY season_decade;
```

![Podiel nedokončených štartov](formula_dbt/analyses/rpt_race_not_finished_decade.png)

*Obrázok 7: Podiel nedokončených štartov podľa dekád (v percentách).*

**Interpretácia:** V dekádach 1950 až 1990 sa nedokončil približne každý druhý štart (~49%), v 80. rokoch sa podiel zvýšil na približne 56%. Od 90. rokov výrazne klesá: v 2000. rokoch poklesol na približne 32%, v 2010. rokoch na približne 19% a v dekáde 2020 na približne 15%. Pokles pravdepodobne súvisí s vyššou spoľahlivosťou moderných áut a vývojom bezpečnosti. Posledná dekáda zahŕňa len sezónu 2020 a časť 2021, a preto je menej spoľahlivá.

### 4.5 Priebeh bodov: Verstappen a Hamilton v sezóne 2021

**Otázka:** Ako sa počas sezóny 2021 vyvíjal súboj Maxa Verstappena a Lewisa Hamiltona?

Dotaz používa metriku `season_points_cum` (window function `SUM() OVER` vo faktovej tabuľke).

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

![Priebeh bodov v sezóne 2021](formula_dbt/analyses/rpt_points_progress_hamilton_verstappen_2021.png)

*Obrázok 8: Kumulatívne body jazdcov v sezóne 2021 po jednotlivých kolách (1. až 13. kolo).*

**Interpretácia:** Na začiatku sezóny viedol Hamilton (po 1. kole 25 bodov oproti 18) a náskok si udržal do 4. kola. Od 5. kola vedie Verstappen, najväčší rozdiel je v 9. kole (182 oproti 150 bodom). Hamilton potom stratu stiahol a v 12. kole sú jazdci takmer vyrovnaní (199.5 oproti 202.5 bodom). Po 13. kole vedie Verstappen len minimálne (224.5 oproti 221.5 bodom).

### 4.6 Kumulatívne body Verstappena a Hamiltona v rokoch 2016 až 2021

**Otázka:** Ako sa v posledných rokoch vyvíjal celkový počet bodov týchto dvoch jazdcov?

Dotaz najprv určí konečný počet bodov jazdca v sezóne (maximum `season_points_cum`) a window function `SUM() OVER` ich sčíta naprieč sezónami.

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

![Kumulatívne body 2016 až 2021](formula_dbt/analyses/rpt_points_progress_hamilton_verstappen_cumsum_2016to2021.png)

*Obrázok 9: Kumulatívny počet bodov jazdcov v rokoch 2016 až 2021.*

**Interpretácia:** Hamilton má počas celého obdobia viac bodov ako Verstappen. Na konci sezóny 2016 mal Hamilton 380 bodov oproti Verstappenovým 204 a do roku 2021 sa jeho súčet zvýšil na 2132.5 bodov, zatiaľ čo Verstappen dosiahol 1337.5. Rozdiel sa od roku 2019 pohybuje okolo 700 až 800 bodov. Hodnoty z roku 2021 zahŕňajú len prvých 13 kôl.

---

## 5. Štruktúra repozitára

```
databazy-projekt/
├── README.md                          # dokumentácia projektu
├── diagram/                           # ERD, STAR schéma, lineage graf
└── formula_dbt/                       # dbt projekt
    ├── dbt_project.yml                # konfigurácia projektu a materializácií
    ├── analyses/                      # analytic_queries.sql a grafy (PNG)
    ├── models/
    │   ├── sources.yml                # zdrojové tabuľky (bronze)
    │   ├── staging/                   # silver vrstva: staging modely (stg_*)
    │   ├── marts/                     # gold vrstva: dimenzie, fakt, testy (marts.yml)
    │   └── reporting/                 # reportovacie modely (rpt_*)
    ├── tests/                         # singulárny test
    └── ingestion/                     # import do bronze vrstvy cez \copy
        └── data/                      # zdrojové CSV súbory
```

---

## 5.1 Spustenie projektu

Pred spustením je potrebné mať nainštalovaný PostgreSQL, klient psql a Python s balíkom dbt-postgres.

V koreni repozitára je najprv potrebné spustiť dbt init formula_dbt. Pripojenie je možné overiť pomocou dbt debug
Z priečinka ingestion je nutné spustiť import.bat, ktorý vytvorí potrebnú štruktúru a importuje dáta do postgre
Následne stačí spustiť z koreňa repozitára dbt build
Pre testovanie sa používa príkaz dbt test

---

## Vyhlásenie o použití AI

Pri vypracovaní projektu bol použitý Claude Sonnet 5.5 na vytvorenie základnej štruktúry README, na pomoc s tvorením window funkcií, na názor pri volení SCD typov a optimalizáciu rýchlosti generovania faktovej tabuľky (uvedené nižšie).

```
{{ config(
    pre_hook="SET enable_nestloop = off",
    post_hook="RESET enable_nestloop"
) }}
```

---

## Autori

- Andrej Denko
- David Novotný