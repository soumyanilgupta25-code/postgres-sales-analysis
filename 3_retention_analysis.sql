WITH last_p AS(	
	SELECT 
		customerkey,
		customer_name,
		orderdate,
		first_order_date,
		cohort_year,
		row_number() OVER(PARTITION BY customerkey ORDER BY orderdate DESC) AS rn
	FROM cohort_analysis 
), churned_customers AS(
	SELECT
		customerkey,
		customer_name,
		orderdate AS last_order_date,
		cohort_year,
		CASE
			WHEN ((SELECT max(orderdate) FROM sales) - INTERVAL '6 months') > orderdate THEN 'Churned'
			ELSE 'Active'
		END AS customer_status
	FROM last_p 
	WHERE 
		rn=1
		AND 
		first_order_date < ((SELECT max(orderdate) FROM sales) - INTERVAL '6 months')
)
SELECT 
	cohort_year,
	customer_status,
	COUNT(customerkey) AS num_customers,
	(ROUND(COUNT(customerkey)/SUM(COUNT(customerkey)) OVER(PARTITION BY cohort_year),2) *100) AS percent_status
FROM churned_customers 
GROUP BY
	cohort_year,
	customer_status



	
