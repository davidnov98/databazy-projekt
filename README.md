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
