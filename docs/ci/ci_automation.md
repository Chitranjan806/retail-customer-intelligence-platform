# Continuous Integration and Pipeline Automation

## Objective

Automate the dbt transformation pipeline and data quality
validation using GitHub Actions.

## Implementation

- Dedicated Snowflake CI service account and RBAC.
- Encrypted RSA key-pair authentication.
- Environment-scoped GitHub Secrets.
- Isolated CI_STAGING and CI_MARTS schemas.
- Automated builds on pushes to the master branch.
- Manual workflow execution support.
- Automatic credential cleanup.

## Validation

- 8 dbt models.
- 1 seed table.
- 74 automated data quality tests.
- Successful GitHub Actions pipeline execution.

## Limitations

- CI and the main environment share Snowflake compute resources.
- Automated production deployment is not yet configured.

## Execution Results

![Successful CI Pipeline](../../assets/ci/github_actions_success.png)