Formula F1 zavody DBT
# Dataset
[Formula F1](https://github.com/rfordatascience/tidytuesday/tree/main/data/2021/2021-09-07)


1. Úvod a popis zdrojových dát


Tento projekt vznikol v rámci predmetu Databázové systémy na Univerzite Konštantína filozofa v Nitre (UKF). Cieľom je navrhnúť dimenzionálny model nad dátami z Formuly 1 a vytvoriť automatizovaný ELT proces pomocou nástroja dbt nad databázou PostgreSQL.

1.1 Voľba datasetu

Pre projekt sme zvolili dataset Formula 1 Races z iniciatívy TidyTuesday (týždeň 37, 2021), ktorého pôvodným zdrojom je databáza Ergast Motor Racing Data. Obsahuje kompletnú históriu Majstrovstiev sveta Formuly 1 od sezóny 1950.

Dataset sme si vybrali z týchto dôvodov:

Prirodzená relačná štruktúra. Dáta sú rozdelené do 13 prepojených tabuliek s jasnými primárnymi a cudzími kľúčmi, takže sú vhodné na demonštráciu transformácie do dimenzionálneho modelu.
Jasne oddeliteľné fakty a dimenzie. Výsledky pretekov sú merateľné udalosti (body, kolá, časy), zatiaľ čo jazdci, tímy, okruhy a preteky tvoria popisný kontext.
Dostatočný objem a dlhá história. Dáta pokrývajú viac ako 70 sezón, desiatky tisíc výsledkov a státisíce časov kôl.
Zrozumiteľná doména. Interpretácia výsledkov nevyžaduje špeciálne odborné znalosti.
Verejná dostupnosť. Dáta sú dostupné vo formáte CSV. Databáza Ergast je publikovaná pod licenciou Attribution-NonCommercial-ShareAlike 3.0 Unported, takže ju možno využiť na nekomerčné, školské účely.

Zdroje dát:

Ergast Motor Racing Data: https://ergast.com/mrd/db/#csv
TidyTuesday 2021, týždeň 37: https://github.com/rfordatascience/tidytuesday/tree/main/data/2021/2021-09-07
1.2 Podporovaný biznis proces

Dáta podporujú proces organizácie, vyhodnocovania a evidencie pretekov Formuly 1. Každá sezóna (seasons) pozostáva z pretekov (races), ktoré sa konajú na okruhoch (circuits). V každom preteku štartujú jazdci (drivers) za konkrétne tímy (constructors). Najprv prebehne kvalifikácia určujúca štartovú pozíciu, potom samotné preteky, počas ktorých sa merajú časy kôl a evidujú zastávky v boxoch. Výsledkom je konečné poradie a pridelené body. Z nich sa priebežne počítajú poradia jazdcov a konštruktérov v šampionáte.

1.3 Typy údajov
Typ údajov	Príklady
Identifikátory a kľúče	raceId, driverId, circuitRef
Kategorické / textové	mená jazdcov, názvy tímov, národnosť, status (napr. „Finished", „Engine")
Číselné (miery)	points, laps, grid, position, milliseconds
Časové	dátum a čas pretekov, časy kôl, trvanie zastávok
Geografické	lat, lng, alt okruhov, krajina, mesto
Odkazy	url na stránky Wikipédie
1.4 Zameranie analýzy

Analýza je zameraná na výkonnosť jazdcov a konštruktérov a využíva faktovú tabuľku výsledkov pretekov. Cieľom je odpovedať na otázky ako:

Ktorí jazdci a tímy získali najviac bodov a víťazstiev v jednotlivých sezónach?
Aký vplyv má štartová pozícia na konečné umiestnenie?
Ako sa líši výkonnosť tímov na rôznych okruhoch a v rôznych krajinách?
Aké sú najčastejšie dôvody nedokončenia pretekov a ako sa menia v čase?
Ako sa vyvíjali najrýchlejšie kolá a spoľahlivosť áut naprieč dekádami?
1.5 Popis tabuliek zdrojového datasetu

Zdrojový dataset pozostáva z 13 CSV súborov, ktoré zodpovedajú 13 tabuľkám pôvodnej databázy.

Tabuľka	Obsah a význam v doméne
circuits	Okruhy: názov, mesto, krajina, GPS súradnice a nadmorská výška. Určuje, kde sa preteky konajú.
constructors	Konštruktéri (tímy): názov a národnosť. Tím vyvíja a prevádzkuje autá.
drivers	Jazdci: meno, dátum narodenia, národnosť, stále číslo a trojpísmenový kód.
seasons	Sezóny (roky) šampionátu s odkazom na Wikipédiu.
races	Jednotlivé Veľké ceny: sezóna, poradové číslo kola, okruh, dátum a čas štartu.
results	Výsledky pretekov: jeden riadok pre jazdca v preteku (štartová a cieľová pozícia, body, kolá, čas, najrýchlejšie kolo, status). Základná tabuľka pre analýzu výkonnosti.
status	Číselník stavov ukončenia („Finished", „Collision", „Engine" a pod.).
qualifying	Výsledky kvalifikácie: pozícia a časy v segmentoch Q1, Q2, Q3.
lap_times	Časy jednotlivých kôl každého jazdca v preteku a jeho poradie po kole.
pit_stops	Zastávky v boxoch: číslo zastávky, kolo, čas a trvanie.
driver_standings	Priebežné poradie jazdcov v šampionáte po každom preteku (body, pozícia, víťazstvá).
constructor_standings	Priebežné poradie konštruktérov po každom preteku.
constructor_results	Body získané konštruktérom v konkrétnom preteku.
1.6 ERD pôvodnej dátovej štruktúry

Diagram znázorňuje všetkých 13 tabuliek zdrojového datasetu a ich vzťahy. Centrom modelu je tabuľka races, na ktorú sa viažu všetky tabuľky s údajmi o pretekoch. Jazdci a konštruktéri sa pripájajú cez tabuľky results, qualifying a ďalšie. Tabuľky lap_times a pit_stops majú zložený primárny kľúč.

ERD pôvodnej dátovej štruktúry

Obrázok 1: ERD pôvodnej dátovej štruktúry (13 tabuliek).

Zdrojová databáza Ergast nemá vynútené cudzie kľúče. Vzťahy v diagrame sú preto logické a vychádzajú zo zhodných názvov stĺpcov a z popisu v data dictionary datasetu.


2. Dimenzionálny model


Zdrojové dáta sme transformovali do dimenzionálneho modelu typu Star Schema. Model má jednu faktovú tabuľku fact_race_result a štyri dimenzie: dim_driver, dim_constructor, dim_circuit a dim_race. Dimenzie nie sú medzi sebou prepojené, všetky sa napájajú priamo na fakt, čo zodpovedá definícii hviezdicovej schémy.

STAR schéma

Obrázok 2: Dimenzionálny model (Star Schema).

2.1 Zrnitosť faktovej tabuľky

Jeden riadok faktovej tabuľky predstavuje výsledok jedného jazdca v jednom preteku. Zrnitosť zodpovedá zdrojovej tabuľke results, do ktorej sme pripojili agregované údaje z kvalifikácie, zastávok v boxoch, časov kôl a priebežného poradia jazdcov. Všetky pripojené údaje sú pred pripojením agregované na úroveň (pretek, jazdec), takže pripojenie nemení počet riadkov faktu.

2.2 Faktová tabuľka fact_race_result

Primárny kľúč: result_id (identifikátor výsledku zo zdrojovej tabuľky results).

Cudzie kľúče:

Stĺpec	Odkazuje na	Význam
dim_race_race_id	dim_race.race_id	preteky
dim_driver_driver_id	dim_driver.driver_id	jazdec
dim_constructor_constructor_id	dim_constructor.constructor_id	tím
dim_circuit_circuit_id	dim_circuit.circuit_id	okruh

Kľúč okruhu sa do faktu dostáva cez tabuľku pretekov (races), kde je uložený v zdroji. Vďaka tomu nie je potrebné reťaziť dimenzie dim_race a dim_circuit, a model zostáva čistou hviezdicovou schémou.

Metriky a atribúty:

Skupina	Stĺpce	Zdroj
Štart a cieľ	grid_position, finish_position, position_order	results
Body a kolá	points, laps	results
Čas pretekov	race_time_ms	results
Najrýchlejšie kolo	fastest_lap_number, fastest_lap_rank, fastest_lap_time_ms, fastest_lap_speed_kmh	results
Kvalifikácia	qualifying_position, best_qualifying_ms	qualifying
Zastávky v boxoch	pit_stop_count, total_pit_duration_ms	pit_stops
Časy kôl	avg_lap_time_ms, laps_led	lap_times
Priebežné poradie	standing_points, standing_position, standing_wins	driver_standings
Odvodené (window functions)	season_points_cum, standing_position_change, driver_race_number	vypočítané
Status	status, status_group	status

Stĺpce status a status_group sú degenerované dimenzie: ide o popisné atribúty uložené priamo vo faktovej tabuľke, pre ktoré sme nevytvárali samostatnú dimenziu. status_group zaraďuje výsledok do troch skupín: Finished (dokončil), Lapped (dokončil s odstupom jedného alebo viacerých kôl) a Did not finish (nedokončil).

Aditivita metrík:

Typ	Stĺpce	Poznámka
Aditívne	points, laps, laps_led, pit_stop_count, total_pit_duration_ms	možno sčítavať cez všetky dimenzie
Neaditívne	grid_position, finish_position, qualifying_position, standing_position, fastest_lap_rank, avg_lap_time_ms, fastest_lap_time_ms, fastest_lap_speed_kmh, best_qualifying_ms	má zmysel priemer, minimum alebo maximum
Semi-aditívne	standing_points, standing_wins, season_points_cum	sú kumulatívne, nemožno ich sčítavať naprieč pretekmi jednej sezóny

Metriky z qualifying, pit_stops, lap_times a driver_standings môžu byť NULL pre preteky, pri ktorých zdroj tieto údaje neobsahuje (typicky staršie sezóny). Tabuľky sa preto pripájajú cez LEFT JOIN, aby sa výsledok pretekov nestratil.

2.3 Dimenzie
dim_driver

Údaje o jazdcoch. Vzťah k faktu: 1 : N (jazdec má veľa výsledkov).

Stĺpec	Typ	Popis
driver_id	INT (PK)	identifikátor jazdca
driver_ref	VARCHAR(50)	textový identifikátor (business key)
driver_number	SMALLINT	stále číslo jazdca
driver_code	CHAR(3)	trojpísmenový kód (napr. HAM)
first_name, last_name	VARCHAR(50)	meno a priezvisko
full_name	VARCHAR(101)	celé meno
birth_date	DATE	dátum narodenia
nationality	VARCHAR(50)	národnosť
dim_constructor

Údaje o konštruktéroch (tímoch). Vzťah k faktu: 1 : N.

Stĺpec	Typ	Popis
constructor_id	INT (PK)	identifikátor tímu
constructor_ref	VARCHAR(50)	textový identifikátor (business key)
constructor_name	VARCHAR(100)	názov tímu
nationality	VARCHAR(50)	národnosť tímu
dim_circuit

Údaje o okruhoch. Vzťah k faktu: 1 : N.

Stĺpec	Typ	Popis
circuit_id	INT (PK)	identifikátor okruhu
circuit_ref	VARCHAR(50)	textový identifikátor (business key)
circuit_name	VARCHAR(100)	názov okruhu
city	VARCHAR(100)	mesto
country	VARCHAR(50)	krajina
latitude, longitude	DECIMAL(9,6)	GPS súradnice
altitude_m	SMALLINT	nadmorská výška v metroch
dim_race

Údaje o pretekoch (Veľkých cenách) a ich zaradení v kalendári. Vzťah k faktu: 1 : N.

Stĺpec	Typ	Popis
race_id	INT (PK)	identifikátor pretekov
season_year	SMALLINT	sezóna (rok)
season_decade	SMALLINT	dekáda sezóny, odvodený atribút
round_number	SMALLINT	poradie pretekov v sezóne
race_name	VARCHAR(100)	názov Veľkej ceny
race_date	DATE	dátum pretekov
race_month	TINYINT	mesiac pretekov, odvodený atribút
race_time	TIME	čas štartu

Samostatnú dimenziu dim_date sme nevytvárali. Pretek sa koná v jeden deň a časové atribúty potrebné pre analýzu (rok, dekáda, mesiac) sú súčasťou dim_race.

Primárne kľúče dimenzií preberáme zo zdrojových identifikátorov zo staging vrstvy. V diagrame sú označené ako auto increment.

2.4 Typy SCD (Slowly Changing Dimensions)
Dimenzia	Typ SCD	Zdôvodnenie
dim_race	Typ 0	Preteky sú ukončené historické udalosti. Ich atribúty (dátum, kolo, názov) sa po konaní nemenia.
dim_circuit	Typ 1	Zmeny sú zriedkavé a ide o opravy údajov (názov, súradnice). História nie je pre analýzu potrebná, preto sa hodnota prepíše.
dim_constructor	Typ 1	Zmena názvu tímu je v zdroji vedená ako nový konštruktér s vlastným identifikátorom, takže história sa zachová prirodzene. Pri existujúcom tíme sa údaje len opravujú.
dim_driver	Typ 1	Meno, dátum narodenia a národnosť sú stabilné údaje. Prípadná zmena je oprava chyby.

Typ 2 sme nepoužili, pretože dataset je historický archív. Zmena atribútov dimenzií v čase nie je súčasťou analyzovaných otázok. Tím, za ktorý jazdec jazdí, je navyše uložený priamo vo faktovej tabuľke (dim_constructor_constructor_id), takže história príslušnosti jazdca k tímu sa zachováva bez SCD. Jediný atribút, pri ktorom by Typ 2 dával zmysel, je driver_number (jazdci si môžu číslo meniť), no v našich analýzach ho nepoužívame na porovnávanie v čase.

Dimenzie sú v dbt materializované ako tabuľky, ktoré sa pri každom behu dbt run prebudujú zo staging vrstvy. Prepísanie hodnôt zodpovedá správaniu SCD Typu 1.

2.5 Window functions vo faktovej tabuľke

Faktová tabuľka využíva tri window functions, ktoré počítajú odvodené metriky v CTE windowed:

Stĺpec	Funkcia	Definícia	Účel
season_points_cum	SUM() OVER	súčet bodov jazdca v sezóne, partícia driver_id, season_year, poradie podľa round_number, result_id	kumulatívne body jazdca počas sezóny
standing_position_change	LAG() OVER	pozícia v šampionáte po predchádzajúcich pretekoch mínus aktuálna pozícia, rovnaká partícia a poradie	zmena pozície v poradí šampionátu, kladná hodnota znamená zlepšenie, v prvom preteku sezóny je NULL
driver_race_number	ROW_NUMBER() OVER	poradové číslo výsledku jazdca naprieč kariérou, partícia driver_id, poradie podľa race_date, race_id, result_id	koľký pretek v poradí jazdec absolvoval

Podrobný SQL kód je uvedený v kapitole o transformácii.


3. ELT proces v dbt


Dáta spracúvame procesom ELT (Extract, Load, Transform) v databáze PostgreSQL, ktorú spravujeme cez pgAdmin 4. Transformácie sú automatizované nástrojom dbt. Nástroj MySQL Workbench sme použili len na vytvorenie diagramov (ERD a STAR schéma), samotné spracovanie prebieha výlučne v PostgreSQL.

Projekt používa medailónovú architektúru s tromi vrstvami a jednou reportovacou vrstvou:

Vrstva	Schéma v databáze	Obsah	Umiestnenie v repozitári
Bronze	bronze	surové dáta z CSV súborov bez úprav	ingestion/
Silver	dbt_silver	vyčistené a pretypované staging modely	models/staging/
Gold	dbt_gold	dimenzie a faktová tabuľka	models/marts/
Reporting	dbt_reporting	reportovacie modely pre vizualizácie	models/reporting/

Všetky schémy sú v databáze formula_dbt.

3.1 Extract
Zdrojové dáta a databáza

Zdrojové dáta tvorí 13 CSV súborov, ktoré sú súčasťou repozitára v priečinku ingestion/data/. Importujeme ich do databázy formula_dbt, schémy bronze.

Import do bronze vrstvy

Skript v priečinku ingestion/ vytvorí schému bronze, pre každý CSV súbor jednu tabuľku a naplní ich príkazom \copy. Skript sa spúšťa v nástroji psql z priečinka ingestion/, pretože cesty v príkazoch \copy (./data/...) sú relatívne k aktuálnemu adresáru.

Každá bronze tabuľka má stĺpce zhodné so zdrojovým CSV a dva technické stĺpce:

_source_file je názov zdrojového súboru (predvolená hodnota),
_loaded_at je čas načítania riadku (now()), podľa ktorého neskôr vyberáme najnovší záznam pri deduplikácii.

Príklad pre tabuľku circuits:

sql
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

Vysvetlenie parametrov príkazu \copy:

Parameter	Účel
FORMAT csv	súbor je vo formáte CSV (hodnoty v úvodzovkách, oddeľovač čiarka)
HEADER true	prvý riadok je hlavička a pri importe sa preskočí
NULL '\N'	zdrojové súbory značia chýbajúce hodnoty textom \N, ktorý sa pri importe prevedie na NULL
ENCODING 'UTF8'	súbory sa čítajú v kódovaní UTF-8
zoznam stĺpcov	stĺpce sa mapujú explicitne, takže technické stĺpce _source_file a _loaded_at dostanú predvolené hodnoty

PostgreSQL ukladá názvy stĺpcov zapísané bez úvodzoviek malými písmenami, preto sú v bronze vrstve stĺpce dostupné ako circuitid, raceid a podobne. Staging modely s týmito názvami pracujú.

Definícia zdrojov (sources.yml)

Bronze tabuľky sú v dbt zaregistrované ako zdroj bronze v súbore models/sources.yml. Staging modely sa na ne odkazujú funkciou source(), vďaka čomu dbt pozná závislosti medzi vrstvami a vie vytvoriť graf pôvodu dát (lineage).

yaml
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
Staging modely (silver vrstva)

Pre každú zdrojovú tabuľku existuje jeden staging model stg_<tabuľka> v priečinku models/staging/, ktorý je zapísaný do schémy dbt_silver. Všetky modely majú rovnakú štruktúru:

CTE source načíta zdrojovú tabuľku a pomocou ROW_NUMBER() očísluje riadky s rovnakým kľúčom podľa _loaded_at zostupne (najnovší záznam má rn = 1).
Záverečný SELECT ponechá len riadky s rn = 1 a nenulovým kľúčom, pretypuje stĺpce, odstráni nadbytočné medzery funkciou TRIM, a premenuje stĺpce do tvaru snake_case.

Príklad stg_circuits.sql:

sql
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

Príklad stg_results.sql s prevodom času najrýchlejšieho kola z textu (1:27.452) na milisekundy:

sql
WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY resultid ORDER BY _loaded_at DESC) AS rn
    FROM {{ source('bronze', 'results') }}
)
SELECT  resultid::INT AS result_id,
        raceid::INT AS race_id,
        driverid::INT AS driver_id,
        constructorid::INT AS constructor_id,
        grid::INT AS grid_position,
        position::INT AS finish_position,
        positionorder::INT AS position_order,
        points::NUMERIC(6,2) AS points,
        laps::INT AS laps,
        milliseconds::BIGINT AS race_time_ms,
        rank::INT AS fastest_lap_rank,
        CASE
            WHEN TRIM(fastestlaptime) ~ '^[0-9]+:[0-9]{2}\.[0-9]{3}$'
                THEN ROUND((SPLIT_PART(TRIM(fastestlaptime), ':', 1)::NUMERIC * 60
                     + SPLIT_PART(TRIM(fastestlaptime), ':', 2)::NUMERIC) * 1000)::INT
            ELSE NULL
        END AS fastest_lap_time_ms,
        fastestlapspeed::NUMERIC(8,3) AS fastest_lap_speed_kmh,
        statusid::INT AS status_id
        -- ... ďalšie stĺpce
FROM source
WHERE rn = 1 AND resultid IS NOT NULL
  AND raceid IS NOT NULL AND driverid IS NOT NULL AND constructorid IS NOT NULL

Prehľad všetkých 13 staging modelov:

Model	Zdroj	Kľúč deduplikácie	Hlavné úpravy
stg_circuits	circuits	circuitid	TRIM, premenovanie stĺpcov
stg_constructors	constructors	constructorid	TRIM, premenovanie stĺpcov
stg_drivers	drivers	driverid	TRIM, UPPER pre kód jazdca, zloženie full_name
stg_seasons	seasons	year	výber stĺpca season_year
stg_status	status	statusid	TRIM, premenovanie na status_name
stg_races	races	raceid	pretypovanie dátumu a času, premenovanie
stg_results	results	resultid	prevod času najrýchlejšieho kola na milisekundy, UPPER pre position_text
stg_qualifying	qualifying	qualifyid	prevod časov Q1, Q2, Q3 na milisekundy
stg_lap_times	lap_times	raceid, driverid, lap	výber stĺpcov a premenovanie
stg_pit_stops	pit_stops	raceid, driverid, stop	výber stĺpcov a premenovanie
stg_driver_standings	driver_standings	raceid, driverid	UPPER pre position_text, premenovanie
stg_constructor_standings	constructor_standings	constructorstandingsid	UPPER pre position_text, premenovanie
stg_constructor_results	constructor_results	constructorresultsid	UPPER a TRIM pre status

Modely stg_constructor_standings a stg_constructor_results sú v silver vrstve k dispozícii, no dimenzionálny model ich nevyužíva, pretože analýza je zameraná na výkonnosť jazdcov a výsledky pretekov.

3.2 Load

Load fáza napĺňa gold vrstvu (schéma dbt_gold): štyri dimenzie a faktovú tabuľku. Modely sú v priečinku models/marts/ a čítajú dáta zo staging modelov cez ref().

Dimenzie

Dimenzie vychádzajú zo staging modelov takmer 1:1. Chýbajúce hodnoty textových atribútov nahrádzame hodnotou unknown, aby sa v reportoch nezobrazovali prázdne hodnoty.

dim_circuit.sql:

sql
SELECT  c.circuit_id, c.circuit_ref, c.circuit_name, c.city, c.country,
        c.latitude, c.longitude, c.altitude_m
FROM {{ ref('stg_circuits') }} c

dim_constructor.sql:

sql
SELECT  c.constructor_id, c.constructor_ref, c.constructor_name,
        COALESCE(c.nationality, 'unknown') AS nationality
FROM {{ ref('stg_constructors') }} c

dim_driver.sql:

sql
SELECT  d.driver_id, d.driver_ref, d.driver_number,
        COALESCE(d.driver_code, 'unknown') AS driver_code,
        d.first_name, d.last_name, d.full_name, d.birth_date,
        COALESCE(d.nationality, 'unknown') AS nationality
FROM {{ ref('stg_drivers') }} d

dim_race.sql odvodzuje dekádu sezóny celočíselným delením a mesiac z dátumu. Spojenie so stg_seasons zabezpečí, že dimenzia obsahuje len preteky z existujúcich sezón.

sql
SELECT  r.race_id, r.season_year,
        (r.season_year / 10 * 10)::INT AS season_decade,
        r.round_number, r.race_name, r.race_date,
        EXTRACT(MONTH FROM r.race_date)::INT AS race_month,
        r.race_time
FROM {{ ref('stg_races') }} r
JOIN {{ ref('stg_seasons') }} s ON s.season_year = r.season_year
Faktová tabuľka fact_race_result

Faktová tabuľka je zostavená v niekoľkých CTE:

CTE	Účel
base	základ z stg_results, doplnený o okruh a sezónu z stg_races a o názov statusu zo stg_status, vypočíta status_group
pit	agregácia zastávok v boxoch na úroveň (pretek, jazdec): počet a celkové trvanie
laps	agregácia časov kôl na úroveň (pretek, jazdec): priemerný čas kola a počet kôl na čele
joined	pripojenie kvalifikácie, zastávok, časov kôl a priebežného poradia cez LEFT JOIN, najlepší kvalifikačný čas určuje funkcia LEAST
windowed	výpočet odvodených metrík pomocou window functions (kapitola 3.3)
záverečný SELECT	pripojenie dimenzií cez JOIN a výber stĺpcov do výslednej tabuľky

Funkcia LEAST ignoruje hodnoty NULL, takže najlepší čas sa určí aj vtedy, ak jazdec nepostúpil do všetkých segmentov kvalifikácie.

Záverečné spojenia s dimenziami zabezpečujú referenčnú integritu: do faktu sa dostanú len riadky, ktoré majú záznam vo všetkých štyroch dimenziách.

Model obsahuje hooky, ktoré na čas behu modelu vypnú v plánovači PostgreSQL používanie vnorených cyklov (nested loop):

sql
{{ config(
    pre_hook="SET enable_nestloop = off",
    post_hook="RESET enable_nestloop"
) }}

Bez nich plánovač volil pre spojenie nad window functions vnorené cykly a dbt build trval niekoľko minút. Nastavenie platí len pre reláciu, v ktorej sa model buduje, a po dokončení sa vráti na predvolenú hodnotu.

Úplný kód modelu fact_race_result.sql
Validácia výsledkov

Správnosť dát kontrolujeme testami, ktoré sa spúšťajú príkazom dbt test.

Generické testy sú definované v models/schema.yml. Test unique overuje, že hodnoty v stĺpci sa neopakujú, a not_null, že stĺpec neobsahuje NULL. Aplikujeme ich na primárne kľúče staging modelov a na kľúče dimenzií a faktovej tabuľky.

yaml
models:
  - name: stg_circuits
    columns:
      - name: circuit_id
        data_tests:
          - unique
          - not_null

Singulárny test tests/assert_fact_rows_equals_results.sql overuje úplnosť a jedinečnosť faktovej tabuľky. Test je úspešný, ak nevráti žiadny riadok:

sql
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

Prvá časť hľadá výsledky zo staging vrstvy, ktoré sa vo fakte nenachádzajú (napríklad kvôli chýbajúcemu záznamu v dimenzii). Druhá časť hľadá duplicitné hodnoty result_id vo fakte, teda porušenie zrnitosti.

3.3 Transform

Táto kapitola zhŕňa transformačné kroky, ktoré v projekte vykonávame. Podrobný popis a SQL príkazy sú nižšie.

3.3.1 Čistenie dát
<!-- DOPLNIŤ: NULL hodnoty (\N), TRIM, UPPER, COALESCE, regex validácia časov, kódovanie. Pre každý krok uviesť SQL a účel. -->
3.3.2 Deduplikácia
<!-- DOPLNIŤ: ROW_NUMBER() OVER (PARTITION BY ... ORDER BY _loaded_at DESC), filter rn = 1, kľúče pri jednotlivých tabuľkách. -->
3.3.3 Pretypovanie (casty)
<!-- DOPLNIŤ: ::INT, ::NUMERIC, ::DATE, ::TIME, prevod časov kôl z textu na milisekundy. -->
3.3.4 Tvorba dimenzií a SCD
<!-- DOPLNIŤ: odkaz na kapitolu 2.4, typy SCD pre jednotlivé dimenzie a ich implementácia v dbt. -->
3.3.5 Window functions vo faktovej tabuľke
<!-- DOPLNIŤ: SUM() OVER, LAG() OVER, ROW_NUMBER() OVER. Pre každú funkciu uviesť SQL, partíciu, poradie a význam metriky (prehľad je v kapitole 2.5). -->


4. Vizualizácia dát


Vizualizácie vychádzajú z dimenzionálneho modelu v gold vrstve a z reportovacích modelov dbt v schéme dbt_reporting. Dotazy sme spúšťali v nástroji pgAdmin 4 (Query Tool) a grafy sme vytvorili pomocou jeho vstavanej funkcie Graph Visualiser.

<!-- DOPLNIŤ: stručný úvod, napr. ktoré reportovacie modely v models/reporting/ sa používajú a kde sú uložené obrázky grafov (napr. analyses/img/). -->

Všetky dotazy sú uložené aj v súbore analyses/analytic_queries.sql.

4.1 Vizualizácia 1: <!-- DOPLNIŤ: názov -->

Otázka: <!-- DOPLNIŤ: na akú otázku graf odpovedá -->

SQL dotaz:

sql
-- DOPLNIŤ

Graf:

Obrázok 3: <!-- DOPLNIŤ: popis -->

Interpretácia: <!-- DOPLNIŤ: čo graf ukazuje -->

4.2 Vizualizácia 2: <!-- DOPLNIŤ: názov -->

Otázka: <!-- DOPLNIŤ -->

SQL dotaz:

sql
-- DOPLNIŤ

Graf:

<!-- DOPLNIŤ -->

Obrázok 4: <!-- DOPLNIŤ -->

Interpretácia: <!-- DOPLNIŤ -->

4.3 Vizualizácia 3: <!-- DOPLNIŤ: názov -->

Otázka: <!-- DOPLNIŤ -->

SQL dotaz:

sql
-- DOPLNIŤ

Graf:

<!-- DOPLNIŤ -->

Obrázok 5: <!-- DOPLNIŤ -->

Interpretácia: <!-- DOPLNIŤ -->

4.4 Vizualizácia 4: <!-- DOPLNIŤ: názov -->

Otázka: <!-- DOPLNIŤ -->

SQL dotaz:

sql
-- DOPLNIŤ

Graf:

<!-- DOPLNIŤ -->

Obrázok 6: <!-- DOPLNIŤ -->

Interpretácia: <!-- DOPLNIŤ -->

4.5 Vizualizácia 5: <!-- DOPLNIŤ: názov -->

Otázka: <!-- DOPLNIŤ -->

SQL dotaz:

sql
-- DOPLNIŤ

Graf:

<!-- DOPLNIŤ -->

Obrázok 7: <!-- DOPLNIŤ -->

Interpretácia: <!-- DOPLNIŤ -->

<!-- Zadanie vyžaduje minimálne 5 vizualizácií. Ďalšie pridajte rovnakou štruktúrou ako podkapitolu 4.6, 4.7 a podobne. -->


5. Štruktúra repozitára


Repozitár kopíruje štruktúru dbt projektu:

databazy-projekt/
├── dbt_project.yml                # hlavný konfiguračný súbor projektu a materializácií
├── analyses/                      # analytické dotazy a grafy vyexportované z pgAdmin
│   └── analytic_queries.sql       # SQL dotazy použité pre vizualizácie
├── models/                        # SQL modely pre silver a gold vrstvu a reportovanie
│   ├── sources.yml                # definícia zdrojových tabuliek (bronze)
│   ├── schema.yml                 # testy atribútov dimenzií a faktovej tabuľky
│   ├── staging/                   # silver vrstva: staging modely
│   ├── marts/                     # gold vrstva: dimenzie a faktová tabuľka
│   └── reporting/                 # dbt reportovacie modely
├── tests/                         # singulárne dbt testy
│   └── assert_fact_rows_equals_results.sql
├── ingestion/                     # SQL import zdrojových dát do bronze vrstvy cez \copy
│   └── data/                      # zdrojové CSV súbory
├── diagram/                       # ERD a STAR diagram
│   ├── Formula_dbt_model_povodny.png
│   └── Formula_dbt_model_star.png
└── README.md                      # dokumentácia projektu
<!-- DOPLNIŤ: skontrolovať, či štruktúra zodpovedá skutočnému repozitáru (výstup príkazu tree alebo screenshot). Upraviť názvy súborov a pridať prípadné ďalšie súbory (napr. názov skriptu v ingestion/, obrázky grafov). -->
5.1 Spustenie projektu
<!-- DOPLNIŤ: postup na reprodukciu, napr. 1. naklonovanie repozitára, 2. vytvorenie databázy formula_dbt v PostgreSQL, 3. spustenie importu zo zložky ingestion/ (psql), 4. konfigurácia profiles.yml (bez hesiel), 5. príkazy dbt (napr. dbt run, dbt test, dbt build). -->
Autori
Andrej Denko
David Novotný

Projekt vznikol v rámci predmetu Databázové systémy na Univerzite Konštantína filozofa v Nitre (UKF).
