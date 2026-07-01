WITH customer_tb AS (
	SELECT
		c.customerkey,
		c.customer_name,
		SUM(c.total_net_revenue) AS total_customer_ltv
	FROM cohort_analysis c
	GROUP BY 	
		c.customerkey,
		c.customer_name
), customer_seg AS(
	SELECT 
		PERCENTILE_CONT(0.25) WITHIN GROUP(ORDER BY total_customer_ltv) AS ltv_low,
		PERCENTILE_CONT(0.75) WITHIN GROUP(ORDER BY total_customer_ltv) AS ltv_high
	FROM 
		customer_tb
), segment_vls AS (
	SELECT
		ct.*,
		CASE
			WHEN ct.total_customer_ltv < cs.ltv_low THEN '1- LOW VALUE'
			WHEN ct.total_customer_ltv > cs.ltv_high THEN '3- HIGH VALUE'
			ELSE '2- MEDIUM VALUE'
			END AS customer_segment
	FROM 
		customer_tb ct,
		customer_seg cs
)
SELECT 
	customer_segment,
	SUM(total_customer_ltv ) AS total_ltv,
	COUNT(customerkey ) AS num_customers,
	SUM(total_customer_ltv )/COUNT(customerkey ) AS avg_ltv
FROM segment_vls 
GROUP BY 
	customer_segment 