import pandas as pd
import numpy as np
import random
from datetime import date, timedelta

random.seed(42)
np.random.seed(42)

# ---------- reference lists ----------
first_names_m = ["Rohan","Aarav","Vikram","Amit","Suresh","Rajesh","Karan","Manish","Sanjay","Deepak",
                  "Arjun","Nikhil","Rahul","Vivek","Ashok","Anil","Gaurav","Pankaj","Sunil","Ravi"]
first_names_f = ["Priya","Anjali","Neha","Pooja","Kavita","Sunita","Meera","Divya","Shreya","Rekha",
                  "Anita","Swati","Nisha","Kiran","Deepa","Sarita","Preeti","Ritu","Jyoti","Manisha"]
last_names = ["Sharma","Verma","Gupta","Singh","Kumar","Patel","Reddy","Nair","Iyer","Chauhan",
              "Mehta","Joshi","Rao","Malhotra","Kapoor","Agarwal","Bansal","Chopra","Desai","Pillai"]

states_cities = {
    "Maharashtra": ["Mumbai","Pune","Nagpur"],
    "Delhi": ["New Delhi"],
    "Karnataka": ["Bengaluru","Mysuru"],
    "Tamil Nadu": ["Chennai","Coimbatore"],
    "Uttar Pradesh": ["Lucknow","Kanpur","Noida"],
    "West Bengal": ["Kolkata","Howrah"],
    "Gujarat": ["Ahmedabad","Surat"],
    "Telangana": ["Hyderabad"],
    "Rajasthan": ["Jaipur","Udaipur"],
    "Chhattisgarh": ["Raipur","Bilaspur"],
}

departments = ["Cardiology","Orthopedics","General Medicine","Neurology","Oncology",
               "Pediatrics","Gynecology","Nephrology","Pulmonology","Gastroenterology"]

diagnosis_by_dept = {
    "Cardiology": ["Heart Failure","Coronary Artery Disease","Arrhythmia","Hypertension"],
    "Orthopedics": ["Fracture","Joint Replacement","Spinal Injury","Osteoarthritis"],
    "General Medicine": ["Diabetes","Infection","Fever - Unspecified","Anemia"],
    "Neurology": ["Stroke","Epilepsy","Migraine","Parkinson's Disease"],
    "Oncology": ["Breast Cancer","Lung Cancer","Leukemia","Colon Cancer"],
    "Pediatrics": ["Respiratory Infection","Dengue","Malnutrition","Viral Fever"],
    "Gynecology": ["Delivery","PCOS","Uterine Fibroids","Pregnancy Complication"],
    "Nephrology": ["Chronic Kidney Disease","Kidney Stones","Dialysis","UTI"],
    "Pulmonology": ["COPD","Asthma","Pneumonia","Tuberculosis"],
    "Gastroenterology": ["Liver Disease","Ulcer","Pancreatitis","Gallstones"],
}

admission_types = ["Emergency","Elective","Urgent"]
insurance_types = ["Government Scheme","Private Insurance","Self-Pay","Corporate Insurance"]
discharge_dispositions = ["Discharged - Home","Discharged - Home Health Care",
                           "Transferred to Another Facility","Left Against Medical Advice","Expired"]
disposition_weights = [0.72, 0.13, 0.08, 0.05, 0.02]

N_PATIENTS = 3000
N_ADMISSIONS = 5200
START_DATE = date(2023, 1, 1)
END_DATE = date(2024, 12, 31)

def random_date(start, end):
    delta = (end - start).days
    return start + timedelta(days=random.randint(0, delta))

# ---------- patients ----------
patients = []
for i in range(1, N_PATIENTS + 1):
    gender = random.choice(["Male", "Female"])
    name = f"{random.choice(first_names_m if gender=='Male' else first_names_f)} {random.choice(last_names)}"
    age = int(np.clip(np.random.normal(52, 18), 1, 95))
    state = random.choice(list(states_cities.keys()))
    city = random.choice(states_cities[state])
    patients.append({
        "patient_id": f"P{i:05d}",
        "patient_name": name,
        "age": age,
        "gender": gender,
        "state": state,
        "city": city,
        "insurance_type": random.choices(insurance_types, weights=[0.35,0.30,0.20,0.15])[0],
    })
patients_df = pd.DataFrame(patients)

# ---------- admissions ----------
# give some patients multiple admissions (to create realistic readmission patterns)
patient_pool = list(patients_df["patient_id"])
weighted_patient_choices = patient_pool + random.sample(patient_pool, int(N_PATIENTS*0.4))  # some repeat more

admissions = []
patient_admission_dates = {}  # track for readmission calc

for i in range(1, N_ADMISSIONS + 1):
    pid = random.choice(weighted_patient_choices)
    dept = random.choice(departments)
    diag = random.choice(diagnosis_by_dept[dept])
    adm_date = random_date(START_DATE, END_DATE)
    los = max(1, int(np.random.exponential(4)) + random.choice([0,0,0,1,2]))
    los = min(los, 21)
    dis_date = adm_date + timedelta(days=los)

    base_cost = {
        "Cardiology": 45000, "Orthopedics": 55000, "General Medicine": 20000,
        "Neurology": 40000, "Oncology": 80000, "Pediatrics": 15000,
        "Gynecology": 30000, "Nephrology": 50000, "Pulmonology": 25000,
        "Gastroenterology": 35000,
    }[dept]
    cost = int(base_cost * (0.6 + los * 0.15) * np.random.uniform(0.8, 1.3))

    admissions.append({
        "admission_id": f"A{i:05d}",
        "patient_id": pid,
        "admission_date": adm_date,
        "discharge_date": dis_date,
        "length_of_stay": los,
        "department": dept,
        "diagnosis": diag,
        "admission_type": random.choices(admission_types, weights=[0.55,0.30,0.15])[0],
        "num_lab_procedures": random.randint(1, 60),
        "num_procedures": random.randint(0, 6),
        "num_medications": random.randint(1, 25),
        "prior_outpatient_visits": np.random.poisson(0.6),
        "prior_inpatient_visits": np.random.poisson(0.4),
        "prior_emergency_visits": np.random.poisson(0.5),
        "discharge_disposition": random.choices(discharge_dispositions, weights=disposition_weights)[0],
        "total_cost_inr": cost,
    })
    patient_admission_dates.setdefault(pid, []).append((adm_date, dis_date))

admissions_df = pd.DataFrame(admissions)

# ---------- compute 30-day readmission flag ----------
def compute_readmission(row):
    pid = row["patient_id"]
    dis_date = row["discharge_date"]
    all_dates = patient_admission_dates[pid]
    for adm_d, _ in all_dates:
        if adm_d != row["admission_date"] and 0 < (adm_d - dis_date).days <= 30:
            return "Yes"
    return "No"

admissions_df["readmitted_within_30_days"] = admissions_df.apply(compute_readmission, axis=1)

# expired patients cannot be "readmitted"
admissions_df.loc[admissions_df["discharge_disposition"] == "Expired", "readmitted_within_30_days"] = "No"

# ---------- merged flat table (handy for Power BI direct import) ----------
flat_df = admissions_df.merge(patients_df, on="patient_id", how="left")
flat_df = flat_df[[
    "admission_id","patient_id","patient_name","age","gender","state","city","insurance_type",
    "admission_date","discharge_date","length_of_stay","department","diagnosis","admission_type",
    "num_lab_procedures","num_procedures","num_medications",
    "prior_outpatient_visits","prior_inpatient_visits","prior_emergency_visits",
    "discharge_disposition","total_cost_inr","readmitted_within_30_days"
]]

patients_df.to_csv("data/patients.csv", index=False)
admissions_df.to_csv("data/admissions.csv", index=False)
flat_df.to_csv("data/hospital_admissions_flat.csv", index=False)

print("patients:", len(patients_df))
print("admissions:", len(admissions_df))
print("readmission rate: %.1f%%" % (100*(admissions_df["readmitted_within_30_days"]=="Yes").mean()))
print(flat_df.head(3).to_string())
