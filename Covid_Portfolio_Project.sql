-- Table# 1: CovidDeaths

SELECT *
FROM PortfolioProject2..CovidDeaths
ORDER BY 3,4

-- Table# 2: CovidVaccinations

SELECT *
FROM PortfolioProject2..CovidVaccinations
ORDER BY 3,4

-- Data that we will going to explore

SELECT location, date, total_cases, new_cases, total_deaths, population
FROM PortfolioProject2..CovidDeaths
ORDER BY 1,2

-- Total cases vs total deaths

SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS death_percentage
FROM PortfolioProject2..CovidDeaths
ORDER BY 1,2

-- Creating a table with only the countries in South Asia

DROP TABLE IF EXISTS south_asia
SELECT *
INTO south_asia
FROM PortfolioProject2..CovidDeaths
WHERE location IN ('Afghanistan', 'Bangladesh', 'Bhutan', 'India',
'Maldives', 'Nepal', 'Pakistan', 'Sri Lanka')

-- Total cases vs total deaths

SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS death_percentage
FROM south_asia
ORDER BY 1,2

-- Total cases vs population

SELECT location, date, population, total_cases, (total_cases/population)*100 AS infected_percentage
FROM south_asia
ORDER BY 1,2

-- Countries with highest infected cases vs population 

SELECT location, population, MAX(total_cases) AS highest_cases, MAX((total_cases/population)*100) AS infected_percentage
FROM south_asia
GROUP BY location, population
ORDER BY 4 DESC

-- Countries with highest deaths vs population 

SELECT location, population, MAX(CAST(total_deaths AS int)) AS highest_deaths
FROM south_asia
GROUP BY location, population
ORDER BY 3 DESC

-- Continents with highest deaths 

SELECT location, MAX(CAST(total_deaths AS int)) AS highest_deaths
FROM PortfolioProject2..CovidDeaths
WHERE continent IS NULL
GROUP BY location
ORDER BY 2 DESC

-- Continents with total deaths 

SELECT location, SUM(CAST(total_deaths AS int)) AS total_deaths
FROM PortfolioProject2..CovidDeaths
WHERE continent IS NULL
GROUP BY location
ORDER BY 2 DESC

-- Looking at Global numbers
-- New cases vs new deaths

SELECT date, SUM(new_cases) AS new_cases, SUM(CAST(new_deaths AS int)) AS new_deaths,
SUM(CAST(new_deaths AS int))/SUM(new_cases) AS death_percentage
FROM PortfolioProject2..CovidDeaths
WHERE continent IS NOT NULL
GROUP BY date
ORDER BY 1

-- Joining two tables
SELECT *
FROM PortfolioProject2..CovidDeaths AS d
JOIN PortfolioProject2..CovidVaccinations AS v
	ON d.location = v.location
	AND d.date = v.date

SELECT d.continent, d.location, d.date, d.population, v.new_vaccinations
FROM PortfolioProject2..CovidDeaths AS d
JOIN PortfolioProject2..CovidVaccinations AS v
	ON d.location = v.location
	AND d.date = v.date
WHERE d.continent IS NOT NULL
ORDER BY 2,3

-- Rolling sum of vaccinated people

SELECT d.continent, d.location, d.date, d.population, v.new_vaccinations,
SUM(CONVERT(int,v.new_vaccinations)) OVER(PARTITION BY d.location ORDER BY d.location, d.date) AS people_vaccinated
FROM PortfolioProject2..CovidDeaths AS d
JOIN PortfolioProject2..CovidVaccinations AS v
	ON d.location = v.location
	AND d.date = v.date
WHERE d.continent IS NOT NULL
ORDER BY 2,3


-- Total vaccinations vs Populations
--Using CTE

WITH pvc (Continet, Location, Date, Population, New_vaccinations, People_vaccinated) AS
(SELECT d.continent, d.location, d.date, d.population, v.new_vaccinations,
SUM(CONVERT(int,v.new_vaccinations)) OVER(PARTITION BY d.location ORDER BY d.location, d.date) AS people_vaccinated
FROM PortfolioProject2..CovidDeaths AS d
JOIN PortfolioProject2..CovidVaccinations AS v
	ON d.location = v.location
	AND d.date = v.date
WHERE d.continent IS NOT NULL)

SELECT *, (People_vaccinated/Population)*100 AS Vaccination_percentage
FROM pvc

-- Using TEMP TABLE

DROP TABLE IF EXISTS pvcs
SELECT d.continent, d.location, d.date, d.population, v.new_vaccinations,
SUM(CONVERT(int,v.new_vaccinations)) OVER(PARTITION BY d.location ORDER BY d.location, d.date) AS people_vaccinated
INTO pvcs
FROM PortfolioProject2..CovidDeaths AS d
JOIN PortfolioProject2..CovidVaccinations AS v
	ON d.location = v.location
	AND d.date = v.date
WHERE d.continent IS NOT NULL

SELECT *, (People_vaccinated/Population)*100 AS Vaccination_percentage
FROM pvcs

-- Another formula
CREATE TABLE newta
(Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
People_vaccinated numeric)

INSERT INTO newta
SELECT d.continent, d.location, d.date, d.population, v.new_vaccinations,
SUM(CONVERT(int,v.new_vaccinations)) OVER(PARTITION BY d.location ORDER BY d.location, d.date) AS people_vaccinated
FROM PortfolioProject2..CovidDeaths AS d
JOIN PortfolioProject2..CovidVaccinations AS v
	ON d.location = v.location
	AND d.date = v.date
WHERE d.continent IS NOT NULL

SELECT *, (People_vaccinated/Population)*100 AS Vaccination_percentage
FROM newta

-- Creating view for future visualization

CREATE VIEW newtab AS
SELECT d.continent, d.location, d.date, d.population, v.new_vaccinations,
SUM(CONVERT(int,v.new_vaccinations)) OVER(PARTITION BY d.location ORDER BY d.location, d.date) AS people_vaccinated
FROM PortfolioProject2..CovidDeaths AS d
JOIN PortfolioProject2..CovidVaccinations AS v
	ON d.location = v.location
	AND d.date = v.date
WHERE d.continent IS NOT NULL

SELECT *
FROM newtab
