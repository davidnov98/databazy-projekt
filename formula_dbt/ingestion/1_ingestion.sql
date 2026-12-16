-- Active: 1790669352760@@127.0.0.1@5432@formula_dbt
CREATE SCHEMA IF NOT EXISTS bronze;
DROP TABLE IF EXISTS bronze.circuits, bronze.constructors, bronze.drivers,
                     bronze.races, bronze.results;
 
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
 
CREATE TABLE bronze.constructors (
    constructorId INT,
    constructorRef VARCHAR(50),
    name VARCHAR(100),
    nationality VARCHAR(50),
    url VARCHAR(255),
 
    _source_file TEXT DEFAULT 'constructors.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);
 
CREATE TABLE bronze.drivers (
    driverId INT,
    driverRef VARCHAR(50),
    number INT,
    code VARCHAR(10),
    forename VARCHAR(100),
    surname VARCHAR(100),
    dob DATE,
    nationality VARCHAR(50),
    url VARCHAR(255),
 
    _source_file TEXT DEFAULT 'drivers.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);
CREATE TABLE bronze.seasons (
    year INT,
    url VARCHAR(255),
    _source_file TEXT DEFAULT 'seasons.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);
CREATE TABLE bronze.status (
    statusId INT,
    status VARCHAR(50),
    _source_file TEXT DEFAULT 'status.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);
CREATE TABLE bronze.races (
    raceId INT,
    year INT,
    round INT,
    circuitId INT,
    name VARCHAR(100),
    date DATE,
    time TIME,
    url VARCHAR(255),
 
    _source_file TEXT DEFAULT 'races.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);
 
CREATE TABLE bronze.results (
    resultId INT,
    raceId INT,
    driverId INT,
    constructorId INT,
    number INT,
    grid INT,
    position INT,
    positionText VARCHAR(10),
    positionOrder INT,
    points NUMERIC(6,2),
    laps INT,
    time VARCHAR(30),
    milliseconds BIGINT,
    fastestLap INT,
    rank INT,
    fastestLapTime VARCHAR(20),
    fastestLapSpeed NUMERIC(8,3),
    statusId INT,
 
    _source_file TEXT DEFAULT 'results.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);
CREATE TABLE bronze.qualifying (
    qualifyId INT,
    raceId INT,
    driverId INT,
    constructorId INT,
    number INT,
    position INT,
    q1 VARCHAR(15),
    q2 VARCHAR(15),
    q3 VARCHAR(15),
 
    _source_file TEXT DEFAULT 'qualifying.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);
 
CREATE TABLE bronze.lap_times (
    raceId INT,
    driverId INT,
    lap INT,
    position INT,
    time VARCHAR(15),
    milliseconds INT,
 
    _source_file TEXT DEFAULT 'lap_times.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);
 
CREATE TABLE bronze.pit_stops (
    raceId INT,
    driverId INT,
    stop INT,
    lap INT,
    time TIME,
    duration VARCHAR(20),
    milliseconds INT,
 
    _source_file TEXT DEFAULT 'pit_stops.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);
 
CREATE TABLE bronze.driver_standings (
    driverStandingsId INT,
    raceId INT,
    driverId INT,
    points NUMERIC(8,2),
    position INT,
    positionText VARCHAR(10),
    wins INT,
 
    _source_file TEXT DEFAULT 'driver_standings.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);
 
CREATE TABLE bronze.constructor_standings (
    constructorStandingsId INT,
    raceId INT,
    constructorId INT,
    points NUMERIC(8,2),
    position INT,
    positionText VARCHAR(10),
    wins INT,
 
    _source_file TEXT DEFAULT 'constructor_standings.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);
 
CREATE TABLE bronze.constructor_results (
    constructorResultsId INT,
    raceId INT,
    constructorId INT,
    points NUMERIC(8,2),
    status VARCHAR(10),
 
    _source_file TEXT DEFAULT 'constructor_results.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);
\copy bronze.circuits (circuitId, circuitRef, name, location, country, lat, lng, alt, url) FROM './data/circuits.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.constructors (constructorId, constructorRef, name, nationality, url) FROM './data/constructors.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.drivers (driverId, driverRef, number, code, forename, surname, dob, nationality, url) FROM './data/drivers.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.seasons (year, url) FROM './data/seasons.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.status (statusId, status) FROM './data/status.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.races (raceId, year, round, circuitId, name, date, time, url) FROM './data/races.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.results (resultId, raceId, driverId, constructorId, number, grid, position, positionText, positionOrder, points, laps, time, milliseconds, fastestLap, rank, fastestLapTime, fastestLapSpeed, statusId) FROM './data/results.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.qualifying (qualifyId, raceId, driverId, constructorId, number, position, q1, q2, q3) FROM './data/qualifying.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.lap_times (raceId, driverId, lap, position, time, milliseconds) FROM './data/lap_times.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.pit_stops (raceId, driverId, stop, lap, time, duration, milliseconds) FROM './data/pit_stops.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.driver_standings (driverStandingsId, raceId, driverId, points, position, positionText, wins) FROM './data/driver_standings.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.constructor_standings (constructorStandingsId, raceId, constructorId, points, position, positionText, wins) FROM './data/constructor_standings.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.constructor_results (constructorResultsId, raceId, constructorId, points, status) FROM './data/constructor_results.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');