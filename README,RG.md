# SQL Server – Nassau Candy Distributor Analysis

## 1\. Project Overview

This folder contains the SQL Server scripts and database analysis developed for the **Factory-to-Customer Shipping Route Efficiency Analysis for Nassau Candy Distributor** project.

The objective is to use SQL queries to inspect, validate, organize and analyze the distributor's sales data and generate meaningful business insights.

This project was completed as part of the **Unified Mentor Data Analytics Internship**.

## 2\. Tools and Technologies

* Microsoft SQL Server
* SQL Server Management Studio (SSMS)
* SQL
* Relational Database Management
* Data Validation
* Data Analysis

## 3\. Database Structure

The database is organized using a fact table and dimension tables.

|Table Name|Description|
|-|-|
|FactSales|Transaction-level sales information|
|DimCustomer|Customer information|
|DimDate|Date and calendar attributes|
|DimGeography|Geographic information|
|DimProducts|Product information|
|DimFactory|Factory information|

FactSales is the central fact table, connected to the dimension tables through their respective keys.

## 4\. SQL Analysis Workflow

The SQL Server workflow includes:

1. Database creation and configuration.
2. Importing CSV files into SQL Server.
3. Inspecting database tables and records.
4. Checking row counts and column data types.
5. Identifying missing values.
6. Checking duplicate records.
7. Validating primary and foreign keys.
8. Examining relationships between fact and dimension tables.
9. Writing analytical SQL queries.
10. Generating business insights using aggregations and grouping.

## 5\. SQL Concepts Used

* SELECT and DISTINCT
* WHERE and ORDER BY
* GROUP BY and HAVING
* Aggregate functions
* CASE statements
* INNER JOIN and LEFT JOIN
* Common Table Expressions (CTEs)
* Subqueries
* Window Functions
* Date Functions
* NULL handling
* Data Validation Queries

## 6\. Business Analysis

The SQL analysis focuses on:

* Total Sales and Gross Profit
* Total Orders and Units
* Factory Performance
* Product Performance
* Regional Sales Analysis
* Shipping-Mode Analysis
* Customer Analysis
* Factory-to-Destination Combinations
* Year-wise Sales Trends

## 7\. Data Quality and Validation

Data validation is an important part of the project.

The SQL workflow checks:

* Missing values
* Duplicate transaction records
* Unique dimension keys
* Unmatched foreign keys
* Data types and column structures
* Row counts and data consistency

Repeated Order IDs are not automatically treated as duplicates because the FactSales table contains transaction-level records.

## 8\. Important Data Limitations

The dataset does not provide verified road distances, GPS routes, actual transportation costs or confirmed delivery-performance outcomes.

Therefore, factory-to-destination combinations are analyzed descriptively and should not be interpreted as measured physical shipping-route efficiency.

The order-date and ship-date relationship requires validation before calculating actual delivery lead times.

## 9\. Project Information

**Project Title:** Factory-to-Customer Shipping Route Efficiency Analysis

**Dataset:** Nassau Candy Distributor

**Author:** Ravindra Pal

**Internship:** Unified Mentor – Data Analytics Internship

**Database:** Microsoft SQL Server

## 10\. Complete Project Repository

For the Excel analysis, Python notebook, raw datasets and interactive Streamlit dashboard, visit:

https://github.com/Graj-Analyst786/nassau-candy-shipping-route-efficiency-analysis.git

