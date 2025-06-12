# Observability and Security Operations Solution

This repository contains sample code to help you implement the Observability and Security Operations Solution on Google Cloud Platform.

## Solution Architecture

The following diagram shows a high-level view of the solution architecture:

![Solution Architecture](doc/diagrams/hld/base-only/obsecops-solution-srd.svg "Solution Architecture")

The diagram illustrates the following concepts and data flows:

-   All log types from both Google Cloud and other environments are aggregated
    to a single ingestion point for Cloud Logging. Log Routers export the logs
    to various destinations based on filter matching.
-   Security logs are ingested to the SecOps platform through multiple paths,
    including
    [direct ingestion feeds](terraform/README.md#direct-ingestion-feeds) and
    [custom-ingestion-feeds](terraform/README.md#custom-ingestion-feeds).
-   Operational logs are retained on GCP, and made available for analysis in
    BigQuery.
-   Data from both security logs and operational logs are unified in BigQuery,
    using
    [Google SecOps data in BigQuery](https://cloud.google.com/chronicle/docs/reports/overview-chronicle-bigquery)
-   Optionally, you can add a business intelligence tool such as Looker on top
    of your unified data source to build dashboards for your frequent use cases.
-   User personae from both the IT team and SecOps team view the unified data in
    BigQuery and Looker.

## Deploy the Solution

For guidance on how to deploy the solution, see
[terraform/README.md](terraform/README.md)
