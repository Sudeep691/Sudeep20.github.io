create database ecommerce_churn ;
use ecommerce_churn;
select  * from customers;
drop table eccomerce_churn;

select count(*) as total_customers
from customers;

select * from customers limit 10;
describe customers;

alter table customers
rename column  ï»¿CustomerID to customer_id;

alter table customers
rename column `CityTier` to city_tier;

#total and unique customers
select count(*) as total_customers,
count(distinct customer_id) as unique_customers
from customers;

#Duplicate detection
select customer_id,count(*) as duplicate_count
from customers
group by customer_id
having count(*)>1
order by duplicate_count desc;


#identifying missing values
select sum(case when tenure is null then 1 else 0 end )as missing_tenure,
sum(case when ordercount is null then  1 else 0 end) as missing_ordercount,
sum(case when daysincelastorder is null then  1 else 0 end) as missing_days
from customers;


#invalid values  in customers
SELECT
    Customer_id,
    Tenure,
    OrderCount,
    SatisfactionScore,
    Churn
FROM customers
WHERE Tenure < 0
   OR OrderCount < 0
   OR SatisfactionScore NOT BETWEEN 1 AND 5
   OR Churn NOT IN (0, 1)
ORDER BY Customer_id ASC;


#inconsistent categorycal values 
select  preferredpaymentmode,count(*)
from customers
group by preferredpaymentmode
order by count(*) desc;




SELECT
    Customer_id,
    PreferredPaymentMode,
    CASE
        WHEN PreferredPaymentMode IN ('CC', 'Credit Card')
            THEN 'Credit Card'

        WHEN PreferredPaymentMode IN ('COD', 'Cash on Delivery')
            THEN 'Cash on Delivery'

        WHEN PreferredPaymentMode = 'E wallet'
            THEN 'E-Wallet'

        ELSE PreferredPaymentMode
    END AS cleaned_payment_mode
FROM customers;


#cachbackamount greater than 2 times of average amount 

select customer_id,cashbackamount
from customers
where cashbackamount>(select 2*avg(cashbackamount)
from customers)
order by cashbackamount desc;

# customers who have at least two data quality issues among the following conditions:
WITH data_quality AS (
    SELECT
        Customer_id,
        Tenure,
        OrderCount,
        DaySinceLastOrder,
        SatisfactionScore,
        CashbackAmount,

        (
            CASE WHEN Tenure IS NULL
                 THEN 1 ELSE 0 END +

            CASE WHEN OrderCount IS NULL
                 THEN 1 ELSE 0 END +

            CASE WHEN DaySinceLastOrder IS NULL
                 THEN 1 ELSE 0 END +

            CASE WHEN SatisfactionScore NOT BETWEEN 1 AND 5
                 THEN 1 ELSE 0 END +

            CASE WHEN CashbackAmount < 0
                 THEN 1 ELSE 0 END
        ) AS issue_count

    FROM customers
)

SELECT
    Customer_iD,
    Tenure,
    OrderCount,
    DaySinceLastOrder,
    SatisfactionScore,
    CashbackAmount,
    issue_count
FROM data_quality
WHERE issue_count >= 2
ORDER BY issue_count DESC;


/* query to calculate:
1. total_customers — Total number of customers.
2. churned_customers — Number of customers where Churn = 1.
3. retained_customers — Number of customers where Churn = 0.*/

select count(customer_id) as total_customers,
sum(case when churn=1  then 1 else 0 end)as churned_customers,
sum(case when churn=0 then 1 else 0 end) as retained_customers
from customers;


#Customer Churn Rate and Retention Rate
select count(*) as total_customers,
sum(case when churn=1  then 1 else 0 end)as churned_customers,
round(sum(case when churn=1  then 1 else 0  end)*100/count(*),2) as churn_rate,
sum(case when churn=0 then 1 else 0 end) as retained_customers,
round(sum(case when churn=0 then 1 else 0 end)*100/count(*),2) as retention_rate
from customers;


# whether male or female customers have a higher churn rate.
select count(*) as total_customers,gender,
sum(case when churn=1  then 1 else 0 end)as churned_customers,
round(sum(case when churn=1  then 1 else 0  end)*100/count(*),2) as churn_rate,
sum(case when churn=0 then 1 else 0 end) as retained_customers,
round(sum(case when churn=0 then 1 else 0 end)*100/count(*),2) as retention_rate
from customers
group by gender
order by churn_rate desc;

# whether customers using different login devices have different churn rates.
select preferredlogindevice,count(*) as total_customers,
sum(case when churn=1  then 1 else 0 end)as churned_customers,
sum(case when churn=0 then 1 else 0 end) as retained_customers,
round(sum(case when churn=1  then 1 else 0  end)*100/count(*),2) as churn_rate,
round(sum(case when churn=0 then 1 else 0 end)*100/count(*),2) as retention_rate
from customers
group by preferredlogindevice
order by churn_rate desc;

# identify which city tier has the highest customer churn rate.
select city_tier,count(*) as total_customers,
sum(case when churn=1 then 1 else  0 end )as churned_customers,
round(sum(case when churn=1 then  1 else 0 end)*100/count(*),2)as churn_rate,
sum(case when churn=0 then 1 else 0 end) as retained_customers,
round(sum(case when churn=0 then 1 else 0 end)*100/count(*),2) as retention_rate
from customers
group by city_tier
order by churn_rate desc;

#newer customers are more likely to churn than long-term customers.
with tenure_segment as(
select churn,
case when tenure is null or tenure <0 then "unknown"
      when tenure between 0  and 6 
      then "new customers"
     when tenure between 7 and 12
     then "short-term customers"
     when tenure between 13 and 24
	 then "medium-term customers"
     else "Long-term customers" end as tenure_group
from customers )
select tenure_group ,count(*)total_customers,
sum(case when churn=1 then 1 else  0 end )as churned_customers,
round(sum(case when churn=1 then  1 else 0 end)*100/count(*),2)as churn_rate,
sum(case when churn=0 then 1 else 0 end) as retained_customers,
round(sum(case when churn=0 then 1 else 0 end)*100/count(*),2) as retention_rate
from tenure_segment
group by tenure_group
order by churn_rate desc;


# customers with lower satisfaction scores are more likely to churn.
select Satisfactionscore,count(*) as total_customers,
sum(case when churn=1 then 1 else  0 end )as churned_customers,
round(sum(case when churn=1 then  1 else 0 end)*100/count(*),2)as churn_rate,
sum(case when churn=0 then 1 else 0 end) as retained_customers,
round(sum(case when churn=0 then 1 else 0 end)*100/count(*),2) as retention_rate
from customers
where satisfactionscore between 1 and 5
group by Satisfactionscore
order by churn_rate desc;

#customers who have raised complaints are more likely to churn than customers who haven't complained.
select * from customers;
with complaint_analysis as  (
select churn,
        case when complain = 1  then "complained" 
        when complain=0 then "no complained"end as complaint_status
from customers) 
select complaint_status,count(*) as total_customers,
sum(case when churn=1 then 1 else  0 end )as churned_customers,
round(sum(case when churn=1 then  1 else 0 end)*100/count(*),2)as churn_rate,
sum(case when churn=0 then 1 else 0 end) as retained_customers,
round(sum(case when churn=0 then 1 else 0 end)*100/count(*),2) as retention_rate
from complaint_analysis
group by complaint_status
order by churn_rate desc;


# customers using different payment methods have different churn rates.
select * from customers;
with payment_segment as(
select churn,
case when PreferredPaymentMode in("cc","credit card") then "credit card"
      when PreferredPaymentMode in("cod","cash on delivery") then "cash on delivery"
      when PreferredPaymentMode ="debit card" then "debit card" 
      when PreferredPaymentMode ="upi" then "UPI"
      when PreferredPaymentMode="e wallet" then "E-wallet"
      else "others"
      end as payment_method
from customers)
select payment_method,count(*) as total_customers,
sum(case when churn=1 then 1 else  0 end )as churned_customers,
round(sum(case when churn=1 then  1 else 0 end)*100/count(*),2)as churn_rate,
sum(case when churn=0 then 1 else 0 end) as retained_customers,
round(sum(case when churn=0 then 1 else 0 end)*100/count(*),2) as retention_rate
from payment_segment
group by payment_method
order by churn_rate desc;


# classify customers based on how frequently they place orders and compare churn rates across those segments.
select * from   customers;
with customer_segment as(
select churn,
case when ordercount between 0 and 2 then "low Frequency'"
     when ordercount between 3 and 5 then "Medium Frequency"
     when ordercount >=6 then "High Frequency"
     else "unknown" end as order_segment
from customers)
select  order_segment,count(*) as total_customers,
sum(case when churn=1 then 1 else  0 end )as churned_customers,
round(sum(case when churn=1 then  1 else 0 end)*100/count(*),2)as churn_rate,
sum(case when churn=0 then 1 else 0 end) as retained_customers,
round(sum(case when churn=0 then 1 else 0 end)*100/count(*),2) as retention_rate
from customer_segment
group by order_segment
order by churn_rate desc;


#Customer Churn Risk Analysis
select * from customers;
with customer_risk as(
select churn,
case when  DaySinceLastOrder>30 and SatisfactionScore<=2 then "High Risk" 
     when  DaySinceLastOrder> 15 and SatisfactionScore<=3 then "medium Risk" 
     else "unknown" end as Risk_level
from customers)
select  risk_level,count(*) as total_customers,
sum(case when churn=1 then 1 else  0 end )as churned_customers,
round(sum(case when churn=1 then  1 else 0 end)*100/count(*),2)as churn_rate,
sum(case when churn=0 then 1 else 0 end) as retained_customers,
round(sum(case when churn=0 then 1 else 0 end)*100/count(*),2) as retention_rate
from customer_risk
group by risk_level
order by churn_rate desc;


#most active customers in each city tier.
# top customers based on the number of orders they have placed.

with  customer_rank as(
select customer_id,city_tier,ordercount,
dense_rank() over(partition by city_tier order by ordercount desc) as order_rank
from customers
)select customer_id,city_tier,ordercount,order_rank
from customer_rank
where order_rank<=3
order by order_rank;

# customers who place more orders than the average customer in their city tier.

with average_orders as(
select customer_id,city_tier,ordercount,
avg(ordercount) over(partition by city_tier) as avg_orders
from customers
where ordercount is not null and
ordercount>=0
)
select customer_id,city_tier,ordercount,avg_orders,
ordercount-avg_orders as order_difference
from average_orders
where ordercount>avg_orders
order by order_difference desc;


