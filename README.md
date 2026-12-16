Formula F1 zavody DBT
# Dataset
[Formula F1](https://github.com/rfordatascience/tidytuesday/tree/main/data/2021/2021-09-07)

1.1 Voľba datasetu

Pre projekt sme zvolili dataset Formula 1 Races z iniciatívy TidyTuesday (týždeň 37, 2021), ktorého pôvodným zdrojom je databáza Ergast Motor Racing Data. Obsahuje kompletnú históriu Majstrovstiev sveta Formuly 1 od sezóny 1950.

Dataset sme si vybrali z týchto dôvodov:

Prirodzená relačná štruktúra. Dáta sú rozdelené do 13 prepojených tabuliek s jasnými primárnymi a cudzími kľúčmi, takže sú vhodné na demonštráciu transformácie do dimenzionálneho modelu.
Jasne oddeliteľné fakty a dimenzie. Výsledky pretekov sú merateľné udalosti (body, kolá, časy), zatiaľ čo jazdci, tímy, okruhy a preteky tvoria popisný kontext.
Dostatočný objem a dlhá história. Dáta pokrývajú viac ako 70 sezón, desiatky tisíc výsledkov a státisíce časov kôl.
Zrozumiteľná doména. Interpretácia výsledkov nevyžaduje špeciálne odborné znalosti.
Otvorená licencia. Dáta sú verejne dostupné vo formáte CSV.

1.2 Podporovaný biznis proces

Dáta podporujú proces organizácie, vyhodnocovania a evidencie pretekov Formuly 1. Každá sezóna (seasons) pozostáva z pretekov (races), ktoré sa konajú na okruhoch (circuits). V každom preteku štartujú jazdci (drivers) za konkrétne tímy (constructors). Najprv prebehne kvalifikácia určujúca štartovú pozíciu, potom samotné preteky, počas ktorých sa merajú časy kôl a evidujú zastávky v boxoch. Výsledkom je konečné poradie a pridelené body. Z nich sa priebežne počítajú priebežné poradia jazdcov a konštruktérov v šampionáte.

1.3 Typy údajov

Typ údajov	Príklady
Identifikátory a kľúče	raceId, driverId, circuitRef
Kategorické / textové	mená jazdcov, názvy tímov, národnosť, status (napr. „Finished“, „Engine“)
Číselné (miery)	points, laps, grid, position, milliseconds
Časové	dátum a čas pretekov, časy kôl, trvanie zastávok
Geografické	lat, lng, alt okruhov, krajina, mesto
Odkazy	url na stránky Wikipédie

1.4 Zameranie analýzy

Analýza bude zameraná na výkonnosť jazdcov a konštruktérov a bude využívať faktovú tabuľku fact_race_result. Cieľom je odpovedať na otázky ako:

Ktorí jazdci a tímy získali najviac bodov a víťazstiev v jednotlivých sezónach?
Aký vplyv má štartová pozícia (grid) na konečné umiestnenie?
Ako sa líši výkonnosť tímov na rôznych okruhoch a v rôznych krajinách?
Aké sú najčastejšie dôvody nedokončenia pretekov (status) a ako sa menia v čase?
Ako sa vyvíjali najrýchlejšie kolá a spoľahlivosť áut naprieč dekádami?

1.5 Popis tabuliek zdrojového datasetu

Tabuľka	Obsah a význam v doméne
circuits	Okruhy: názov, mesto, krajina, GPS súradnice a nadmorská výška. Určuje, kde sa preteky konajú.
constructors	Konštruktéri (tímy): názov a národnosť. Tím vyvíja a prevádzkuje autá.
drivers	Jazdci: meno, dátum narodenia, národnosť, stále číslo a trojpísmenový kód.
seasons	Sezóny (roky) šampionátu s odkazom na Wikipédiu.
races	Jednotlivé Veľké ceny: sezóna, poradové číslo kola, okruh, dátum a čas štartu.
results	Výsledky pretekov: jeden riadok pre jazdca v preteku (štartová a cieľová pozícia, body, kolá, čas, najrýchlejšie kolo, status). Centrálna tabuľka a základ faktovej tabuľky.
status	Číselník stavov ukončenia („Finished“, „Collision“, „Engine“ a pod.).
qualifying	Výsledky kvalifikácie: pozícia a časy v segmentoch Q1, Q2, Q3.
lap_times	Časy jednotlivých kôl každého jazdca v preteku a poradie po kole.
pit_stops	Zastávky v boxoch: číslo zastávky, kolo, čas a trvanie.
driver_standings	Priebežné poradie jazdcov v šampionáte po každom preteku (body, pozícia, víťazstvá).
constructor_standings	Priebežné poradie konštruktérov po každom preteku.
constructor_results	Body získané konštruktérom v konkrétnom preteku.

1.6 ERD pôvodnej dátovej štruktúry
