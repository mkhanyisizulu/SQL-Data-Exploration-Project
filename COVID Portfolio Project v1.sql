-- Covid 19 Data Exploration

-- Skills used: Joins, CTE's, Temp Tables, Windows Functions, Aggregate Functions, Creating Views, Converting Data Types


-- select Data That  we are going to be using


Select location, date, total_cases, new_cases, total_deaths, population
From PortfolioProject.dbo.CovidDeaths
Where continent IS NOT NULL
Order By 1,2;

-- looking at total cases vs total deaths
-- Shows the likelihood of dying if you contract covid in your country
Select location, date, total_cases,  total_deaths, (total_deaths/total_cases)*100 AS Deathpercentage
From PortfolioProject.dbo.CovidDeaths
Where location LIKE 'South Africa'
AND continent IS NOT NULL
Order By 1,2;

-- Total cases vs population
-- Shows what percentage of population got covid

Select location, date, total_cases,  population, (total_deaths/population)*100 AS Casepercentage
From PortfolioProject.dbo.CovidDeaths
--WHERE location LIKE 'South Africa'
Where continent IS NOT NULL
Order By 1,2;

-- Looking at Countries with the Highest Infection Rate compared to Population

Select location, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/population))*100 AS PercentPopultionInfected
From PortfolioProject.dbo.CovidDeaths
Where continent IS NOT NULL
GROUP BY location, population
Order By PercentPopultionInfected DESC

-- Countries with The Highest Death Count per population 


Select location, MAX(cast(total_deaths as INT)) as TotalDeathCount
From PortfolioProject.dbo.CovidDeaths
Where continent IS NOT NULL
GROUP BY location
Order By TotalDeathCount DESC


-- LET'S BREAK THINGS DOWN BY CONTINENT

--Showing the continents with the highest death counts per population


Select continent, MAX(cast(total_deaths as INT)) as TotalDeathCount
From PortfolioProject.dbo.CovidDeaths
Where continent IS NOT NULL
GROUP BY continent
Order By TotalDeathCount DESC

-- alternate with better results
Select location, MAX(cast(total_deaths as INT)) as TotalDeathCount
From PortfolioProject.dbo.CovidDeaths
Where continent IS NULL
GROUP BY location
Order By TotalDeathCount DESC

-- Looking at Continents with the Highest Infection Rate compared to Population

Select continent, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/population))*100 AS PercentPopultionInfected
From PortfolioProject.dbo.CovidDeaths
Where continent IS NOT NULL
GROUP BY continent, population
Order By PercentPopultionInfected DESC

-- Looking at total cases vs population
--Shows what percentage of population got covid

Select continent, date, total_cases,  population, (total_deaths/population)*100 AS Casepercentage
From PortfolioProject.dbo.CovidDeaths
Where continent IS NOT NULL
Order By 1,2;



-- GLOBAL NUMBERS

Select date, SUM(new_cases) AS Total_cases , SUM(cast(new_deaths as INT)) AS Total_deaths, SUM(CAST(new_deaths as INT))/SUM(new_cases)*100 AS DeathPercentage
From PortfolioProject.dbo.CovidDeaths
Where continent IS NOT NULL
GROUP BY date
Order By 1,2;

-- TOTAL OVERALL
Select SUM(new_cases) AS Total_cases , SUM(cast(new_deaths as INT)) AS Total_deaths, SUM(CAST(new_deaths as INT))/SUM(new_cases)*100 AS DeathPercentage
From PortfolioProject.dbo.CovidDeaths
-- WHERE location LIKE 'South Africa'
Where continent IS NOT NULL
Order By 1,2;

-- Looking at Total Population vs Vaccinations
-- Shows Percentage of Population that has recieved at least one Covid Vaccine


Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, Sum(cast(vac.new_vaccinations as int)) OVER(PARTITION BY dea.location ORDER BY dea.location , dea.date) AS RollingPeopleVaccinated
From PortfolioProject.dbo.CovidDeaths dea
JOIN PortfolioProject.dbo.CovidVaccinations vac
	on dea.location =vac.location
	and dea.date = vac.date
Where dea.continent IS NOT NULL
Order By 2,3

-- Using CTE to perform Calculation on Partition By in previous query

with popvsvac (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated) as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, Sum(cast(vac.new_vaccinations as int)) OVER(PARTITION BY dea.location ORDER BY dea.location , dea.date) AS RollingPeopleVaccinated
From PortfolioProject.dbo.CovidDeaths dea
JOIN PortfolioProject.dbo.CovidVaccinations vac
	on dea.location =vac.location
	and dea.date = vac.date
Where dea.continent IS NOT NULL
)
Select *, (RollingPeopleVaccinated/population)*100 

-- Using Temp Table to perform Calculation on Partition By in previous query

DROP TABLE IF EXISTS #PercentPopulationVaccinated
CREATE TABLE #PercentPopulationVaccinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
RollingPeopleVaccinated numeric
)
INSERT INTO #PercentPopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, Sum(cast(vac.new_vaccinations as int)) OVER(PARTITION BY dea.location ORDER BY dea.location , dea.date) AS RollingPeopleVaccinated
From PortfolioProject.dbo.CovidDeaths dea
JOIN PortfolioProject.dbo.CovidVaccinations vac
	on dea.location =vac.location
	and dea.date = vac.date
--WHERE dea.continent IS NOT NULL
--order by 2,3

Select *, (RollingPeopleVaccinated/population)*100 AS Rollingpercentage
From #PercentPopulationVaccinated

-- Creating view to store data for later Visualization

CREATE VIEW PercentPopulationVaccinated AS 
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, Sum(cast(vac.new_vaccinations as int)) OVER(PARTITION BY dea.location ORDER BY dea.location , dea.date) AS RollingPeopleVaccinated
From PortfolioProject.dbo.CovidDeaths dea
JOIN PortfolioProject.dbo.CovidVaccinations vac
	on dea.location =vac.location
	and dea.date = vac.date
Where dea.continent IS NOT NULL