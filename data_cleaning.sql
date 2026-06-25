USE project1;

select * 
from layoffs;

-- 1- Remove duplicates
-- 2- Standardize the data (correcting spelling )
-- 3- Null values or blanks values
-- 4- Remove any columns

create table layoffs_staging 
like layoffs;

insert layoffs_staging
select * 
from layoffs;

-- removing duplicates

select * ,
row_number() over(partition by company, industry, total_laid_off, `date`) as row_num
from layoffs_staging;

SET SQL_SAFE_UPDATES = 0;
with duplicate_cte as
(
select *, 
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, `date`
, country, funds_raised_millions, stage) as row_num
from layoffs_staging
)
delete 
from duplicate_cte
where row_num>1;


DROP TABLE IF EXISTS layoffs_staging2;

CREATE TABLE layoffs_staging2
LIKE layoffs_staging;

ALTER TABLE layoffs_staging2
ADD COLUMN row_num INT;

INSERT INTO layoffs_staging2
SELECT *,
       ROW_NUMBER() OVER (
           PARTITION BY company,
                        location,
                        industry,
                        total_laid_off,
                        percentage_laid_off,
                        `date`,
                        stage,
                        country,
                        funds_raised_millions
       ) AS row_num
FROM layoffs_staging;

DELETE
FROM layoffs_staging2
WHERE row_num > 1;

select * 
from layoffs_staging2;

-- Standardize data 
select company, trim(company)
from layoffs_staging2;

update layoffs_staging2
set company = trim(company);

select *  
from layoffs_staging2
where industry like 'Crypto%';

update layoffs_staging2
set industry = 'Crypto'
where industry like 'Crypto%';

select distinct country
from layoffs_staging2
order by 1;

select * 
from layoffs_staging2
where country like 'United states%'
order by 1;

select distinct country, trim(trailing '.' from country)
from layoffs_staging2
order by 1;

update layoffs_staging2
set country = trim(trailing '.' from country)
where country like 'United States%';

select `date`, 
str_to_date(`date`, '%m/%d/%y')
from layoffs_staging2;

select * from layoffs_staging2;

-- handling null and blank 

UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

-- Delete Unnecessary Rows

delete
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

