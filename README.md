# E-Commerce Order Analytics

## 📌 Description
This project analyzes e-commerce data to understand ordering patterns, delivery performance, and product recommendations. The workflow is end-to-end: database generation, exploratory data analysis, machine learning for delivery delay prediction, deep learning for product recommendation, and final visualization in Power BI.

## 📂 Folder Structure
- **data/**
  - `generated/` → synthetic dataset
  - `cleaned/` → preprocessed dataset
  - `delivery_delay_prediction/` → dataset with ML predictions
  - `product_recommendation/` → dataset & DL model for product recommendation
- **images/**
  - `eda/` → exploratory data analysis visuals
  - `ml_delivery_delay_predictions/` → ML model evaluation results
  - `dl_product_recommendation/` → DL model evaluation results
  - `dashboard/` → Power BI dashboard screenshot
- **notebook/** → Jupyter notebooks for data generation, EDA, ML, and DL
- **sql/** → PostgreSQL script
- **powerbi/** → Power BI dashboard file (`.pbix`)

## 🚀 Tools & Technologies
- Python (Pandas, Scikit-learn, TensorFlow/Keras)
- PostgreSQL
- Power BI
- Jupyter Notebook

## 🎯 Objectives
- Build an end-to-end analytics pipeline
- Evaluate ML & DL model performance
- Deliver actionable business insights through interactive dashboards