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
 
\copy bronze.circuits (circuitId, circuitRef, name, location, country, lat, lng, alt, url) FROM './data/circuits.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.constructors (constructorId, constructorRef, name, nationality, url) FROM './data/constructors.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.drivers (driverId, driverRef, number, code, forename, surname, dob, nationality, url) FROM './data/drivers.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.races (raceId, year, round, circuitId, name, date, time, url) FROM './data/races.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');
\copy bronze.results (resultId, raceId, driverId, constructorId, number, grid, position, positionText, positionOrder, points, laps, time, milliseconds, fastestLap, rank, fastestLapTime, fastestLapSpeed, statusId) FROM './data/results.csv' WITH (FORMAT csv, HEADER true, NULL '\N', ENCODING 'UTF8');