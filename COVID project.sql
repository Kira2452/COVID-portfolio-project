USE PortfolioProject;

SELECT * 
FROM coviddeaths
WHERE continent is not null;

SELECT location, date, total_cases, new_cases, total_deaths, population
FROM coviddeaths
ORDER by 1,2;

# Total cases vs Total deaths
# shows likelihood of dying if you have been infected by covid in your country
SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as deaths_percentage
FROM coviddeaths
WHERE location like '%Russia%' # any country can be written 
ORDER by 1,2;

# Total cases vs Population
# Shows the percantage of population that got covid
SELECT location, date, total_cases, population, (total_cases/population)*100 as percentage_of_infected_population
FROM coviddeaths
ORDER by 1,2;

# Countries with highest infection rate compared to population
SELECT location, population, MAX(total_cases) as highest_infection_count, MAX((total_cases/population)*100) as percentage_of_infected_population
FROM coviddeaths
GROUP BY population, location
ORDER by percentage_of_infected_population desc;

# countries with the highest death count per population
SELECT location, MAX(CAST(total_deaths as SIGNED)) as total_death_count
FROM coviddeaths
WHERE continent is not null and location not in ('Europe', 'North America', 'European Union', 'South America')
GROUP BY location
ORDER by total_death_count desc;

# looking at the continents
SELECT continent, MAX(CAST(total_deaths as SIGNED)) as total_death_count
FROM coviddeaths
WHERE continent is not null 
GROUP BY continent
ORDER by total_death_count desc;

# global numbers by date
SELECT date, SUM(new_cases) as total_case, SUM(CAST(new_deaths as SIGNED)) as total_deaths, SUM(CAST(new_deaths as SIGNED))/SUM(new_cases)*100 as death_percentage
FROM coviddeaths
WHERE continent is not null
GROUP BY date
ORDER by 1,2;

# total population vs vaccinations
WITH Pop_vs_Vac (continent, location, date, population, new_vaccinations, rolling_people_vaccinated)
AS
(SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CONVERT(vac.new_vaccinations, SIGNED)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) as rolling_people_vaccinated
FROM coviddeaths dea
JOIN covidvaccinations vac
	ON dea.location = vac.location and dea.date = vac.date
WHERE dea.continent is not null and dea.continent != ' ' and vac.continent IS NOT NULL AND vac.continent != ''
#ORDER BY 2,3
)
SELECT *, (rolling_people_vaccinated/population)*100
FROM Pop_vs_Vac

# creating view
CREATE VIEW percent_population_vaccinated AS
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CONVERT(vac.new_vaccinations, SIGNED)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) as rolling_people_vaccinated
FROM coviddeaths dea
JOIN covidvaccinations vac
	ON dea.location = vac.location and dea.date = vac.date
WHERE dea.continent is not null and dea.continent != ' ' and vac.continent IS NOT NULL AND vac.continent != ''

