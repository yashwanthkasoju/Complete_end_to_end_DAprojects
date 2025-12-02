create database walmart_analysis;
use walmart_analysis;
show tables;

select * from walmart;

select payment_method,count(*) from walmart group by payment_method;

#to know num of stores 
select count(DISTINCT branch ) from walmart; 

select max(quantity) from walmart;

#Diff payment methods and num of tranactions, num of qty sold
select payment_method,count(*) as num_of_transactions,sum(quantity) from walmart group by payment_method;

#identity highest-rated category in each branch, display branch and category, avg rating
SELECT *
FROM (
    SELECT 
        category,
        branch,
        AVG(rating) AS avg_rating,
        RANK() OVER (PARTITION BY branch ORDER BY AVG(rating) DESC) AS rnk
    FROM walmart
    GROUP BY branch, category
) AS t
WHERE rnk = 1;

#Identify busiest day for branch based on num of transaction
SELECT *
FROM (
    SELECT  
        branch,
        DATE_FORMAT(STR_TO_DATE(date, '%d/%m/%y'), '%W') AS format_date,
        COUNT(*) AS num_tran,
        RANK() OVER (
            PARTITION BY branch 
            ORDER BY COUNT(*) DESC
        ) AS rnk
    FROM walmart
    GROUP BY branch, format_date
) AS t
WHERE rnk = 1;


#Total quantity of items sold per payment method. list payment methods

select payment_method,
sum(quantity) as no_qty_sold
from walmart
group by payment_method;

#determine avg,min,max rating of category  for each city 

select city,category,min(rating) as min_rate,
	max(rating) as max_rate,
    avg(rating) as avg_rate
    from walmart
    group by category,city;
    
#calculate total profit for each category by considering total_profit
select category,sum(total) as total_rev,
 sum(total*profit_margin) as profit
 from walmart
group by category;

#determine most common payment method for each branch

WITH cte AS (
    SELECT 
        branch,
        payment_method,
        COUNT(*) AS total_trans,
        RANK() OVER (
            PARTITION BY branch 
            ORDER BY COUNT(*) DESC
        ) AS rnk
    FROM walmart
    GROUP BY branch, payment_method
)
SELECT *
FROM cte
WHERE rnk = 1;

#categorize sales into 3 groups and num of invoices from groups

SELECT
    category,
    CASE 
        WHEN HOUR(STR_TO_DATE(time, '%H:%i')) < 12 THEN 'MORNING'
        WHEN HOUR(STR_TO_DATE(time, '%H:%i')) BETWEEN 12 AND 17 THEN 'AFTERNOON'
        ELSE 'EVENING'
    END AS day_time,
    COUNT(*) AS total_tran
FROM walmart
GROUP BY category, day_time
order by category, day_time desc;

#Identify 5 branch with highest decrease ratio in revenue comparing to last year 2023 and 2022
WITH revenue_2022 AS (
    SELECT 
        branch,
        SUM(total) AS revenue
    FROM walmart
    WHERE YEAR(STR_TO_DATE(date, '%d/%m/%y')) = 2022
    GROUP BY branch
),
revenue_2023 AS (
    SELECT 
        branch,
        SUM(total) AS revenue
    FROM walmart
    WHERE YEAR(STR_TO_DATE(date, '%d/%m/%y')) = 2023
    GROUP BY branch
)
SELECT 
    ls.branch,
    ls.revenue AS last_year_revenue,
    cs.revenue AS current_year_revenue,
    ROUND((ls.revenue - cs.revenue) / ls.revenue * 100, 2) AS revenue_drop_percent
FROM revenue_2022 AS ls
JOIN revenue_2023 AS cs
    ON ls.branch = cs.branch
WHERE ls.revenue > cs.revenue
order by revenue_drop_percent DESC
limit 5;


   