# 🍽️ Restaurant & Consumer Data Analysis (MySQL)

An end-to-end relational database and SQL data analysis project exploring consumer demographics, dining preferences, restaurant attributes, and customer rating behaviors.

---

## 📋 Project Overview
This project involves setting up a normalized relational database (`MY_PROJECT`), cleaning imported data anomalies, enforcing referential integrity, and solving progressively complex business questions—from basic filtering to advanced window functions, views, and stored procedures.

### 🛠️ Tech Stack
* **Database:** MySQL
* **Concepts Used:** DDL & Data Cleaning, Primary & Foreign Keys, Joins, Subqueries, Aggregations, CTEs, Derived Tables, Window Functions (`DENSE_RANK`, `ROW_NUMBER`, `LEAD`, `AVG OVER`), Views, and Stored Procedures.

---

## 🗄️ Database Schema & Data Cleaning

### 📊 Entity Relationship Diagram (ERD)
![Database ERD](./ERD.png)

### Tables
1. **`consumers`**: Demographics and lifestyle attributes (Age, City, Occupation, Budget, Smoker, Drink Level, Transportation, Marital Status).
2. **`consumer_preferences`**: Preferred cuisines mapped to each consumer.
3. **`restaurants`**: Restaurant details (Name, City, Price, Alcohol Service, Franchise status, Parking).
4. **`restaurant_cuisines`**: Cuisine types served by each restaurant.
5. **`ratings`**: Consumer evaluations (`Overall_Rating`, `Food_Rating`, `Service_Rating`) on a scale of `0` to `2`.

### Data Preparation & Integrity
* **BOM Encoding Cleanup:** Removed UTF-8 Byte Order Mark artifacts (`ï»¿`) from imported column headers (`Consumer_ID` and `Restaurant_ID`).
* **Data Type Standardization:** Standardized ID columns to `VARCHAR(50)` and `INT`.
* **Constraints:** Established Primary Keys on `consumers` and `restaurants` and linked all child tables using Foreign Key constraints (`fk_consumer_id`, `fk_rtconsumer_id`, `fk_restaurant_id`, `fk_rcrestaurant_id`).

---

## 🔍 Key Analytical Objectives Covered

### 1. Data Filtering (`WHERE` Clause)
* Filtered consumers by city (`Cuernavaca`), occupation (`Student`), and smoking habits.
* Identified franchise restaurants and establishments offering specific alcohol services (`Wine & Beer`) at `Medium` price points.
* Extracted top-tier ratings (`Overall_Rating = 2`).

### 2. Multi-Table Joins & Subqueries
* Cross-referenced consumer preferences with budget tiers and rating histories.
* Identified underperforming restaurants scoring below the global average `Food_Rating`.
* Isolated specific consumer segments (e.g., social drinkers rating venues with no parking; consumers who have never rated Italian restaurants).

### 3. Aggregations & Execution Order (`GROUP BY` & `HAVING`)
* Calculated consumer engagement scores and filtered high-activity student reviewers.
* Evaluated city-specific restaurant performance using average rating thresholds (`HAVING AVG(overall_rating) > 1.0`).
* Used correlated `EXISTS` subqueries to match exact food-to-service rating parity among married consumers.

### 4. Advanced SQL Programming
* **CTEs & Derived Tables:** Segmented consumers by city and budget to analyze rating patterns and occupation-based age demographics.
* **Window Functions:**
  * Ranked restaurants within each cuisine and city using `DENSE_RANK()`.
  * Generated top-3 cuisine preferences per low-budget student using `ROW_NUMBER()`.
  * Tracked sequential rating behavior for individual users (`U1008`) using `LEAD()`.
  * Compared individual ratings against user-level running averages using `AVG() OVER(PARTITION BY ...)`.
* **Views:**
  * `HighlyRatedMexicanRestaurants`: Filters Mexican restaurants maintaining an average rating above `1.5`.
  * `ConsumerAverageRatings`: Summarizes average overall ratings per consumer.
* **Stored Procedures:**
  * `GetRestaurantRatingsAboveThreshold(IN_RESTAURANT_ID, MIN_OVERALL_RATING)`: Dynamically retrieves filtered rating breakdowns for a given restaurant.
  * `GetConsumerSegmentAndRestaurantPerformance(IN_CONSUMER_ID)`: Classifies a consumer's spending tier (`Budget Conscious`, `Moderate Spender`, `Premium Spender`), ranks their rated restaurants, and flags whether each rating is `Above Average`, `At Average`, or `Below Average` compared to the restaurant's overall score.

---

## 🚀 How to Run This Project
1. Clone the repository and open the `.sql` script in **MySQL Workbench** (or any MySQL client).
2. Import the raw CSV datasets (`consumers`, `consumer_preferences`, `restaurants`, `restaurant_cuisines`, `ratings`) into the `MY_PROJECT` schema.
3. Execute the script sequentially—starting with the `ALTER TABLE` statements to clean column names and apply primary/foreign keys before running the analytical queries.
4. Test the stored procedures using sample calls included at the bottom of the script:
   ```sql
   CALL GetRestaurantRatingsAboveThreshold(132560, 1);
   CALL GetConsumerSegmentAndRestaurantPerformance('U1008');
   ```
