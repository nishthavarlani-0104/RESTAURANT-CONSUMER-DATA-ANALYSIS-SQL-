/*SQL PROJECT
BATCH - 458
TOPIC - RESTAURANT AND CONSUMER DATA PROJECT!
*/

CREATE DATABASE MY_PROJECT;
USE MY_PROJECT;
select*from consumer_preferences;
select * from consumers;
select*from ratings;
select*from restaurant_cuisines;
select*from restaurants;
show tables;

-- no of records
select count(*) as consumer_pref_records from consumer_preferences;
select count(*) as consumers_records from consumers;
select count(*) as ratings_records from ratings;
select count(*) as res_cuisines_records from restaurant_cuisines;
select count(*) as res_records from restaurants;


-- some modifications--
alter table consumer_preferences
change ï»¿Consumer_ID Consumer_ID text;

alter table consumer_preferences
modify column Consumer_ID varchar(50);

alter table consumers
change ï»¿Consumer_ID Consumer_ID text;

alter table consumers
modify column Consumer_ID varchar(50);

alter table ratings
change ï»¿Consumer_ID Consumer_ID text;

alter table ratings
modify column Consumer_ID varchar(50);

alter table restaurant_cuisines
change ï»¿Restaurant_ID Restaurant_ID int;

alter table restaurants
change ï»¿Restaurant_ID Restaurant_ID int;

alter table restaurants
add primary key (Restaurant_ID);

alter table consumers 
add primary key (Consumer_id);

alter table consumer_preferences
add constraint fk_consumer_id
foreign key (consumer_id) references consumers (consumer_id);

alter table ratings
add constraint fk_rtconsumer_id
foreign key (consumer_id) references consumers (consumer_id);

alter table ratings
add constraint fk_restaurant_id
foreign key (restaurant_id) references restaurants (restaurant_id);

alter table restaurant_cuisines
add constraint fk_rcrestaurant_id
foreign key (restaurant_id) references restaurants (restaurant_id);


/*OBJECTIVES*/

//-- USING THE WHERE CLAUSE TO FILTER DATA BASED ON SPECIFIC CRITERIA

-- 1 List all details of consumers who live in the city of 'Cuernavaca'.
 
 select * from consumers
 where city = 'Cuernavaca';

 -- 2 Find the Consumer_ID, Age, and Occupation of all consumers who are 'Students' AND are 'Smokers'.

select consumer_id,age,occupation from consumers
where smoker ='yes' and occupation= 'student';

-- 3 List the Name, City, Alcohol_Service, and Price of all restaurants that serve 'Wine & Beer' and have a 'Medium' price level.

select Name, city,alcohol_service from restaurants
where alcohol_service='Wine & Beer' and Price='Medium';

-- 4 Find the names and cities of all restaurants that are part of a 'Franchise'.

select name, city from restaurants
where Franchise ='yes';
 
 -- 5 Show the Consumer_ID, Restaurant_ID, and Overall_Rating for all ratings where the Overall_Rating was 'Highly Satisfactory'
 -- (which corresponds to a value of 2, according to the data dictionary).

select Consumer_ID,Restaurant_ID,
Overall_Rating 
from ratings
where Overall_Rating=2;


// -- JOINs with Subqueries
-- 1 List the names and cities of all restaurants that have an Overall_Rating of 2 (Highly Satisfactory) from at least one consumer.

select distinct r.name, r.city,s.restaurant_id from restaurants r inner join ratings s on r.restaurant_id=s.restaurant_id
where overall_rating=2;

select name,city from restaurants
where restaurant_id in (select restaurant_id from ratings
where overall_rating=2 ) ;

-- 2 Find the Consumer_ID and Age of consumers who have rated restaurants located in 'San Luis Potosi'.

select distinct c.Consumer_ID, c.Age from consumers c 
inner join ratings r on c.consumer_id =r.consumer_id
inner join restaurants res on r.restaurant_id=res.restaurant_id 
where res.city = 'San Luis Potosi';

-- 3 List the names of restaurants that serve 'Mexican' cuisine and have been rated by consumer 'U1001'.

select res.name from restaurants res 
inner join restaurant_cuisines r on r.restaurant_id=res.restaurant_id
inner join ratings rt on rt.restaurant_id=res.restaurant_id 
inner join consumers c on c.consumer_id =rt.consumer_id
where r.cuisine ='Mexican' and rt.consumer_id ='U1001';

-- 4 Find all details of consumers who prefer 'American' cuisine AND have a 'Medium' budget.

select consumers.* from consumers 
inner join consumer_preferences  on consumers.consumer_id=consumer_preferences.consumer_id
where consumer_preferences.preferred_cuisine = 'American' and consumers.budget='Medium';

-- 5 List restaurants (Name, City) that have received a Food_Rating lower than the average Food_Rating across all rated restaurants.

select distinct res.restaurant_id,res.name,res.city from restaurants res 
inner join ratings r on res.restaurant_id=r.restaurant_id
where r.food_rating < (select avg(food_rating) as avg_foodrating from ratings);

-- 6 Find consumers (Consumer_ID, Age, Occupation) who have rated at least one restaurant but have NOT rated any restaurant that serves 'Italian' cuisine.

select consumer_id, age, occupation from consumers 
where consumer_id in (select distinct consumer_id from ratings) and
consumer_id not in (select r.consumer_id from ratings r
 inner join restaurant_cuisines c on r.restaurant_id=c.restaurant_id
 where c.cuisine = 'Italian' );

-- 7 List restaurants (Name) that have received ratings from consumers older than 30.

select name from restaurants  
where restaurant_id in (select distinct rt.restaurant_id from ratings rt 
inner join consumers c on c.consumer_id=rt.consumer_id
where c.age>30);

-- 8 Find the Consumer_ID and Occupation of consumers whose preferred cuisine is 'Mexican'
-- and who have given an Overall_Rating of 0 to at least one restaurant (any restaurant).
 
select consumer_id ,occupation from consumers
where consumer_id in (select distinct consumer_id from consumer_preferences
where preferred_cuisine='Mexican') and consumer_id in (select distinct consumer_id from ratings
where overall_rating=0);
 
-- 9 List the names and cities of restaurants that serve 'Pizzeria' cuisine
-- and are located in a city where at least one 'Student' consumer lives.

select name , city from restaurants 
where restaurant_id in (select distinct restaurant_id from restaurant_cuisines
where cuisine='Pizzeria') and city in (select distinct city from consumers 
where occupation = 'Student');

-- 10 Find consumers (Consumer_ID, Age) who are 'Social Drinkers' and have rated a restaurant that has 'No' parking.

select*from consumers;

select consumer_id , age from consumers
where drink_level='Social Drinkers' and consumer_id in (select distinct r.consumer_id from ratings r
 inner join restaurants res on res.restaurant_id=r.restaurant_id
 where res.parking='No');
 
select distinct c.consumer_id,c.age from consumers c inner join ratings r on r.consumer_id=c.consumer_id
inner join restaurants res on res.restaurant_id = r.restaurant_id
where drink_level= 'Social Drinkers' and res.parking='No';
 
// -- WHERE Clause and Order of Execution

-- 1 List Consumer_IDs and the count of restaurants they've rated, but only for consumers who are 'Students'. Show only students who have rated more than 2 restaurants.

select c.consumer_id, count(r.restaurant_id) as restaurant_count from consumers c
inner join ratings r on r.consumer_id=c.consumer_id
where c.occupation='Students'
group by c.consumer_id
having count(r.restaurant_id)>2;

select consumer_id ,count(restaurant_id) from ratings
where consumer_id in (select consumer_id from consumers 
where occupation= 'Students') 
group by consumer_id
having count(restaurant_id)>2;

-- 2 We want to categorize consumers by an 'Engagement_Score' which is their Age divided by 10 (integer division). List the Consumer_ID, Age, and this calculated Engagement_Score,
-- but only for consumers whose Engagement_Score would be exactly 2 and who use 'Public' transportation.

select consumer_id, age , (age/10) as Engagement_Score from consumers
where Transportation_Method='Public' and (age/10)=2;

-- 3 For each restaurant, calculate its average Overall_Rating. Then, list the restaurant Name, City, and its calculated average Overall_Rating,
-- but only for restaurants located in 'Cuernavaca' AND whose calculated average Overall_Rating is greater than 1.0.

select*from restaurants;

select res.name ,res.city, avg(r.overall_rating) as avg_overallrating from ratings r
inner join restaurants res on res.restaurant_id = r.restaurant_id
where city='Cuernavaca' 
group by res.name,res.restaurant_id,res.city
having avg(r.overall_rating)>1.0
;

-- 4 Find consumers (Consumer_ID, Age) who are 'Married' and whose Food_Rating for any restaurant is equal to their Service_Rating for that same restaurant,
-- but only consider ratings where the Overall_Rating was 2.

select consumer_id,age from consumers
where marital_status='Married' and consumer_id in (select consumer_id from ratings 
where food_rating=service_rating and overall_rating=2);

SELECT c.consumer_id, c.age
FROM consumers c
WHERE c.marital_status = 'Married'
  AND EXISTS (
      SELECT 1
      FROM ratings r
      WHERE r.consumer_id = c.consumer_id
        AND r.food_rating = r.service_rating
        AND r.overall_rating = 2
  );

-- 5 List Consumer_ID, Age, and the Name of any restaurant they rated, but only for consumers who are 'Employed' and 
-- have given a Food_Rating of 0 to at least one restaurant located in 'Ciudad Victoria'.

SELECT DISTINCT C.CONSUMER_ID,C.AGE,RES.NAME AS RESTAURANT_NAME
FROM CONSUMERS C
INNER JOIN RATINGS R
ON C.CONSUMER_ID=R.CONSUMER_ID
INNER JOIN RESTAURANTS RES
ON R.RESTAURANT_ID=RES.RESTAURANT_ID
WHERE C.OCCUPATION='EMPLOYED'
AND  exists(SELECT 1
FROM RATINGS R2
inner JOIN RESTAURANTS RES2
ON R2.RESTAURANT_ID=RES2.RESTAURANT_ID
WHERE R2.CONSUMER_ID=C.CONSUMER_ID
AND R2.FOOD_RATING=0
AND RES2.CITY='CIUDAD VICTORIA'
)
ORDER BY C.CONSUMER_ID,
RES.NAME;


//-- Advanced SQL Concepts: Derived Tables, CTEs, Window Functions, Views, Stored Procedures

-- 1 Using a CTE, find all consumers who live in 'San Luis Potosi'. 
-- Then, list their Consumer_ID, Age, and the Name of any Mexican restaurant they have rated with an Overall_Rating of 2.

WITH sanluispotosi AS (
    select
    consumer_id,age
    from consumers
    where city='San Luis Potosi'
)
select distinct c.consumer_id,c.age ,res.name 
from sanluiSpotosi c 
inner join ratings r on c.consumer_id= r.consumer_id
inner join restaurants res
on res.restaurant_id=r.restaurant_id
where res.name='Mexican' and r.overall_rating=2;

-- 2 For each Occupation, find the average age of consumers. Only consider consumers who have made at least one rating.
-- (Use a derived table to get consumers who have rated).

select occupation,average_age from
(SELECT Occupation , AVG(AGE) as average_age from consumers
 where Occupation is not null and 
 TRIM(Occupation) <> '' and
 consumer_id in (select distinct consumer_id from ratings) 
 group by occupation) as derived_tb;

-- 3 Using a CTE to get all ratings for restaurants in 'Cuernavaca', rank these ratings within each restaurant based on Overall_Rating (highest first).
-- Display Restaurant_ID, Consumer_ID, Overall_Rating, and the RatingRank.

with cuernavaca as (select
restaurant_id,city from restaurants
where city='Cuernavaca')

select cu.restaurant_id,r.consumer_id, dense_rank() OVER (
        PARTITION BY cu.restaurant_id 
        ORDER BY r.overall_rating DESC
    ) AS RatingRank
from cuernavaca cu 
inner join ratings r on r.restaurant_id=cu.restaurant_id ;

-- 4 For each rating, show the Consumer_ID, Restaurant_ID, Overall_Rating, 
-- and also display the average Overall_Rating given by that specific consumer across all their ratings.

select consumer_id,restaurant_id,overall_rating,
avg(overall_rating) over(partition by consumer_id) as average_overall_rating
from ratings;

-- 5 Using a CTE, identify students who have a 'Low' budget. Then, for each of these students,
-- list their top 3 most preferred cuisines based on the order they appear in the Consumer_Preferences table 
-- (assuming no explicit preference order, use Consumer_ID, Preferred_Cuisine to define order for ROW_NUMBER).

with low_budget as
(select occupation,budget,consumer_id from consumers
where budget='Low' and occupation='Student')

select consumer_id , preferred_cuisine,rn from
(select consumer_id , preferred_cuisine,
 row_number()
 over(partition by consumer_id order by consumer_id,preferred_cuisine ) as rn
from consumer_preferences
where consumer_id in (select consumer_id from low_budget))
as top3cuisine
where rn <=3;


-- 6 Consider all ratings made by 'Consumer_ID' = 'U1008'. For each rating, show the Restaurant_ID, Overall_Rating, 
-- and the Overall_Rating of the next restaurant they rated (if any), ordered by Restaurant_ID (as a proxy for time if rating time isn't available).
-- Use a derived table to filter for the consumer's ratings first.

select overall_rating,restaurant_id,
LEAD(overall_rating) 
OVER (ORDER BY restaurant_id) AS next_overall_rating 
from(
select r.restaurant_id,c.consumer_id,r.overall_rating from consumers c 
inner join ratings r on r.consumer_id=c.consumer_id
where c.consumer_id='U1008'
) as cid
order by restaurant_id
;

-- 7 Create a VIEW named HighlyRatedMexicanRestaurants that shows the Restaurant_ID, Name, 
-- and City of all Mexican restaurants that have an average Overall_Rating greater than 1.5.

create view HighlyRatedMexicanRestaurants as
select res.Restaurant_ID, res.Name, res.City from restaurants res 
inner join ratings r on r.restaurant_id=res.restaurant_id 
inner join restaurant_cuisines rc on rc.restaurant_id=r.restaurant_id
where rc.cuisine='Mexican'
GROUP BY 
    res.Restaurant_ID, 
    res.Name, 
    res.City
HAVING AVG(r.overall_rating) > 1.5;


-- 8 First, ensure the HighlyRatedMexicanRestaurants view from Q7 exists.
-- Then, using a CTE to find consumers who prefer 'Mexican' cuisine, list those consumers (Consumer_ID)
--  who have not rated any restaurant listed in the HighlyRatedMexicanRestaurants view.

select * from HighlyRatedMexicanRestaurants;

with mexican_consumer as
(select consumer_id,preferred_cuisine from consumer_preferences
where preferred_cuisine='Mexican')

select consumer_id from mexican_consumer 
WHERE consumer_id NOT IN (
    SELECT r.consumer_id 
    FROM ratings r
    INNER JOIN HighlyRatedMexicanRestaurants h 
        ON r.restaurant_id = h.Restaurant_ID
    WHERE r.consumer_id IS NOT NULL);


-- 9 Create a stored procedure GetRestaurantRatingsAboveThreshold that accepts a Restaurant_ID and a minimum Overall_Rating as input.
-- It should return the Consumer_ID, Overall_Rating, Food_Rating, and Service_Rating for that restaurant where the Overall_Rating meets or exceeds the threshold.

DELIMITER //
CREATE PROCEDURE GetRestaurantRatingsAboveThreshold (
IN INRESTAURANT_ID int,
IN MINOVERALL_RATING INT
)

BEGIN
SELECT CONSUMER_ID,OVERALL_RATING,FOOD_RATING,SERVICE_RATING FROM RATINGS
WHERE RESTAURANT_ID=INRESTAURANT_ID
AND OVERALL_RATING>=MINOVERALL_RATING;
END //
DELIMITER ;
SELECT RESTAURANT_ID FROM RATINGS;
CALL GetRestaurantRatingsAboveThreshold (132560,1) ;

-- 10 Identify the top 2 highest-rated (by Overall_Rating) restaurants for each cuisine type. 
-- If there are ties in rating, include all tied restaurants. Display Cuisine, Restaurant_Name, City, and Overall_Rating.
 
select name as restaurant_name,city,overall_rating,cuisine
 from
(select  res.name,res.city,r.overall_rating,rc.cuisine, 
dense_rank()over(partition by rc.cuisine order by r.overall_rating desc) 
as highest_rated from ratings r
inner join restaurant_cuisines rc 
on r.restaurant_id=rc.restaurant_id
inner join restaurants res on res.restaurant_id=rc.restaurant_id) as top2_rated
where highest_rated<3
;

WITH restaurant_scores AS (
    SELECT
        res.restaurant_id,
        res.name AS restaurant_name,
        res.city,
        ROUND(AVG(r.overall_rating), 2) AS overall_rating
    FROM restaurants res
    INNER JOIN ratings r
        ON res.restaurant_id = r.restaurant_id
    WHERE r.overall_rating IS NOT NULL
    GROUP BY
        res.restaurant_id,
        res.name,
        res.city
),
ranked_cuisines AS (
    SELECT
        rc.cuisine,
        rs.restaurant_name,
        rs.city,
        rs.overall_rating,
        DENSE_RANK() OVER (
            PARTITION BY rc.cuisine
            ORDER BY rs.overall_rating DESC
        ) AS rating_rank
    FROM restaurant_scores rs
    INNER JOIN restaurant_cuisines rc
        ON rs.restaurant_id = rc.restaurant_id
)
SELECT
    cuisine,
    restaurant_name,
    city,
    overall_rating
FROM ranked_cuisines
WHERE rating_rank <= 2
ORDER BY
    cuisine,
    overall_rating DESC,
    restaurant_name;

-- 11 First, create a VIEW named ConsumerAverageRatings that lists Consumer_ID and their average Overall_Rating.
-- Then, using this view and a CTE, find the top 5 consumers by their average overall rating. 
-- For these top 5 consumers, list their Consumer_ID, their average rating, and the number of 'Mexican' restaurants they have rated.

create view ConsumerAverageRatings as
select distinct consumer_id, avg(overall_Rating) as average_overall_rating
from ratings
group by consumer_id;

with top5 as
(select consumer_id, average_overall_rating from ConsumerAverageRatings
order by average_overall_rating desc
limit 5)

select c.consumer_id,c.average_overall_rating ,count(case when res.cuisine='mexican' then 1 end) as mexican_rated
from ConsumerAverageRatings c inner join ratings r on r.consumer_id=c.consumer_id
inner join restaurant_cuisines res on res.restaurant_id=r.restaurant_id
group by c.consumer_id;

-- 12  Create a stored procedure named GetConsumerSegmentAndRestaurantPerformance that accepts a Consumer_ID as input.

-- The procedure should:
   /*Determine the consumer's "Spending Segment" based on their Budget:
'Low' -> 'Budget Conscious'
'Medium' -> 'Moderate Spender'
'High' -> 'Premium Spender'
NULL or other -> 'Unknown Budget'*/

   /*For all restaurants rated by this consumer:
List the Restaurant_Name.
The Overall_Rating given by this consumer.
The average Overall_Rating this restaurant has received from all consumers (not just the input consumer).
A "Performance_Flag" indicating if the input consumer's rating for that restaurant is 'Above Average', 
'At Average', or 'Below Average' compared to the restaurant's overall average rating.
Rank these restaurants for the input consumer based on the Overall_Rating they gave (highest rating = rank 1). */

DELIMITER //
CREATE PROCEDURE GetConsumerSegmentAndRestaurantPerformance(in
InConsumer_ID varchar(50))

BEGIN
DECLARE spending_segment VARCHAR (50);
select case when budget='low' then 'Budget Conscious'
when budget='Medium'then 'Moderate Spender'
when budget ='High'then'Premium Spender'
else 'Unknown Budget'
end into spending_segment from consumers
where consumer_id=InConsumer_ID;

with restaurant_avg as
(select restaurant_id,avg(overall_rating)as avg_overall_rating 
from ratings
group by restaurant_id)

select spending_segment,res.name as restaurant_name,
r.overall_rating as consumer_rating, ra.avg_overall_rating, 
case  WHEN r.overall_rating > ra.avg_overall_rating THEN 'Above Average'
 WHEN r.overall_rating = ra.avg_overall_rating THEN 'At Average'
 ELSE 'Below Average'
 end as Perfromance_Flag, dense_rank()over(ORDER BY r.overall_rating DESC) AS Restaurant_Rank
from ratings r 
inner join restaurant_avg ra on r.restaurant_id=ra.restaurant_id
inner join restaurants res on res.restaurant_Id=r.restaurant_id
where r.consumer_id= InConsumer_ID
ORDER BY Restaurant_Rank ASC, res.name ASC
;
end // 
DELIMITER ;

SELECT CONSUMER_ID FROM CONSUMERS;
CALL GetConsumerSegmentAndRestaurantPerformance('U1008');

