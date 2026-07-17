# AGENTS.md

## Cursor Cloud specific instructions

This repository is Terraform Infrastructure-as-Code (no long-running application/service to
start). There are five independent Terraform configurations, each with its own state:

- `.` (repo root) — a single EC2 instance (`aws_instance.main`).
- `eks/` — full EKS cluster + IAM roles + node group (uses `import` blocks, needs Terraform >= 1.5).
- `eks/cluster/`, `eks/addons/`, `eks/nodegroup/` — the per-stage configs used by the `eks.yml` CI pipeline.

### Tooling
- `terraform` (v1.15.x) and `aws` CLI v2 are installed as system binaries. The CI (`.github/workflows/*.yml`) pins Terraform 1.5.0; the installed 1.15.x is backward compatible for `init`/`fmt`/`validate`.
- Provider plugins live in gitignored `.terraform/` dirs and are fetched by `terraform init`. The startup update script runs `terraform init` in every config dir, so plugins are already present for future agents.

### Lint / validate / plan / apply
Run these from the relevant config directory (or with `-chdir=<dir>`):
- Lint: `terraform fmt -check` (CI runs this at the repo root only, non-recursive). Note: `terraform fmt -check -recursive` currently reports `eks/addons/main.tf` and `eks/cluster/main.tf` as unformatted — this is a pre-existing style nit, not a setup problem.
- Validate: `terraform validate` (works fully offline after `init`; validates config against the AWS provider schema).
- `terraform plan` / `terraform apply` **require real AWS credentials** — the AWS provider calls STS `GetCallerIdentity` during plan, so plan fails without valid credentials even for create-only configs. These commands also create/read real, billable AWS resources. Do not run them unless the user provides AWS credentials (`AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY`, region `us-east-2`) and explicitly asks to deploy.

### Reinstalling tooling (only if the binaries are missing)
- Terraform: HashiCorp apt repo → `apt-get install terraform`.
- AWS CLI v2: official `awscli-exe-linux-x86_64.zip` installer.
