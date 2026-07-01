SELECT 
	ca.cohort_year,
	SUM(ca.total_net_revenue) AS total_revenue,
	COUNT(DISTINCT ca.customerkey) AS number_customers,
	SUM(ca.total_net_revenue)/ COUNT(DISTINCT ca.customerkey) AS avg_cust_revenue
FROM
	cohort_analysis ca
WHERE 
	ca.orderdate = ca.first_order_date 
GROUP BY 
	ca.cohort_year