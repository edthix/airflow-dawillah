# **Runbook: Apache Airflow 3 & dbt-core End-to-End Setup (af.dawillah.com)**

**Author:** Edham Arief Dawillah

**Version:** 1.5 (Airflow 3.1.8 Binary Path Optimized)

**Last Updated:** 2026-04-02

**Environment:** Production (sbx00 & fizma)

## **1\. Source Setup (sbx00)**

### **1.1 Custom Image (Dockerfile)**

Airflow 3.x requires apache-airflow-providers-fab for the database-backed login UI.

**Critical Fix:** Binaries are installed to \~/.local/bin, so $PATH must be updated.

FROM apache/airflow:3.1.8  
USER root  
RUN apt-get update && apt-get install \-y \--no-install-recommends git libpq-dev gcc build-essential && apt-get clean && rm \-rf /var/lib/apt/lists/\*  
USER airflow  
ENV PATH="/home/airflow/.local/bin:${PATH}"  
RUN pip install \--no-cache-dir apache-airflow-providers-fab psycopg2-binary dbt-core dbt-postgres apache-airflow-providers-common-sql

### **1.2 Initialization Protocol**

\# 1\. Build  
docker compose build \--no-cache

\# 2\. Migrate DB  
docker compose run \--rm airflow-init

\# 3\. Create Admin User (Using the absolute path to the FAB binary)  
docker compose run \--rm \--entrypoint /home/airflow/.local/bin/airflow-fab airflow-webserver users create \\  
    \--username admin \\  
    \--password dawillah\_secret\_pass \\  
    \--firstname Admin \\  
    \--lastname User \\  
    \--role Admin \\  
    \--email admin@dawillah.com

\# 4\. Start  
docker compose up \-d

## **2\. Transport & Edge**

* **Tunnel:** autossh mapping 8080 from sbx00 to fizma.  
* **Nginx:** SSL handled by Certbot on fizma, proxying to 127.0.0.1:8080.

## **3\. Troubleshooting**

| Symptom | Fix |
| :---- | :---- |
| **executable not found** | Use absolute path: /home/airflow/.local/bin/airflow-fab. |
| **Invalid Credentials** | Ensure AIRFLOW\_\_CORE\_\_AUTH\_MANAGER is set to FabAuthManager. |
| **502 Bad Gateway** | Check tunnel with \`ss \-tulpn |

