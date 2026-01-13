
--Cases in the united states
Select Location, date, total_cases, new_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
From portfolio_project..CovidDeaths$
Where location like '%states%'
and continent is not null
order by 1,2


--total cases vs populations

Select Location, date, total_cases, new_cases, population, (total_cases/population)*100 as casePercentage
From portfolio_project..CovidDeaths$
Where location like '%states%'
and continent is not null
order by 1,2

--highest population infection percentage

Select Location, population, MAX(total_cases) as HighestInfection, MAX((total_cases/population)*100) as infectionPercentage
From portfolio_project..CovidDeaths$
Group by location, population
order by infectionPercentage desc

--showing countries with Highest death count per population
Select Location, MAX(cast(Total_deaths as int)) as TotalDeathCount
from portfolio_project..CovidDeaths$
where continent is not null
group by location
order by TotalDeathCount desc

--deaths by continent 

Select continent, MAX(cast(Total_deaths as int)) as TotalDeathCount
from portfolio_project..CovidDeaths$
where continent is not null
group by continent
order by TotalDeathCount desc

--showing Locations sorted by continent and ordered by infection percentage
Select continent, Location, population, MAX(total_cases) as HighestInfection, MAX((total_cases/population)*100) as infectionPercentage
From portfolio_project..CovidDeaths$
where continent is not null
Group by continent, location, population
order by continent ,infectionPercentage desc





-- Global Numbers
Select date, SUM(new_cases) as TotalCases, SUM(cast(new_deaths as int)) as TotalDeaths, SUM(cast(new_deaths as int))/SUM(new_cases)*100 as DeathPercentage
from portfolio_project..CovidDeaths$
where continent is not null
Group by date
order by 1,2



---looking at total population vs vaccinations
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,SUM(convert(int, vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location, dea.date) as VaccinationRollOver
, (VaccinationRollOver/population)*100
from portfolio_project..CovidDeaths$ dea
join portfolio_project..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
order by 2,3


--USE CTE

with PopvsVac (continent, location,date,Population, new_vaccinations, VaccinationRollOver)
as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,SUM(convert(int, vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location, dea.date) as VaccinationRollOver
--, (VaccinationRollOver/population)*100
from portfolio_project..CovidDeaths$ dea
join portfolio_project..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3
)
Select *,(VaccinationRollOver/Population)*100
from PopvsVac

--Temp Table
DROP table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
date datetime,
Population numeric,
New_vaccinations numeric,
VaccinationRollOver numeric
)

Insert into #PercentPopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,SUM(convert(int, vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location, dea.date) as VaccinationRollOver
--, (VaccinationRollOver/population)*100
from portfolio_project..CovidDeaths$ dea
join portfolio_project..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3

Select *,(VaccinationRollOver/Population)*100
from #PercentPopulationVaccinated


--Creating view for later visuals
USE portfolio_project
go
Create View PercentPopulationVaccinatedV3 as
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,SUM(convert(int, vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location, dea.date) as VaccinationRollOver
--, (VaccinationRollOver/population)*100
from portfolio_project..CovidDeaths$ dea
join portfolio_project..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3
