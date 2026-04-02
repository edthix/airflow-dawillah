# Use the official Airflow 3.1.8 image as a base
FROM apache/airflow:3.1.8

USER root

# Install system dependencies for git, dbt-postgres, and compiling psycopg2
# libpq-dev provides pg_config which was missing in your previous attempt
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    git \
    libpq-dev \
    gcc \
    build-essential && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

USER airflow

# Install dbt-core and the postgres adapter
# We use psycopg2-binary to ensure a smooth installation path without needing to compile
RUN pip install --no-cache-dir \
    psycopg2-binary \
    dbt-core \
    dbt-postgres \
    apache-airflow-providers-common-sql
