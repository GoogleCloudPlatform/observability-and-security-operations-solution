# Observability and Security Operations Solution- Terraform Code

This repository contains sample code to help you implement the Observability and Security Operations Solution on Google Cloud Platform.

## Solution Architecture

The following diagram shows a high-level view of the solution architecture:

![Solution Architecture](../doc/diagrams/hld/base-only/obsecops-solution-srd.svg "Solution Architecture")

This Terraform directory deploys the following compoments:

-   Resources under "centralized ingestion" that define to where are logs are
    routed, based on matching filters
-   Resources under "infrastructure for custom feeds" to configure data feeds
    from Cloud Logging that are consumable by SecOps
-   Resources under "analysis" to retain logs on GCP for analysis or joins with
    other datasets (excluding Looker)

Configuration of non-GCP environments, other workloads on GCP, Looker, and other
detailed usage of the SecOps platform is out of scope for this repository.

### Project Hierarchy

The following diagram illustrates how resources are isolated into separate nodes
of the resource manager hierarchy:

![Solution Architecture](../doc/diagrams/project-hierarchy/hierarchy.svg "Project Hierarchy")

Your GCP organization contains the following resources:

-   **Organization-level log routers**: This repository deploys log router
    resources at the organization node. This allows the routing to consistently
    apply to all child resources (folders and projects) under the organization
    node.
-   **Folders**: This repository does not require any particular folder
    structure, but we assume that projects used with this repository are created
    in a central folder used for shared services, security tools, or similar. We
    assume that projects for workload resources are managed in a separate
    folder. For guidance on designing a folder hierarchy, see the
    [organization structure section of the Enterprise Foundations Blueprint](https://cloud.google.com/architecture/security-foundations/organization-structure)
-   **Projects**: This repository deploys resources to the following projects
    that you have already created in your environment:
    -   SecOps management project: A SecOps instance is
        [associated with a GCP project](https://cloud.google.com/chronicle/docs/onboard/configure-cloud-project)
        as a control layer for the SecOps instance. Because certain resources
        used for feeds in SecOps must be under this project, we recommend that
        all your custom feed infrastructure is also deployed to this project.
        This project is configured by setting `project_id` in Terraform.
        variables.
    -   (Optional) Log retention project: You may choose to export the logs
        retained on GCP to a separate project. This separation can be helpful if
        you have existing projects for managing a central datalake, or if you
        have different team responsible for administering access to the data.
        This project is configured by setting `analysis_project_id` in
        Terraform. If this variable is not specified, resoruces are deployed to the same project as your SecOps management project.
    -   (Optional) Workload project: A synthetic workload is created to simulate
        log traffic from an Apache web server workload that is deployed to a VM
        running in GCP. This project is configured by setting `workload_project_id`
        in Terraform. If this variable is not specified, resoruces are deployed to the same project as your SecOps management project.
    -   (Optional) Looker management project: If using Looker, Looker requires a
        GCP project to manage the subscription and configuration. For separation
        of duties, we recommend using a separate project. This project is not
        configured as part of this Terraform repository.

Google-managed environments will provide the following resources:

-   SecOps Instance: Your instance of SecOps is a managed service outside of
    your GCP organization but is
    [associated with a GCP project](https://cloud.google.com/chronicle/docs/onboard/configure-cloud-project).
-   Managed BigQuery Datalake: The managed BigQuery Datalake is created in a
    Google-managed project outside of your Organization. After you configure
    [Google SecOps data in BigQuery](https://cloud.google.com/chronicle/docs/reports/overview-chronicle-bigquery),
    you will have access to query this dataset and join the normalized security
    data to your logs in the log retention project.

### Direct ingestion feeds

There is an integration for
[direct ingestion for supported log types](https://cloud.google.com/chronicle/docs/ingestion/default-parsers/ingest-gcp-logs#option_1_direct_ingestion)
through the Google Cloud console. This requires no additional resources for the
ingestion pipeline and no ingestion cost. This integration can ingest
[supported log types](https://cloud.google.com/chronicle/docs/ingestion/default-parsers/ingest-gcp-logs#supported-logs-for-export)
and additional information from Google Cloud including
[Cloud Asset Inventory metadata](https://cloud.google.com/chronicle/docs/ingestion/default-parsers/ingest-gcp-logs#export-asset-metadata)
and
[Security Command Center findings](https://cloud.google.com/chronicle/docs/ingestion/default-parsers/ingest-gcp-logs#export-scc-findings).

### Custom ingestion feeds

This sample Solution demonstrates how to configure two custom feeds, one based
on
feedSourceType:[HTTPS_PUSH_GOOGLE_CLOUD_PUBSUB](https://cloud.google.com/chronicle/docs/reference/feed-management-api#pubsub)
and another based on
feedSourceType:[GOOGLE_CLOUD_STORAGE_V2](https://cloud.google.com/chronicle/docs/reference/feed-management-api#gc-storage-v2).

There are two example feeds deployed by this repository:

-   A PubSub-based feed used for synthetic Apache log traffic
-   A Cloud-Storage-based feed for GCP Cloud Audit logs

In real usage you would not likely use a custom ingestion feed for GCP Cloud
Audit, because these logs are already supported by the direct ingestion. This example is just to demonstrate how to configure the feed, using a widely available log type.

You must configure a feed for each of the
[supported log sources](https://cloud.google.com/chronicle/docs/ingestion/parser-list/supported-default-parsers)
sources that you require. You must also configure the resources for the
associated ingestion pipeline on Google Cloud.

Use the Pub/Sub-based feed when you require streaming logs to Google Security
Operations in real-time.

Use the Storage-based feed when you can tolerate ingestion slower than real time
(batch ingestion every 15 minutes) and want to prioritize lower ingestion cost
over ingestion speed.

## Deploy the Solution

Deploying this Solution requires multiple steps between Terraform and the Google
Security Operations Console, because some values created on SecOps are necessary
inputs for the Terraform code, and some resources created by terraform are
necessary inputs for SecOps. The manual configuration steps on Google Security
Operations cannot be automated in Terraform.

### Prerequisites

This Solution assumes the following:

-   You have purchased an Enterprise+ license for Google Security Operations and
    associated it with your Google Cloud organization.

-   You have purchased a license for Looker and associated it with your Google
    Cloud organization.

-   Your user identity interacting with the Google Security Operations console
    must have permission to modify feeds (`roles/chronicle.admin`).

-   You have configured
    [direct ingestion for supported log types](https://cloud.google.com/chronicle/docs/ingestion/default-parsers/ingest-gcp-logs#option_1_direct_ingestion)
    through the Google Cloud console.

### Deploy infrastructure-as-Code resources

To deploy the Infrastructure-as-Code (IaC) resources needed for this solution,
perform the follow steps:

1.  [Create or select a Google Cloud project](https://cloud.google.com/resource-manager/docs/creating-managing-projects)
    and ensure that
    [billing is enabled for your Google Cloud project](https://cloud.google.com/billing/docs/how-to/verify-billing-enabled#console).

1.  To deploy the solution from this repository using an online terminal with
    software and authentication preconfigured, use
    [Cloud Shell](https://shell.cloud.google.com/?show=ide%2Cterminal).
    Alternatively, to deploy this repository using a local terminal:

    -   [install](https://cloud.google.com/sdk/docs/install) and
        [initialize](https://cloud.google.com/sdk/docs/initializing) the gcloud
        CLI
    -   [install Terraform](https://developer.hashicorp.com/terraform/tutorials/gcp-get-started/install-cli)
    -   [install the Git CLI](https://github.com/git-guides/install-git)
    -   [Set up application default credentials](https://cloud.google.com/docs/authentication/provide-credentials-adc)
        for use by Terraform

1.  In Cloud Shell or your preferred terminal, clone this repository:

    ```sh
    git clone https://github.com/GoogleCloudPlatform/observability-and-security-operations-solution.git
    ```

1.  Navigate to the Terraform directory:

    ```sh
    cd observability-and-security-operations-solution/terraform
    ```

1.  Create a file `terraform.tfvars` and set the required variables:

    ```sh
    project_id="<YOUR_PROJECT_ID>"
    region="<YOUR_GCP_REGION>"
    ```

    _Optional: by default, all Terraform resources are deployed to the same
    project. You can set additional optional variables to configure the log
    sinks at the folder or organization nodes, or deploy related resources to
    separate projects (depending on your team structure and ownership of
    resources). See the section [Inputs](#inputs) for more information._

1.  Initialize Terraform:

    ```sh
    terraform init
    ```

1.  Review the proposed changes and apply them:

    ```sh
    terraform apply
    ```

### Configure feeds on Google Security Operations

[Create and manage feeds using the feed management UI](https://cloud.google.com/chronicle/docs/administration/feed-management)
for the following feed types.

1.  [Create a feed for Google Cloud Storage](https://cloud.google.com/chronicle/docs/administration/feed-management#storage-example).

    -   This step requires the URI of a storage bucket you have already created.
    -   Choose log type "GCP Cloud Audit". If you choose a different log type,
        you must also modify the log router filter in Terraform variables.
    -   After you complete this step, copy the value of the "Chronicle Service
        Account" available in the feed properties. You need this value for
        granting permission for Chronicle to read from the storage bucket.

1.  [Create a feed for PubSub](https://cloud.google.com/chronicle/docs/administration/feed-management#setup-pubsub-push).

    -   Choose log type "Apache". If you choose a different log type,
        you must also modify the log router filter in Terraform variables.
    -   After you complete this step, copy the value of the endpoint in
        "Endpoint information" under feed details. You need this value for
        configuring the Pub/Sub push subscriber.

### Update Terraform with values from SecOps

The following Terraform variables require input from values that are generated
by Google Security Operations when you create feeds.

1.  After you complete the steps to configure feeds on SecOps, add these values
    to your `terraform.tfvars`:

```sh
secops_storage_feed_sa="<SERVICE_ACCOUNT>" # Available under "View Feed > Properties" in SecOps Feed Management UI
secops_pubsub_feed_endpoint="<ENDPOINT>" # Available under "View Feed > Details" in Sec Ops Feed Management UI
```

1.  (Optional) If you configured the feeds for log types other than Cloud Audit,
    additionally add the following values to your `terraform.tfvars` file:

```sh
log_router_filter_pubsub_to_secops="log_id("cloudaudit.googleapis.com/activity")" #replace with the appropriate log filter
log_router_filter_storage_to_secops="labels.\"log.file.path\"=\"/var/log/apache.json\"" #replace with the appropriate log filter
```

1.  Review the proposed changes and apply them:

    ```sh
    terraform apply
    ```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->

## Inputs

| Name                                   | Description                                                                                                                                                                                                                                                                                                                              | Type     | Default                                               | Required |
| -------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------- | ----------------------------------------------------- | :------: |
| analysis_project_id                    | Optionally, set this variable to a separate project ID where log bucket and BQ dataset resources will be created. If the variable is not set, these resources will be created in the project specified by `var.project_id`                                                                                                               | `string` | `""`                                                  |    no    |
| bindplane_agent_sa_name                | The name of the Bindplane service account                                                                                                                                                                                                                                                                                                | `string` | `"bindplane-agent-sa"`                                |    no    |
| bindplane_version                      | The Bindplane version to install                                                                                                                                                                                                                                                                                                         | `string` | `"1.76.4"`                                            |    no    |
| flog_version                           | The Flog version to install                                                                                                                                                                                                                                                                                                              | `string` | `"0.4.4"`                                             |    no    |
| log_analytics_retention                | The value in days to retain logs in a Log Analytics enabled bucket, available to query through BigQuery                                                                                                                                                                                                                                  | `string` | `"365"`                                               |    no    |
| log_router_filter_exclude_from_default | The log filter to mitigate cost by excluding logs from Cloud Logging storage in the ingestion project. See https://cloud.google.com/logging/docs/view/building-queries                                                                                                                                                                   | `string` | `""`                                                  |    no    |
| log_router_filter_include_for_gcp      | The log filter to match which logs are routed for analysis on GCP. See https://cloud.google.com/logging/docs/view/building-queries                                                                                                                                                                                                       | `string` | `"log_id(\"cloudaudit.googleapis.com/activity\")"`    |    no    |
| log_router_filter_pubsub_to_secops     | The log filter to match which logs are routed to SecOps through a HTTPS_PUSH_GOOGLE_CLOUD_PUBSUB feed. See https://cloud.google.com/logging/docs/view/building-queries for more information on building queries, and https://cloud.google.com/chronicle/docs/reference/feed-management-api#pubsub for more information on types of feeds | `string` | `"labels.\"log.file.path\"=\"/var/log/apache.json\""` |    no    |
| log_router_filter_storage_to_secops    | The log filter to match which logs are routed to SecOps through a GOOGLE_CLOUD_STORAGE_V2 feed. See https://cloud.google.com/logging/docs/view/building-queries for more information on building queries, and https://cloud.google.com/chronicle/docs/reference/feed-management-api#gc-storage-v2 for more information on types of feeds | `string` | `"log_id(\"cloudaudit.googleapis.com/activity\")"`    |    no    |
| log_router_parent_resource_name        | The name of the folder or organization for the log export. This must not be set when the log_router_parent_type is set to 'project'.                                                                                                                                                                                                     | `string` | `null`                                                |    no    |
| log_router_parent_resource_type        | The parent node for the Log Router resource.                                                                                                                                                                                                                                                                                             | `string` | `"project"`                                           |    no    |
| network_ip_range                       | The CIDR range for the network                                                                                                                                                                                                                                                                                                           | `string` | `"10.0.0.0/24"`                                       |    no    |
| platformlogs_dataset_name              | The name of the Linked BigQuery Dataset used to query against Log Analytics buckets from the BigQuery interface                                                                                                                                                                                                                          | `string` | `"platform_logs"`                                     |    no    |
| project_id                             | The GCP project ID where ingestion resources are created. By default, all IAC resources are created here, unless `var.feeds_project_id` or `var.analysis_project_id` are set                                                                                                                                                             | `string` | n/a                                                   |   yes    |
| region                                 | The GCP region where ingestion resources are created                                                                                                                                                                                                                                                                                     | `string` | n/a                                                   |   yes    |
| secops_pubsub_feed_endpoint            | The endpoint generated on SecOps after creating a feed with feedsourcetype HTTPS_PUSH_GOOGLE_CLOUD_PUBSUB.                                                                                                                                                                                                                               | `string` | `""`                                                  |    no    |
| secops_storage_feed_sa                 | The service account used by SecOps to read from a GOOGLE_CLOUD_STORAGE_V2 feed. If this variable is left blank, no IAM policy is set on the bucket.                                                                                                                                                                                      | `string` | `""`                                                  |    no    |
| workload_project_id                    | Optionally, set this variable to a separate project ID for the workload/Bindplane infrastructure. If the variable is not set, these resources will be created in the project specified by `var.project_id`                                                                                                                               | `string` | `""`                                                  |    no    |
| workload_vm_image                      | The machine image of the VM running the Bindplane agent                                                                                                                                                                                                                                                                                  | `string` | `"debian-cloud/debian-12"`                            |    no    |
| workload_vm_name                       | The name of the VM running the Bindplane agent                                                                                                                                                                                                                                                                                           | `string` | `"workload-bindplane"`                                |    no    |
| workload_vm_type                       | The type of the VM running the Bindplane agent                                                                                                                                                                                                                                                                                           | `string` | `"e2-small"`                                          |    no    |

## Outputs

No outputs.

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
