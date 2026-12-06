[2_README_hospital-analytics-sql-powerbi.md](https://github.com/user-attachments/files/35932073/2_README_hospital-analytics-sql-powerbi.md)
# Healthcare Hospital Analytics (MySQL + Power BI)

A hospital analytics project: a relational **MySQL database** designed from scratch, analysed with **SQL**, and presented in a **5-page Power BI dashboard** covering admissions, patients, departments, doctors and billing.

![MySQL](https://img.shields.io/badge/MySQL-Database-4479A1) ![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811) ![SQL](https://img.shields.io/badge/SQL-Analysis-blue)

## Business Problem
Hospital management wants one place to answer: How many patients and admissions do we handle, which departments bring the most admissions and revenue, how are doctors distributed, and how much money is collected vs still outstanding?

## Database Design
Six related tables, designed in MySQL Workbench with an ER diagram:

| Table | Purpose |
|---|---|
| `departments` | Hospital departments |
| `doctors` | Doctor details, specialization, experience, consultation fee |
| `patients` | Patient demographics (gender, age) |
| `admissions` | Admission records (type, doctor, department) |
| `treatment` | Treatments and treatment cost |
| `billing` | Total bill, insurance amount, patient payment, outstanding amount, payment status |

> Add your ER diagram image here: `![ER Diagram](images/er_diagram.png)`

## Tools Used
MySQL, MySQL Workbench, SQL, Power BI (DAX measures, DateTable, slicers)

## Dashboard Pages
| Page | What it shows |
|---|---|
| **Home** | Dashboard title and navigation |
| **Hospital Overview** | Total patients, total admissions, total revenue, average length of stay; monthly admissions trend; admissions and revenue by department; admissions by type; gender split; slicers for Year, Department and Admission Type |
| **Patient & Diagnosis** | Average patient age, total and average treatment cost; patients by age group; treatment cost by department |
| **Department Performance** | Total doctors and departments, average doctor experience, consultation fee; doctors, specialization and admissions by department |
| **Billing & Finance** | Total revenue, insurance amount, patient payment, outstanding amount; payment status distribution; insurance vs patient payment |

> Add 4-5 dashboard screenshots here (one per page): `![Overview](images/overview.png)`

## Key Insights
> Fill these with the real numbers from your dashboard before publishing. Examples of the format:
- The **[department name]** department has the highest admissions ([X]) and contributes **[X]%** of total revenue.
- **[Emergency / Planned]** admissions make up **[X]%** of all admissions.
- Most patients are in the **[age group]** age group.
- **[X]%** of billed amount is still outstanding, mostly in bills with **[payment status]** status.
- Insurance covers **[X]%** of the total bill amount, while patients pay **[X]%**.

## Skills Demonstrated
Relational database design (primary/foreign keys, ER diagram), SQL joins and aggregations, data modelling in Power BI, DAX measures, interactive dashboards with slicers, business storytelling.

## Repository Structure
```
hospital-analytics-sql-powerbi/
├── README.md
├── sql/
│   ├── create_tables.sql
│   └── analysis_queries.sql
├── dashboard/
│   ├── heathcare_project.pbix
│   └── dashboard_export.pdf
├── docs/
│   └── MDD.pdf            # project design document
└── images/                # ER diagram + dashboard screenshots
```

## How to Use
1. Run `sql/create_tables.sql` in MySQL Workbench, then load the data
2. Open `dashboard/heathcare_project.pbix` in Power BI Desktop
3. If asked, update the MySQL connection to your local server and refresh

## Author
**Sunil Nagar** | [LinkedIn](https://www.linkedin.com/in/sunil-nagar-7775s/) | [GitHub](https://github.com/DHAKHAD)
