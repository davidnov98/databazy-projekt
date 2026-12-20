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