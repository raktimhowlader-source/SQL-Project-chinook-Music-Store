use chinook;

-- 1 Does any table have missing values or duplicates? If yes how would you handle it ?

SELECT
    table_name,
    column_name,
    null_count
FROM
    (
		-- Table: album
        SELECT 'album' AS table_name, 'name' AS column_name, COUNT(*) as null_count
        from album where title is NULL 
        union all
    
        -- Table: artist
        SELECT 'artist' AS table_name, 'name' AS column_name, COUNT(*) AS null_count FROM artist WHERE name IS NULL
        UNION ALL
        
        -- Table: customer
        SELECT 'customer', 'company', COUNT(*) FROM customer WHERE company IS NULL
        UNION ALL
        SELECT 'customer', 'address', COUNT(*) FROM customer WHERE address IS NULL
        UNION ALL
        SELECT 'customer', 'city', COUNT(*) FROM customer WHERE city IS NULL
        UNION ALL
        SELECT 'customer', 'state', COUNT(*) FROM customer WHERE state IS NULL
        UNION ALL
        SELECT 'customer', 'country', COUNT(*) FROM customer WHERE country IS NULL
        UNION ALL
        SELECT 'customer', 'postal_code', COUNT(*) FROM customer WHERE postal_code IS NULL
        UNION ALL
        SELECT 'customer', 'phone', COUNT(*) FROM customer WHERE phone IS NULL
        UNION ALL
        SELECT 'customer', 'fax', COUNT(*) FROM customer WHERE fax IS NULL
        UNION ALL
        SELECT 'customer', 'support_rep_id', COUNT(*) FROM customer WHERE support_rep_id IS NULL
        UNION ALL
        
        -- Table: employee
        SELECT 'employee', 'title', COUNT(*) FROM employee WHERE title IS NULL
        UNION ALL
        SELECT 'employee', 'reports_to', COUNT(*) FROM employee WHERE reports_to IS NULL
        UNION ALL
        SELECT 'employee', 'birthdate', COUNT(*) FROM employee WHERE birthdate IS NULL
        UNION ALL
        SELECT 'employee', 'hire_date', COUNT(*) FROM employee WHERE hire_date IS NULL
        UNION ALL
        SELECT 'employee', 'address', COUNT(*) FROM employee WHERE address IS NULL
        UNION ALL
        SELECT 'employee', 'city', COUNT(*) FROM employee WHERE city IS NULL
        UNION ALL
        SELECT 'employee', 'state', COUNT(*) FROM employee WHERE state IS NULL
        UNION ALL
        SELECT 'employee', 'country', COUNT(*) FROM employee WHERE country IS NULL
        UNION ALL
        SELECT 'employee', 'postal_code', COUNT(*) FROM employee WHERE postal_code IS NULL
        UNION ALL
        SELECT 'employee', 'phone', COUNT(*) FROM employee WHERE phone IS NULL
        UNION ALL
        SELECT 'employee', 'fax', COUNT(*) FROM employee WHERE fax IS NULL
        UNION ALL
        SELECT 'employee', 'email', COUNT(*) FROM employee WHERE email IS NULL
        UNION ALL
        
        -- Table: genre
        SELECT 'genre', 'name', COUNT(*) FROM genre WHERE name IS NULL
        UNION ALL
        
        -- Table: invoice
        SELECT 'invoice', 'billing_address', COUNT(*) FROM invoice WHERE billing_address IS NULL
        UNION ALL
        SELECT 'invoice', 'billing_city', COUNT(*) FROM invoice WHERE billing_city IS NULL
        UNION ALL
        SELECT 'invoice', 'billing_state', COUNT(*) FROM invoice WHERE billing_state IS NULL
        UNION ALL
        SELECT 'invoice', 'billing_country', COUNT(*) FROM invoice WHERE billing_country IS NULL
        UNION ALL
        SELECT 'invoice', 'billing_postal_code', COUNT(*) FROM invoice WHERE billing_postal_code IS NULL
        UNION ALL
        
        -- Table: media_type
        SELECT 'media_type', 'name', COUNT(*) FROM media_type WHERE name IS NULL
        UNION ALL
        
        -- Table: playlist
        SELECT 'playlist', 'name', COUNT(*) FROM playlist WHERE name IS NULL
        UNION ALL
        
        -- Table: track
        SELECT 'track', 'album_id', COUNT(*) FROM track WHERE album_id IS NULL
        UNION ALL
        SELECT 'track', 'genre_id', COUNT(*) FROM track WHERE genre_id IS NULL
        UNION ALL
        SELECT 'track', 'composer', COUNT(*) FROM track WHERE composer IS NULL
        UNION ALL
        SELECT 'track', 'bytes', COUNT(*) FROM track WHERE bytes IS NULL
    ) AS null_counts_by_column
WHERE
    null_count > 0
ORDER BY
    table_name, null_count DESC;
    
-- 2. Find the top-selling tracks and top artist in the USA and identify their most famous genres.

with t as (
	select
		t.name,
		t.album_id,
		t.genre_id,
		(il.unit_price * il.quantity) as total
	from
		track t join invoice_line il
		on t.track_id = il.track_id
		join invoice i
		on il.invoice_id = i.invoice_id
	where
		i.billing_country = "USA"
)

select
	name,
	album_id,
	genre_id,
	sum(total) as total
from
	t
group by
	name,
	album_id,
	genre_id
order by
	total desc;

-- top-selling tracks was 'War Pigs'

with t as (
	select
		t.name,
		t.album_id,
		t.genre_id,
		(il.unit_price * il.quantity) as total
	from
		track t join invoice_line il
		on t.track_id = il.track_id
		join invoice i
		on il.invoice_id = i.invoice_id
	where
		i.billing_country = "USA"
),

t1 as (
	select
		name,
		album_id,
		genre_id,
		sum(total) as total
	from
		t
	group by
	name,
		album_id,
		genre_id
	order by
		total desc
)

select
	*
from
	t1 join album a
	on t1.album_id = a.album_id
	join artist a1
	on a.artist_id = a1.artist_id;

-- top artist 'Cake'

with t as (
	select
		t.name,
		t.album_id,
		t.genre_id,
		(il.unit_price * il.quantity) as total
	from
		track t join invoice_line il
		on t.track_id = il.track_id
		join invoice i
		on il.invoice_id = i.invoice_id
	where
		i.billing_country = "USA"
),

t1 as (
	select
		name,
		album_id,
		genre_id,
		sum(total) as total
	from
		t
	group by
		name,
		album_id,
		genre_id
	order by
		total desc
)

select
	g.name,
	sum(t1.total) as total
from
	t1 join genre g
	on t1.genre_id = g.genre_id
group by
	g.name
order by
	total desc
limit 10;

-- most famous genres 'Rock'

-- 3. What is the customer demographic breakdown (age, gender, location) of Chinook's customer base?

select
	country,
    state,
    count(*) as customer_count,
    (count(*) * 100) / (select count(*) from customer) as percentage
from
    customer
group by
	country,
    state
order by
	country,
	customer_count desc;
    
-- 4. Calculate the total revenue and number of invoices for each country, state, and city

select
	billing_country as country,
	billing_state as state,
	billing_city as city,
    count(*) as invoic_count,
	sum(total) as total_revenue
from
	invoice
group by
	country,
	state,
	city
order by
	total_revenue desc,
	country asc;

-- 5. Find the top 5 customers by total revenue in each country

with t as (
	select
	customer_id,
	billing_country,
	sum(total) as total
	from
	invoice
	group by
	customer_id,
	billing_country
	order by
	customer_id asc
),

t1 as (
	select
	customer_id,
	billing_country as country,
	total,
	row_number() over(partition by billing_country order by total desc) as rnk
	from
	t
)

select
	t1.customer_id,
	concat(c.first_name, " ", c.last_name) as name,
	t1.country,
	t1.total,
    rnk
from
	t1 join customer c
	on t1.customer_id = c.customer_id
where
	rnk <= 5
order by
	t1.country;

-- 6. Identify the top-selling track for each customer

WITH t AS (
    SELECT 
        c.customer_id,
        concat(c.first_name," ", c.last_name) as customer_name,
        t.track_id,
        t.name as track_name,
        ar.name as artist_name,
        g.name as genre,
        COUNT(il.invoice_line_id) as times_purchased,
        SUM(il.quantity) as total_units,
        ROUND(SUM(il.quantity * il.unit_price), 2) as total_spent,
        ROW_NUMBER() OVER (PARTITION BY c.customer_id ORDER BY SUM(il.quantity*il.unit_price) DESC, COUNT(il.invoice_line_id) DESC) as track_rank
    FROM 
		customer c JOIN invoice i 
		ON c.customer_id = i.customer_id
		JOIN invoice_line il 
		ON i.invoice_id = il.invoice_id
		JOIN track t 
		ON il.track_id = t.track_id
		JOIN album al 
		ON t.album_id = al.album_id
		JOIN artist ar 
		ON al.artist_id = ar.artist_id
		JOIN genre g 
		ON t.genre_id = g.genre_id
    GROUP BY
		c.customer_id,
        c.first_name,
        c.last_name,
		t.track_id,
        t.name,
        ar.name,
        g.name
)
SELECT 
	customer_id,
    customer_name,
    track_name,
    artist_name,
    genre,
    times_purchased,
    total_units,
    total_spent
FROM 
	t
WHERE 
	track_rank = 1
ORDER BY 
	customer_name;

-- 7. Are there any patterns or trends in customer purchasing behavior (e.g., frequency of purchases, preferred payment methods, average order value)?

WITH customer_purchase_patterns AS (
    SELECT 
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) as customer_name,
        c.country,
        -- Purchase metrics
        COUNT(i.invoice_id) as total_orders,
        ROUND(SUM(i.total), 2) as total_spent,
        ROUND(AVG(i.total), 2) as avg_order_value,
        -- Time-based metrics
        DATEDIFF(MAX(i.invoice_date), MIN(i.invoice_date)) as customer_tenure_days,
        -- Recency
        DATEDIFF(CURRENT_DATE(), MAX(i.invoice_date)) as days_since_last_purchase
    FROM
		customer c JOIN invoice i
        ON c.customer_id = i.customer_id
    GROUP BY
		c.customer_id,
        c.first_name,
        c.last_name,
        c.country
)
SELECT 
    customer_name,
    country,
    total_orders,
    total_spent,
    avg_order_value,
    customer_tenure_days,
    days_since_last_purchase
FROM 
	customer_purchase_patterns
ORDER BY
	total_spent DESC;

 -- Geographic Purchase Behavior Patterns
SELECT 
    billing_country as country,
    COUNT(invoice_id) as total_orders,
    ROUND(SUM(total), 2) as total_revenue,
    ROUND(AVG(total), 2) as avg_order_value,
    ROUND(MAX(total), 2) as max_order_value,
    ROUND(MIN(total), 2) as min_order_value,
    COUNT(DISTINCT customer_id) as unique_customers,
    ROUND(COUNT(invoice_id) * 1.0 / COUNT(DISTINCT customer_id), 2) as orders_per_customer,
    ROUND(SUM(total) / COUNT(DISTINCT customer_id), 2) as revenue_per_customer
FROM 
	invoice
GROUP BY
	billing_country
ORDER BY
	total_revenue DESC;

-- 8. What is the customer churn rate?

with t as (
	select
		max(date(invoice_date)) as max_date
	from
		invoice
),

t1 as (
	select
		c.customer_id,
		case
			when max(date(i.invoice_date)) >= date_sub((select max_date from t), interval 180 day) then "Active"
			else "In_active" end as status
	from
		customer c left join invoice i
		on c.customer_id = i.customer_id
	group by
		c.customer_id
)

select
	count(*) as total_customer,
	sum(case when status = "Active" then 1 else 0 end) as active_customer,
	sum(case when status = "In_active" then 1 else 0 end) as in_active_customer,
	round((sum(case when status = "In_active" then 1 else 0 end) * 100) / count(*),2) as churn_percentage
from
	t1;

-- 9. Calculate the percentage of total sales contributed by each genre in the USA and identify the best-selling genres and artists.

with t as (
	select
		t.genre_id,
		t.album_id,
		sum(il.unit_price * il.quantity) as total
	from
		invoice i join invoice_line il
		on i.invoice_id = il.invoice_id
		join track t
		on il.track_id = t.track_id
	where
		billing_country = "USA"
	group by
		t.genre_id,
		t.album_id
	order by
		total desc
)

select
	t.genre_id,
	g.name,
	sum(t.total) as total
from
	t join genre g
	on t.genre_id = g.genre_id
group by
	t.genre_id,
	g.name
order by
	total desc;

-- best-selling genres 'Rock', '555.39'

with t as (
	select
		t.genre_id,
		t.album_id,
		sum(il.unit_price * il.quantity) as total
	from
		invoice i join invoice_line il
		on i.invoice_id = il.invoice_id
		join track t
		on il.track_id = t.track_id
	where
		billing_country = "USA"
	group by
		t.genre_id,
		t.album_id
	order by
		total desc
)

select
	a.artist_id,
	a1.name,
	sum(t.total) as total
from
	t join album a
	on t.album_id = a.album_id
	join artist a1
	on a.artist_id = a1.artist_id
where
	genre_id = 1
group by
	a.artist_id,
	a1.name
order by
	total desc;

-- bast artist '152', 'Van Halen', '42.57'

-- 10. Find customers who have purchased tracks from at least 3 different genres

with t as (
	select
		i.customer_id,
		count(distinct t.genre_id) as genre_count
	from
		invoice i left join invoice_line i1
		on i.invoice_id = i1.invoice_id
		left join track t
		on i1.track_id = t.track_id
		left join customer c
		on i.customer_id = c.customer_id
	group by
		i.customer_id
	having
		genre_count >= 3
)

select
	t.customer_id,
	concat(c.first_name," ",c.last_name) as name,
	t.genre_count
from
	t join customer c
	on t.customer_id = c.customer_id
order by
	genre_count desc;

-- 11. Rank genres based on their sales performance in the USA

with t as (
	select
		t.genre_id,
		t.album_id,
		sum(il.unit_price * il.quantity) as total
	from
		invoice i join invoice_line il
		on i.invoice_id = il.invoice_id
		join track t
		on il.track_id = t.track_id
	where
		billing_country = "USA"
	group by
		t.genre_id,
		t.album_id
	order by
		total desc
),

t1 as (
	select
		g.name,
		sum(t.total) as total
	from
		t join genre g
		on t.genre_id = g.genre_id
	group by
		g.name
	order by
		total desc
	)

select
	row_number() over(order by total desc) as rnk,
	name
from
	t1
order by
	rnk asc,
	name asc;

-- 12. Identify customers who have not made a purchase in the last 3 months

with not_in as (
	SELECT 
		c.customer_id
	FROM
		customer c join invoice i 
		on c.customer_id = i.customer_id
	group by
		c.customer_id
	having
		max(invoice_date)>=(select date_sub(max(invoice_date),interval 3 month) from invoice)
),

t as (SELECT 
	customer_id,
	CONCAT(first_name," ",last_name) full_name
FROM
	customer
WHERE
	customer_id not in(select * from not_in)
)

select
t.customer_id,
t.full_name,
max(date(invoice_date)) as last_date
from
t join invoice i
on t.customer_id = i.customer_id
group by
t.customer_id,
t.full_name
order by
t.customer_id;

-- Subjective Questions

-- 1. Recommend the three albums from the new record label that should be prioritised for advertising and promotion in the USA based on genre sales analysis.

with top_genre as(
	SELECT 
		g.genre_id,
		g.name AS genre_name,
		SUM(il.quantity) AS tracks_sold
	FROM 
		invoice i JOIN invoice_line il ON i.invoice_id = il.invoice_id
		JOIN track t 
		ON il.track_id = t.track_id
		JOIN genre g 
		ON t.genre_id = g.genre_id
	WHERE 
		i.billing_country = 'USA'
	GROUP BY 
		g.genre_id
	ORDER BY 
		tracks_sold DESC 
	limit 3
)

-- Finding Top latest albums in top genres 

select 
	al.title album_title,
	g.name Genre,
	ar.name artist_name,
	sum(il.quantity) quantity_sold
from 
	album al join track t 
	on al.album_id =t.album_id
	join genre g 
	on g.genre_id=t.genre_id
	join artist ar 
	on al.artist_id=ar.artist_id
	join invoice_line il 
	on il.track_id=t.track_id
where 
	g.genre_id in (select genre_id from top_genre) and al.album_id>=(select max(al.album_id)-100 from album)
group by 
	g.name,
	al.title,
	ar.name
order by 
	quantity_sold desc
limit 3;

-- 2. Determine the top-selling genres in countries other than the USA and identify any commonalities or differences.

SELECT 
    g.name AS genre_name,
    SUM(il.quantity) AS tracks_sold,
    ROUND(SUM(il.quantity * il.unit_price), 2) AS revenue,
    rank() over(order by sum(il.quantity* il.unit_price) desc) genre_rank
FROM invoice i
	JOIN invoice_line il ON i.invoice_id = il.invoice_id
	JOIN track t ON il.track_id = t.track_id
	JOIN genre g ON t.genre_id = g.genre_id
WHERE
	i.billing_country = 'USA'
GROUP BY
	g.genre_id
ORDER BY
	tracks_sold DESC;

-- GENRE performance other than USA

SELECT 
    g.name AS genre_name,
    SUM(il.quantity) AS tracks_sold,
    ROUND(SUM(il.quantity * il.unit_price), 2) AS revenue,
    rank() over(order by sum(il.quantity* il.unit_price) desc) genre_rank
FROM
	invoice i JOIN invoice_line il ON i.invoice_id = il.invoice_id
	JOIN track t ON il.track_id = t.track_id
	JOIN genre g ON t.genre_id = g.genre_id
WHERE
	i.billing_country != 'USA'
GROUP BY 
	g.genre_id
ORDER BY 
	tracks_sold DESC;

-- 3. Customer Purchasing Behavior Analysis: How do the purchasing habits (frequency, basket size, spending amount) of long-term customers differ from those of new customers? 
-- What insights can these patterns provide about customer loyalty and retention strategies?

SELECT
    CASE 
        WHEN YEAR(i.invoice_date) IN (2017, 2018) THEN 'Long-Term'
        ELSE 'New'
    END AS customer_segment,
    COUNT(DISTINCT i.customer_id) AS customer_count,
    COUNT(DISTINCT i.invoice_id) AS total_orders,
    SUM(i.total) AS total_spent,
    ROUND(AVG(i.total), 2) AS avg_spent_value
FROM
    invoice i
    JOIN customer c ON i.customer_id = c.customer_id
GROUP BY
    customer_segment
ORDER BY
    total_spent DESC;

-- 4. Product Affinity Analysis: Which music genres, artists, or albums are frequently purchased together by customers?
-- How can this information guide product recommendations and cross-selling initiatives?

with affinity_cte as(
	select
		i.invoice_id,
		g.name genre_name, 
		a1.name artist_name,
		a.title
	from 
		invoice i join invoice_line il 
		on i.invoice_id = il.invoice_id
		join track t 
		on il.track_id = t.track_id
		join genre g 
		on t.genre_id = g.genre_id
		join album a 
		on t.album_id = a.album_id
		join artist a1 
		on a.artist_id = a1.artist_id
) 

select
	ac.genre_name genre_1,
	ac1.genre_name genre_2, 
	count(*) as number_of_purchases
from
	affinity_cte ac join affinity_cte ac1 
	on ac.invoice_id = ac1.invoice_id and ac.genre_name<ac1.genre_name
group by 
	ac.genre_name,
	ac1.genre_name
order by 
	number_of_purchases desc
	limit 5;

with affinity_cte as(
	select
		i.invoice_id,
		g.name as genre_name,
		a1.name as artist_name,a.title as album_name
	from 
		invoice i join invoice_line il
		on i.invoice_id = il.invoice_id
		join track t 
		on il.track_id = t.track_id
		join genre g 
		on t.genre_id = g.genre_id
		join album a 
		on t.album_id = a.album_id
		join artist a1 on a.artist_id = a1.artist_id
) 
select
	ac1.album_name as album_1,
	ac2.album_name as album_2,
	count(*) as number_of_purchases
from
	affinity_cte ac1 join affinity_cte ac2
	on ac1.invoice_id = ac2.invoice_id and ac1.album_name<>ac2.album_name
group by
	ac1.album_name,
	ac2.album_name
order by
	number_of_purchases desc
limit 5;

with affinity_cte as(
	select
		i.invoice_id,
		g.name as genre_name,
		a1.name as artist_name,
		a.title
    from
		invoice i join invoice_line il 
		on i.invoice_id = il.invoice_id
		join track t 
		on il.track_id = t.track_id
		join genre g 
		on t.genre_id = g.genre_id
		join album a 
		on t.album_id = a.album_id
		join artist a1 
		on a.artist_id = a1.artist_id
) 
select
	ac1.artist_name as artist_1,
	ac2.artist_name as artist_2,
	count(*) as number_of_purchases
from
	affinity_cte ac1 join affinity_cte ac2
	on ac1.invoice_id = ac2.invoice_id and ac1.artist_name<ac2.artist_name
group by
	ac1.artist_name,
	ac2.artist_name
order by
	number_of_purchases desc
limit 5;

-- 5. Regional Market Analysis: Do customer purchasing behaviors and churn rates vary across different geographic regions or store 
-- locations? How might these correlate with local demographic or economic factors?

WITH latest_date AS (
    SELECT 
		MAX(invoice_date) AS max_date 
    FROM 
		invoice
),

customer_detailed_metrics AS (
    SELECT 
        c.customer_id,
        c.country,
        COUNT(i.invoice_id) AS total_orders,
        SUM(i.total) AS total_revenue,
        MAX(i.invoice_date) AS last_purchase_date,
        MIN(i.invoice_date) AS first_purchase_date,
        DATEDIFF(MAX(i.invoice_date), MIN(i.invoice_date)) AS customer_tenure_days,
        CASE 
            WHEN DATEDIFF((SELECT max_date FROM latest_date), MAX(i.invoice_date)) <= 180 THEN 'Active'
            ELSE 'Churned'
			END AS status
    FROM
		customer c join invoice i
        ON c.customer_id = i.customer_id
    GROUP BY
		c.customer_id,
		c.country
),

country_analysis AS (
    SELECT 
        country,
        COUNT(customer_id) AS total_customers,
        SUM(CASE WHEN status = 'Active' THEN 1 ELSE 0 END) AS active_users,
        SUM(CASE WHEN status = 'Churned' THEN 1 ELSE 0 END) AS churned_users,
        SUM(total_orders) AS total_orders,
        ROUND(AVG(total_orders), 1) AS avg_orders_per_customer,
        ROUND(SUM(total_revenue), 2) AS total_revenue,
        ROUND(SUM(total_revenue) / COUNT(customer_id), 2) AS avg_customer_value,
        ROUND(SUM(total_revenue) / SUM(total_orders), 2) AS avg_order_value,
        ROUND(AVG(customer_tenure_days), 0) AS avg_customer_tenure_days,
        ROUND(SUM(CASE WHEN status = 'Churned' THEN 1 ELSE 0 END) * 100.0 / COUNT(customer_id), 2) AS churn_rate_percentage
    FROM
		customer_detailed_metrics
    GROUP BY
		country
)
SELECT 
    country,
    total_customers,
    active_users,
    churned_users,
    churn_rate_percentage,
    total_orders,
    avg_orders_per_customer,
    total_revenue,
    avg_customer_value,
    avg_order_value,
    concat(avg_customer_tenure_days,"  days") AS avg_tenure
FROM 
	country_analysis
ORDER BY 
	total_revenue DESC;
    
-- 6.  Customer Risk Profiling: Based on customer profiles (age, gender, location, purchase history), which customer segments are more 
-- likely to churn or pose a higher risk of reduced spending? What factors contribute to this risk? 
    
WITH customer_spend AS (
    SELECT 
        c.customer_id,
        c.first_name,
        c.country,
        COALESCE(SUM(i.total), 0) AS total_spent
    FROM
		customer c LEFT JOIN invoice i
		ON c.customer_id = i.customer_id
    GROUP BY 
        c.customer_id,
        c.first_name,
        c.country
),

customer_risk AS (
    SELECT
        customer_id,
        first_name,
        country,
        total_spent,
        CASE 
			WHEN total_spent < AVG(total_spent) OVER (PARTITION BY country) THEN 'High Risk to Churn'
            ELSE 'Low Risk to Churn' END AS churn_risk_segment
    FROM
		customer_spend
)

SELECT 
    country,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn_risk_segment = 'High Risk to Churn' THEN 1 ELSE 0 END) AS high_risk_count,
    SUM(CASE WHEN churn_risk_segment = 'Low Risk to Churn' THEN 1 ELSE 0 END) AS low_risk_count,
    ROUND(SUM(CASE WHEN churn_risk_segment = 'High Risk to Churn' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS high_risk_percentage
FROM
	customer_risk
GROUP BY 
	country
ORDER BY
	high_risk_percentage DESC,
	high_risk_count DESC;
    
-- 7. Customer Lifetime Value Modeling: How can you leverage customer data (tenure, purchase history, engagement) to predict 
-- the lifetime value of different customer segments? This could inform targeted marketing and loyalty program strategies. Can you 
-- observe any common characteristics or purchase patterns among customers who have stopped purchasing? 

WITH latest_date AS (
    SELECT 
		MAX(invoice_date) as max_date 
    FROM 
		invoice
),
customer_analysis AS (
    SELECT 
        c.customer_id,
        c.first_name,
        -- Calculate customer metrics
        COUNT(i.invoice_id) as total_invoices,
        SUM(i.total) as lifetime_value,
        AVG(i.total) as avg_invoice_value,
        MIN(i.invoice_date) as first_purchase_date,
        MAX(i.invoice_date) as last_purchase_date,
        DATEDIFF(MAX(i.invoice_date), MIN(i.invoice_date)) as tenure_days,
        -- Days since last purchase from latest date
        DATEDIFF((SELECT max_date FROM latest_date), MAX(i.invoice_date)) as days_since_last_purchase,
        -- Purchase frequency metrics
        COUNT(i.invoice_id) / NULLIF(DATEDIFF(MAX(i.invoice_date), MIN(i.invoice_date)) / 30.0, 0) as invoices_per_month,
        -- Engagement metrics
        COUNT(il.track_id) as total_tracks_purchased,
        COUNT(DISTINCT il.track_id) as unique_tracks_purchased,
        COUNT(DISTINCT t.genre_id) as genres_purchased,
        COUNT(DISTINCT t.album_id) as albums_purchased,
        COUNT(DISTINCT a.artist_id) as artists_followed,
        CASE 
            WHEN DATEDIFF((SELECT max_date FROM latest_date), MAX(i.invoice_date)) > 90 THEN 'Churned' ELSE 'Active' END as churn_status
    FROM 
		customer c JOIN invoice i 
		ON c.customer_id = i.customer_id
		JOIN invoice_line il 
		ON i.invoice_id = il.invoice_id
		JOIN track t 
		ON il.track_id = t.track_id
		JOIN album a 
		ON t.album_id = a.album_id
    GROUP BY 
		c.customer_id,
		c.first_name
)

-- select round(avg(case when churn_status="Active" then lifetime_value else null end),2)as Active_lifetime_value,
-- round(avg(case when churn_status<>"Active" then lifetime_value else null end),2)as Churned_lifetime_value
--  from customer_analysis;
-- Show detailed customer breakdown
SELECT 
    customer_id,
    first_name,
    churn_status,
    total_invoices,
    ROUND(lifetime_value, 2) as lifetime_value,
    ROUND(avg_invoice_value, 2) as avg_invoice_value,
    tenure_days,
    days_since_last_purchase,
    ROUND(invoices_per_month, 2) as invoices_per_month,
    total_tracks_purchased,
    unique_tracks_purchased,
    genres_purchased,
    albums_purchased,
    artists_followed
FROM
	customer_analysis
ORDER BY 
	churn_status,
    lifetime_value DESC;

-- How can you alter the "Albums" table to add a new column named "ReleaseYear" of type INTEGER to store the release year of each album? 

desc album;

ALTER TABLE album
ADD ReleaseYear INT NOT NULL;

-- 11. Chinook is interested in understanding the purchasing behavior of customers based on their geographical location. They want to 
-- know the average total amount spent by customers from each country, along with the number of customers and the average 
-- number of tracks purchased per customer. Write an SQL query to provide this information.

SELECT 
    c.country,
    COUNT(DISTINCT c.customer_id) as number_of_customers,
    ROUND(AVG(customer_totals.total_spent), 2) as avg_amount_spent,
    ROUND(AVG(customer_totals.tracks_purchased), 2) as avg_tracks_per_customer
FROM
	customer c JOIN (
		SELECT 
			i.customer_id,
			SUM(i.total) as total_spent,
			COUNT(il.track_id) as tracks_purchased
		FROM 
		invoice i JOIN invoice_line il 
		ON i.invoice_id = il.invoice_id
		GROUP BY 
			i.customer_id
	) customer_totals ON c.customer_id = customer_totals.customer_id
GROUP BY 
	c.country
ORDER BY 
	avg_amount_spent DESC;

SELECT 
    c.country,
    COUNT(DISTINCT c.customer_id) as total_customers,
    COUNT(i.invoice_id) as total_invoices,
    SUM(i.total) as total_revenue,
    ROUND(SUM(i.total) / COUNT(DISTINCT c.customer_id), 2) as revenue_per_customer,
    ROUND(AVG(i.total), 2) as avg_invoice_value
FROM 
	customer c LEFT JOIN invoice i 
	ON c.customer_id = i.customer_id
GROUP BY 
	c.country
ORDER BY 
	total_revenue DESC;




















