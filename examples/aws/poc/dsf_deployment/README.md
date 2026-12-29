# DSF Deployment example
[![GitHub tag](https://img.shields.io/github/v/tag/imperva/dsfkit.svg)](https://github.com/imperva/dsfkit/tags)

This example provides a full DSF (Data Security Fabric) deployment with DSF Hub, Agentless Gateways, DAM (Database Activity Monitoring), DRA (Data Risk Analytics) and Agent and Agentless audit sources, and also deploys CipherTrust Manager and CipherTrust Transparent Encryption (CTE) and/or Data Discovery and Classification (DDC) agents.

## Modularity
The deployment is modular and allows users to deploy one or more of the following modules:

1. New VPC
2. Sonar
   - DSF Hub
   - DSF Hub DR HADR (High Availability Disaster Recovery) node
   - Agentless Gateways
   - Agentless Gateways DR HADR (High Availability Disaster Recovery) nodes
3. DAM
   - MX
   - Agent Gateways
4. DRA
   - Admin server
   - Analytics servers
5. Audit sources
   - Agent audit sources (EC2 instances)
   - Agentless audit sources (RDS instances)
6. CipherTrust Manager
7. CipherTrust Transparent Encryption (CTE) and/or Data Discovery and Classification (DDC) Agents
8. FAM classification integration resources (disabled by default)


### Deploying Specific Modules

To deploy specific modules, you can customize the deployment by setting the corresponding variables in your Terraform configuration. Here are the instructions to deploy the following specific modules:

#### 1. DAM Only Deployment

To deploy only the DAM module, set the following variables in your Terraform configuration:
```
enable_dam = true
enable_sonar = false
enable_dra = false
enable_ciphertrust = false
```

This configuration will enable the DAM module while disabling the DSF Hub, DRA and CipherTrust modules.

#### 2. DRA Only Deployment

To deploy only the DRA module, set the following variables in your Terraform configuration:
```
enable_dam = false
enable_sonar = false
enable_dra = true
enable_ciphertrust = false
```

This configuration will enable the DRA module while disabling the DSF Hub, DAM and CipherTrust modules.

#### 3. Sonar Only Deployment

To deploy only the Sonar module, set the following variables in your Terraform configuration:
```
enable_dam = false
enable_sonar = true
enable_dra = false
enable_ciphertrust = false
```

This configuration will enable the Sonar module, including the DSF Hub, while disabling the DAM, DRA and CipherTrust modules.

#### 4. CipherTrust Only Deployment

To deploy only the CipherTrust module, set the following variables in your Terraform configuration:
```
enable_dam = false
enable_sonar = false
enable_dra = false
enable_ciphertrust = true
```

This configuration will enable the CipherTrust module, including the CipherTrust Manager and the CTE and/or DDC agents, while disabling the DAM, DRA and Sonar modules.

Feel free to customize your deployment by setting the appropriate variables based on your requirements.

## Variables
Several variables in the `variables.tf` file are important for configuring the deployment. The following variables dictate the deployment content and should be paid more attention to:

### Sub-Products
- `enable_sonar`: Enable Sonar sub-product
- `enable_dam`: Enable DAM sub-product
- `enable_dra`: Enable DRA sub-product
- `enable_ciphertrust`: Enable CipherTrust sub-product
- `create_fam_classification_integration_resources`: Create FAM classification integration resources (disabled by default)

### Server Count
- `dra_analytics_count`: Number of DRA Analytics servers
- `agentless_gw_count`: Number of Agentless Gateways
- `agent_gw_count`: Number of Agent Gateways
- `ciphertrust_manager_count`: Number of CipherTrust Manager servers (if more than one, configured as a cluster)
- `cte_ddc_agents_linux_count`: Number of CTE-DDC agent Linux servers
- `cte_agents_linux_count`: Number of CTE agent Linux servers
- `ddc_agents_linux_count`: Number of DDC agent Linux servers
- `cte_ddc_agents_windows_count`: Number of CTE-DDC agent Windows servers
- `cte_agents_windows_count`: Number of CTE agent Windows servers
- `ddc_agents_windows_count`: Number of DDC agent Windows servers

### High Availability (HADR)
- `hub_hadr`: Enable DSF Hub High Availability Disaster Recovery (HADR)
- `agentless_gw_hadr`: Enable Agentless Gateway High Availability Disaster Recovery (HADR)

### Networking
- `subnet_ids`: IDs of the subnets for the deployment. If not specified, a new vpc is created.

### Audit Sources for Simulation Purposes
- `simulation_db_types_for_agentless`: Types of databases to provision and onboard to an Agentless Gateway
- `simulation_db_types_for_agent`: Types of databases to provision for Agent Gateways

### CTE / DDC Agents for Simulation Purposes

- `cte_ddc_agents_linux_rhel_version`: RHEL major version of the Linux agent servers, `8` (default) or `9`. The Linux installation files must match it.
- `cte_agent_linux_installation_file`: Local path to the CTE agent installation file for Linux (RHEL 8 or 9, according to `cte_ddc_agents_linux_rhel_version`).
- `ddc_agent_linux_installation_file`: Local path to the DDC agent installation file for Linux (RHEL 8 or 9, according to `cte_ddc_agents_linux_rhel_version`).
- `cte_agent_windows_installation_file`: Local path to the CTE agent installation file for Windows (Windows Server 2022).
- `ddc_agent_windows_installation_file`: Local path to the DDC agent installation file for Windows (Windows Server 2022).

Note: The installation files must reside on the local machine where the Terraform deployment is executed.

### DNS / CNAME Support (Optional)

This example supports optional DNS CNAME record management for public-facing instances via Route53. This is useful when direct AWS public IP/DNS access is blocked (e.g., by zScaler).

There are two modes of operation:

**Mode 1 — Manual (output only):** Set only `dns_zone_domain`. The deployment outputs will show the CNAME records you need to create manually in your DNS provider.
```hcl
dns_zone_domain = "dns.example.com"
```

**Mode 2 — Auto-create (Route53):** Set all three DNS variables. CNAME records are automatically created in Route53 using a cross-account IAM role.
```hcl
dns_zone_domain      = "dns.example.com"
dns_route53_role_arn = "arn:aws:iam::123456789012:role/Route53CrossAccountRole"
dns_route53_zone_id  = "Z0123456789ABCDEFGHIJ"
```

When DNS is configured, all outputs (SSH commands, web console URLs) will automatically use the DNS hostnames instead of the raw AWS public DNS names.

### Restricted AWS Permissions (Optional)

By default, the deployment creates IAM roles, instance profiles and KMS keys. If the deploying AWS user isn't allowed to create them, use existing ones:

- `instance_profile_name`: Name of an existing instance profile to attach to the DSF Hub, Agentless Gateways, MX, Agent Gateways and DRA servers.
- `dam_kms_key_arn`: ARN of an existing symmetric KMS key, in the deployment region, for encrypting the MX and Agent Gateway passwords in the instances' user data.
- `manage_vpc_default_resources`: Set to `false` if the user may only tag resources it creates. Relevant only when a new VPC is created.

```hcl
instance_profile_name             = "my-dsf-instance-profile"
dam_kms_key_arn                   = "arn:aws:kms:us-east-1:123456789012:key/1234abcd-12ab-34cd-56ef-1234567890ab"
manage_vpc_default_resources      = false
simulation_db_types_for_agent     = []
simulation_db_types_for_agentless = []
```

**The simulation databases must be disabled** as shown above. They create their own IAM roles and policies even when `instance_profile_name` is set, and onboarding an agentless database attaches a policy to the Agentless Gateway's role, which in this case is the existing role you provided. For the same reason, leave `create_fam_classification_integration_resources` disabled.

The same instance profile is attached to all the nodes, so its role must be assumable by `ec2.amazonaws.com` and have the permissions of every node you deploy:

| Nodes | Required permissions |
|---|---|
| DSF Hub, Agentless Gateway | `secretsmanager:GetSecretValue` on the deployment's secrets, `s3:GetObject` on the DSF installation bucket |
| MX | `ec2:DescribeInstances`, `kms:Decrypt` on the key |
| Agent Gateway | `kms:Decrypt` on the key, and the EC2, ELB, RDS and S3 actions listed in the samples |
| DRA Admin, DRA Analytics | `secretsmanager:GetSecretValue` on the deployment's secrets |

The secrets are created during the deployment and their names start with the deployment name, so grant access by prefix, for example `arn:aws:secretsmanager:*:123456789012:secret:imperva-dsf-*`. For the full lists, see the [DSF instances permissions samples](https://github.com/imperva/dsfkit/tree/1.7.37/dsf_instances_permissions_samples).

The deploying user needs `iam:GetInstanceProfile` on the instance profile, `iam:PassRole` on its role, and `kms:Encrypt` on the key.

If a permission is missing from the instance profile's role, `terraform plan` succeeds, but the deployment fails later, when the node doesn't become ready.

## Default Example
To perform the default deployment, run the following command:

```bash
terraform apply -auto-approve
```