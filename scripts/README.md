# Scripts

Helper scripts for working with the AWS resources in this project.

## `check-ec2-instances.sh`

Lists EC2 instances in your AWS account. By default it shows only **running**
instances in your default region.

### Requirements

- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html), configured with credentials
  (`aws configure`, or `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` env vars).
- [`jq`](https://jqlang.github.io/jq/) for JSON parsing.

### Usage

```bash
./scripts/check-ec2-instances.sh [options]
```

| Option | Description |
|---|---|
| `-r REGION` | Region to query (default: `AWS_REGION` / `AWS_DEFAULT_REGION`, else `us-east-2`) |
| `-a` | Query all enabled regions in the account (overrides `-r`) |
| `-s STATE` | Filter by state: `running` (default), `stopped`, `pending`, `stopping`, `terminated`, or `all` |
| `-o FORMAT` | Output format: `table` (default) or `json` |
| `-h` | Show help |

### Examples

```bash
# Running instances in your default region (table)
./scripts/check-ec2-instances.sh

# Running instances in a specific region
./scripts/check-ec2-instances.sh -r us-west-2

# Running instances across every enabled region
./scripts/check-ec2-instances.sh -a

# Instances in any state, all regions
./scripts/check-ec2-instances.sh -s all -a

# Raw JSON (useful for piping into other tools)
./scripts/check-ec2-instances.sh -o json
```

The table output includes: region, instance ID, `Name` tag, instance type,
state, public IP, private IP, availability zone, and launch time.
