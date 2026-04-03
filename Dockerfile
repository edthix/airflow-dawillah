# Use the official Airflow 3.1.8 image as a base
FROM apache/airflow:3.1.8

# Switch to root to install system-level dependencies
USER root

# Install system dependencies for git, dbt-postgres, and compiling psycopg2
# libpq-dev provides the pg_config tool required by psycopg2
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    git \
    libpq-dev \
    gcc \
    build-essential && \
    apt-get autoremove -yqq --purge && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Switch back to the airflow user for Python package installation
USER airflow

# Install Airflow providers and dbt packages
# We include psycopg2-binary to ensure a smooth installation path
RUN pip install --no-cache-dir \
    apache-airflow-providers-fab \
    psycopg2-binary \
    dbt-core \
    dbt-postgres \
    apache-airflow-providers-common-sql
