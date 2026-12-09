# Healthcare Patient Readmission, Flow & Revenue Cycle Analysis

An end-to-end **Healthcare Data Analyst Portfolio Project** evaluating **8,000 hospital encounters** across **5,400 unique patients**, **6 clinical departments**, and **4 insurance payer channels**. Built with **Excel**, **SQL Server (T-SQL)**, **Python (EDA)**, and **Executive BI Reporting**.

---

## Project Structure

```text
Healthcare-Patient-Readmission-Analysis/
├── Dataset/
│   └── Healthcare_Patient_Data.xlsx          # 8,000-row encounter dataset + Excel Dashboard
├── Reports/
│   ├── Healthcare_Performance_Dashboard.pdf  # 1-page Power BI–style Executive Dashboard
│   └── Healthcare_Clinical_Insights.pdf      # 3-page Clinical & Operational Insights Report
├── Scripts/
│   ├── Healthcare_SQL_Analysis.sql           # T-SQL cleaning, KPIs, window functions & cohorts
│   └── Healthcare_EDA_Analysis.ipynb         # Executed Python EDA notebook with visualizations
└── README.md                                 # Project documentation & Power BI DAX measures
```

---

## Executive Healthcare KPIs

| Metric | Value | Clinical & Operational Context |
| :--- | :--- | :--- |
| **Total Encounters** | **8,000** | Across 5,400 unique patients (2023–2024) |
| **Total Hospital Billing** | **$105.20M** | $105,198,704.47 gross charges ($13,149.84 avg) |
| **Average Length of Stay** | **5.45 Days** | Highest in Oncology (7.97 d) & Cardiology (6.69 d) |
| **30-Day Readmission Rate** | **17.86%** | 1,429 readmissions (23.87% in Cardiology) |
| **Patient Satisfaction** | **4.12 / 5.00** | Lower among readmitted patients (3.75 vs. 4.22) |

---

## Key Analytical Findings

1. **High-Risk Departments:** **Cardiology** ($30.73M billing, **23.87%** readmission) and **Oncology** ($19.85M billing, **22.17%** readmission, **7.97 days** ALOS) drive 48.1% of hospital revenue and the highest readmission burden.
2. **Emergency vs. Elective Gap:** **Emergency** admissions (48.2% of volume) have a **21.38%** 30-day readmission rate—71% higher than **Elective** procedures (**12.50%**).
3. **Senior Care Risk:** Patients aged **65+** experience a **23.51%** readmission rate, more than double the **18–35** cohort (**11.43%**).
4. **Payer Mix:** **Private** ($44.77M | 42.6%) and **Medicare / Gov** ($33.34M | 31.7%) represent 74.3% of total billing.

---

## Power BI Setup & DAX Measures (Optional `.pbix`)

Load `Dataset/Healthcare_Patient_Data.xlsx` (`Patient_Encounters` sheet) into Power BI Desktop and add:

```dax
Total Encounters = COUNTROWS('Patient_Encounters')

Total Billing = SUM('Patient_Encounters'[Total_Charges_USD])

Avg Length of Stay = AVERAGE('Patient_Encounters'[Length_of_Stay_Days])

30-Day Readmission Rate =
DIVIDE(
    CALCULATE(COUNTROWS('Patient_Encounters'), 'Patient_Encounters'[Readmitted_30_Days] = "Yes"),
    COUNTROWS('Patient_Encounters'),
    0
)

Avg Satisfaction = AVERAGE('Patient_Encounters'[Satisfaction_Score])
```

---

## How to Run Locally

1. **Clone the repository:**
   ```bash
   git clone https://github.com/VishwajeetSingh33/Healthcare-Patient-Readmission-Analysis.git
   cd Healthcare-Patient-Readmission-Analysis
   ```
2. **Run Python EDA:**
   ```bash
   pip install pandas numpy matplotlib seaborn openpyxl jupyter
   jupyter notebook "Scripts/Healthcare_EDA_Analysis.ipynb"
   ```
3. **Run SQL Analysis:** Execute `Scripts/Healthcare_SQL_Analysis.sql` in **SQL Server Management Studio (SSMS)** or **Azure Data Studio**.

---

## Author

**Vishwajeet Singh**  
Data Analyst & Business Analyst  
[LinkedIn](https://www.linkedin.com/in/vishburnziee) • [Email](mailto:Vishwajeetcr34@gmail.com)
