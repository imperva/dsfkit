variable "additional_tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}

variable "deployment_name" {
  type        = string
  default     = "imperva-dsf"
  description = "Deployment name for some of the created resources. Note that when running the deployment with a custom 'deployment_name' variable, you should ensure that the corresponding condition in the AWS permissions of the user who runs the deployment reflects the new custom variable."
}

variable "enable_sonar" {
  type        = bool
  default     = true
  description = "Provision DSF Hub and Agentless Gateways (formerly Sonar). To provision only a DSF Hub, set agentless_gw_count to 0."
}

variable "enable_dam" {
  type        = bool
  default     = true
  description = "Provision DAM MX and Agent Gateways"
}

variable "enable_dra" {
  type        = bool
  default     = true
  description = "Provision DRA Admin and Analytics"
}

variable "enable_ciphertrust" {
  type        = bool
  default     = true
  description = "Provision CipherTrust Manager"
}

variable "agentless_gw_count" {
  type        = number
  default     = 1
  description = "Number of Agentless Gateways. Provisioning Agentless Gateways requires the enable_sonar variable to be set to 'true'."
}

variable "agent_gw_count" {
  type        = number
  default     = 2 # Minimum count for a cluster
  description = "Number of Agent Gateways. Provisioning Agent Gateways requires the enable_dam variable to be set to 'true'."
}

variable "dra_analytics_count" {
  type        = number
  default     = 1
  description = "Number of DRA Analytics servers. Provisioning Analytics servers requires the enable_dra variable to be set to 'true'."
}

variable "ciphertrust_manager_count" {
  type        = number
  default     = 2 # Minimum count for a cluster
  description = "Number of CipherTrust Manager servers. If more than one server is specified, they will be configured as a cluster. Provisioning CipherTrust Manager servers requires the enable_ciphertrust variable to be set to 'true'."
}

variable "password" {
  sensitive   = true
  type        = string
  default     = null # Random
  description = "Password for all users and components including internal communication (DRA instances, Agent and Agentless Gateways, MX and Hub) and also to MX, DSF Hub and CipherTrust Manager web console (Randomly generated if not set)"

  validation {
    condition     = var.password == null || try(length(var.password) >= 8 && length(var.password) <= 14, false)
    error_message = "Password must be 8-14 characters long"
  }

  validation {
    condition     = var.password == null || can(regex("[A-Z]", var.password))
    error_message = "Password must contain at least one uppercase letter"
  }

  validation {
    condition     = var.password == null || can(regex("[a-z]", var.password))
    error_message = "Password must contain at least one lowercase letter"
  }

  validation {
    condition     = var.password == null || can(regex("\\d", var.password))
    error_message = "Password must contain at least one digit"
  }

  validation {
    condition     = var.password == null || can(regex("[*+=#%^:/~.,\\[\\]_]", var.password))
    error_message = "Password must contain at least one of the following special characters: *+=#%^:/~.,[]_"
  }
}

##############################
#### networking variables ####
##############################
variable "web_console_cidr" {
  type        = list(string)
  default     = ["0.0.0.0/0"]
  description = "DSF Hub, MX, DRA Admin and CipherTrust Manager web consoles IPs range. Specify IPs in the following format - [\"x.x.x.x/x\", \"y.y.y.y/y\"]. The default configuration opens the DSF Hub web console as a public website. It is recommended to specify a more restricted IP and CIDR range."
}

variable "workstation_cidr" {
  type        = list(string)
  default     = null
  description = "IP ranges from which SSH/API access will be allowed to setup the deployment. If not set, the subnet (x.x.x.0/24) of the public IP of the computer where the Terraform is run is used. Format - [\"x.x.x.x/x\", \"y.y.y.y/y\"]"
}

variable "allowed_ssh_cidrs" {
  type        = list(string)
  description = "IP ranges from which SSH access to the deployed DSF nodes will be allowed"
  default     = []
}

variable "vpc_ip_range" {
  type        = string
  default     = "10.0.0.0/16"
  description = "VPC cidr range"
}

variable "private_subnets" {
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
  description = "VPC private subnet cidr range"
}

variable "public_subnets" {
  type        = list(string)
  default     = ["10.0.101.0/24", "10.0.102.0/24"]
  description = "VPC public subnet cidr range"
}

variable "subnet_ids" {
  type = object({
    hub_subnet_id                 = string
    hub_dr_subnet_id              = string
    agentless_gw_subnet_id        = string
    agentless_gw_dr_subnet_id     = string
    mx_subnet_id                  = string
    agent_gw_subnet_id            = string
    dra_admin_subnet_id           = string
    dra_analytics_subnet_id       = string
    ciphertrust_manager_subnet_id = string
    cte_ddc_agent_subnet_id       = string
    db_subnet_ids                 = list(string)
  })
  default     = null
  description = "The IDs of existing subnets to deploy resources in. Keep empty if you wish to provision new VPC and subnets. db_subnet_ids can be an empty list only if no databases should be provisioned"
  validation {
    condition     = var.subnet_ids == null || try(var.subnet_ids.hub_subnet_id != null && var.subnet_ids.hub_dr_subnet_id != null && var.subnet_ids.agentless_gw_subnet_id != null && var.subnet_ids.agentless_gw_dr_subnet_id != null && var.subnet_ids.mx_subnet_id != null && var.subnet_ids.agent_gw_subnet_id != null && var.subnet_ids.dra_admin_subnet_id != null && var.subnet_ids.dra_analytics_subnet_id != null && var.subnet_ids.ciphertrust_manager_subnet_id != null && var.subnet_ids.cte_ddc_agent_subnet_id != null && var.subnet_ids.db_subnet_ids != null, false)
    error_message = "Value must either be null or specified for all"
  }
  validation {
    condition     = var.subnet_ids == null || try(alltrue([for subnet_id in values({ for k, v in var.subnet_ids : k => v if k != "db_subnet_ids" }) : length(subnet_id) >= 15 && substr(subnet_id, 0, 7) == "subnet-"]), false)
    error_message = "Subnet id is invalid. Must be subnet-********"
  }
}

##############################
####    DAM variables     ####
##############################

variable "dam_version" {
  type        = string
  description = "The DAM version to install"
  default     = "14.19.1.160"
  validation {
    condition     = can(regex("^(\\d{1,2}\\.){3}\\d{1,3}$", var.dam_version))
    error_message = "Version must be in the format dd.dd.dd.dd where each dd is a number between 1-99 (e.g 14.10.1.10)"
  }
}

variable "dam_license" {
  description = <<EOF
  DAM license information. Must be one of the following:
  1. Activation code (xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx)
  2. License file path (Make sure it allows AWS DAM models (AV2500/AV6500))
  EOF
  type        = string
  default     = null
}

variable "large_scale_mode" {
  type = object({
    mx       = bool
    agent_gw = bool
  })
  description = "DAM large scale mode"
  validation {
    condition     = var.large_scale_mode.mx == false || var.large_scale_mode.agent_gw == true
    error_message = "MX large scale mode requires setting large scale mode in the Agentless Gateway as well"
  }
  default = {
    mx       = false
    agent_gw = false
  }
}

variable "mx_ebs_details" {
  type = object({
    volume_size = number
    volume_type = string
    encrypted   = optional(bool, true)
  })
  description = "MX compute instance volume attributes"
  default = {
    volume_size = 160
    volume_type = "gp2"
    encrypted   = true
  }
}

variable "agent_gw_ebs_details" {
  type = object({
    volume_size = number
    volume_type = string
    encrypted   = optional(bool, true)
  })
  description = "Agent Gateway compute instance volume attributes"
  default = {
    volume_size = 160
    volume_type = "gp2"
    encrypted   = true
  }
}

variable "simulation_db_types_for_agent" {
  type        = list(string)
  default     = ["MySql"]
  description = "Types of databases to provision on EC2 with an Agent for simulation purposes. Available types are: 'PostgreSql', 'MySql' and 'MariaDB'. Note: agents won't be created for clusterless dam deployments (Less than 2 Agent Gateways)"
  validation {
    condition = alltrue([
      for db_type in var.simulation_db_types_for_agent : contains(["PostgreSql", "MySql", "MariaDB"], db_type)
    ])
    error_message = "Value must be a subset of: ['PostgreSql', 'MySql', 'MariaDB']"
  }
}

variable "agent_source_os" {
  type        = string
  default     = "Ubuntu"
  description = "Agent OS type"
}

variable "dam_agent_installation_location" {
  type = object({
    s3_bucket = string
    s3_region = string
    s3_prefix = string
    s3_object = string
  })
  default = null
}

##############################
####    Sonar variables   ####
##############################

variable "sonar_version" {
  type        = string
  default     = "4.17"
  description = "The Sonar version to install. Supported versions are: 4.11 and up. Both long and short version formats are supported, for example, 4.12.0.10 or 4.12. The short format maps to the latest patch."
  validation {
    condition     = !startswith(var.sonar_version, "4.9.") && !startswith(var.sonar_version, "4.10.")
    error_message = "The sonar_version value must be 4.11 or higher"
  }
}

variable "tarball_location" {
  type = object({
    s3_bucket = string
    s3_region = string
    s3_key    = string
  })
  description = "S3 bucket location of the DSF installation software. s3_key is the full path to the tarball file within the bucket, for example, 'prefix/jsonar-x.y.z.w.u.tar.gz'"
  default     = null
}

variable "hub_hadr" {
  type        = bool
  default     = false
  description = "Provisions a High Availability and Disaster Recovery node for the DSF Hub"
}

variable "agentless_gw_hadr" {
  type        = bool
  default     = false
  description = "Provisions a High Availability and Disaster Recovery node for the Agentless Gateway"
}

variable "hub_instance_type" {
  type        = string
  default     = "r6i.4xlarge"
  description = "Ec2 instance type for the DSF Hub"
}

variable "agentless_gw_instance_type" {
  type        = string
  default     = "r6i.2xlarge"
  description = "Ec2 instance type for the Agentless Gateway"
}

variable "hub_ebs_details" {
  type = object({
    disk_size        = number
    provisioned_iops = number
    throughput       = number
    encrypted        = optional(bool, true)
  })
  default = {
    disk_size        = 250
    provisioned_iops = 0
    throughput       = 125
    encrypted        = true
  }
  description = "DSF Hub compute instance volume attributes. More info in sizing doc - https://docs.imperva.com/bundle/v4.10-sonar-installation-and-setup-guide/page/78729.htm"
}

variable "agentless_gw_ebs_details" {
  type = object({
    disk_size        = number
    provisioned_iops = number
    throughput       = number
    encrypted        = optional(bool, true)
  })
  default = {
    disk_size        = 150
    provisioned_iops = 0
    throughput       = 125
    encrypted        = true
  }
  description = "DSF Agentless Gateway compute instance volume attributes. More info in sizing doc - https://docs.imperva.com/bundle/v4.10-sonar-installation-and-setup-guide/page/78729.htm"
}

variable "additional_install_parameters" {
  default     = ""
  description = "Additional params for installation tarball. More info in https://docs.imperva.com/bundle/v4.10-sonar-installation-and-setup-guide/page/80035.htm"
}

variable "simulation_db_types_for_agentless" {
  type        = list(string)
  default     = ["RDS MsSQL"]
  description = "Types of databases to provision and onboard to an Agentless Gateway for simulation purposes. Available types are: 'RDS MySQL', 'RDS PostgreSQL' and 'RDS MsSQL'. 'RDS MsSQL' includes simulation data."
  validation {
    condition = alltrue([
      for db_type in var.simulation_db_types_for_agentless : contains(["RDS MySQL", "RDS MsSQL", "RDS PostgreSQL"], db_type)
    ])
    error_message = "Value must be a subset of: ['RDS MySQL', 'RDS MsSQL', 'RDS PostgreSQL']"
  }
}

##############################
####    DRA variables     ####
##############################

variable "dra_version" {
  type        = string
  default     = "4.17"
  description = "The DRA version to install. Supported versions are 4.11.0.10 and up. Both long and short version formats are supported, for example, 4.11.0.10 or 4.11. The short format maps to the latest patch."
  validation {
    condition     = !startswith(var.dra_version, "4.10.") && !startswith(var.dra_version, "4.9.") && !startswith(var.dra_version, "4.8.") && !startswith(var.dra_version, "4.3.") && !startswith(var.dra_version, "4.2.") && !startswith(var.dra_version, "4.1.")
    error_message = "The dra_version value must be 4.11.0.10 or higher"
  }
}

variable "dra_admin_ebs_details" {
  type = object({
    volume_size = number
    volume_type = string
    encrypted   = optional(bool, true)
  })
  description = "DRA Admin compute instance volume attributes. More info in sizing doc - https://docs.imperva.com/bundle/v4.11-data-risk-analytics-installation-guide/page/69846.htm"
  default = {
    volume_size = 260
    volume_type = "gp3"
    encrypted   = true
  }
}

variable "dra_analytics_ebs_details" {
  type = object({
    volume_size = number
    volume_type = string
    encrypted   = optional(bool, true)
  })
  description = "DRA Analytics compute instance volume attributes. More info in sizing doc - https://docs.imperva.com/bundle/v4.11-data-risk-analytics-installation-guide/page/69846.htm"
  default = {
    volume_size = 1010
    volume_type = "gp3"
    encrypted   = true
  }
}

###############################
#### CipherTrust variables ####
###############################

variable "ciphertrust_manager_version" {
  type        = string
  default     = "2.22"
  description = "The CipherTrust Manager version from AWS marketplace to install. Supported versions are: 2.19 and up."
  validation {
    condition     = can(regex("^\\d{1,2}\\.\\d{1,3}$", var.ciphertrust_manager_version))
    error_message = "Version must be in the format dd.dd where each dd is a number between 1-99 (e.g 2.20)"
  }
  validation {
    condition     = split(".", var.ciphertrust_manager_version)[0] == "2"
    error_message = "CipherTrust Manager version not supported."
  }
}

variable "ciphertrust_manager_ami_id" {
  type        = string
  description = "Ciphertrust Manager AMI id. If set to null, the AMI will be taken from AWS marketplace according to 'ciphertrust_manager_version' variable."
  default     = null
}

variable "ciphertrust_manager_ebs_details" {
  type = object({
    volume_size = number
    volume_type = string
    iops        = number
    encrypted   = optional(bool, true)
  })
  description = "CipherTrust Manager compute instance volume attributes"
  default = {
    volume_size = 300
    volume_type = "gp3"
    iops        = 3000
    encrypted   = true
  }
}

variable "cte_ddc_agent_ebs_details" {
  type = object({
    volume_size = number
    volume_type = string
    iops        = number
    encrypted   = optional(bool, true)
  })
  description = "CTE and/or DDC agent compute instance volume attributes"
  default = {
    volume_size = 30
    volume_type = "gp3"
    iops        = 3000
    encrypted   = true
  }
}

variable "cte_ddc_agents_linux_rhel_version" {
  type        = string
  default     = "8"
  description = "RHEL major version of the CTE and/or DDC agent linux servers, available versions are: ['8', '9']. The Linux installation files must match this version."
  validation {
    condition     = contains(["8", "9"], var.cte_ddc_agents_linux_rhel_version)
    error_message = "Valid values for cte_ddc_agents_linux_rhel_version are: '8', '9'"
  }
}

variable "cte_agent_linux_installation_file" {
  type        = string
  description = "Path to the CTE agent linux (RHEL 8 or 9, according to cte_ddc_agents_linux_rhel_version) installation file"
  default     = null
}

variable "ddc_agent_linux_installation_file" {
  type        = string
  description = "Path to the DDC agent linux (RHEL 8 or 9, according to cte_ddc_agents_linux_rhel_version) installation file"
  default     = null
}

variable "cte_agent_windows_installation_file" {
  type        = string
  description = "Path to the CTE agent windows installation file"
  default     = null
}

variable "ddc_agent_windows_installation_file" {
  type        = string
  description = "Path to the DDC agent windows installation file"
  default     = null
}

variable "cte_ddc_agents_linux_count" {
  type        = number
  default     = 0
  description = "Number of CTE and/or DDC agent linux servers. Provisioning CTE and/or DDC agent servers requires the enable_ciphertrust variable to be set to 'true'."
}

variable "cte_agents_linux_count" {
  type        = number
  default     = 0
  description = "Number of CTE agent linux servers. Provisioning CTE and/or DDC agent servers requires the enable_ciphertrust variable to be set to 'true'."
}

variable "ddc_agents_linux_count" {
  type        = number
  default     = 0
  description = "Number of DDC agent linux servers. Provisioning CTE and/or DDC agent servers requires the enable_ciphertrust variable to be set to 'true'."
}

variable "cte_ddc_agents_windows_count" {
  type        = number
  default     = 0
  description = "Number of CTE and/or DDC agent windows servers. Provisioning CTE and/or DDC agent servers requires the enable_ciphertrust variable to be set to 'true'."
}

variable "cte_agents_windows_count" {
  type        = number
  default     = 0
  description = "Number of CTE agent windows servers. Provisioning CTE and/or DDC agent servers requires the enable_ciphertrust variable to be set to 'true'."
}

variable "ddc_agents_windows_count" {
  type        = number
  default     = 0
  description = "Number of DDC agent windows servers. Provisioning CTE and/or DDC agent servers requires the enable_ciphertrust variable to be set to 'true'."
}

variable "create_fam_classification_integration_resources" {
  type        = bool
  default     = false
  description = "Whether to create the AWS S3 and SQS resources required for FAM classification integration between Hub and CipherTrust."
}

##############################
####    DNS variables     ####
##############################

variable "dns_zone_domain" {
  type        = string
  default     = null
  description = "DNS zone domain for creating CNAME records for public instances (e.g., 'dns.example.com'). When set, outputs include the DNS records to create. Customers should leave this null."
}

variable "dns_route53_role_arn" {
  type        = string
  default     = null
  description = "IAM role ARN for cross-account Route53 access. When set along with dns_zone_domain and dns_route53_zone_id, CNAME records are automatically created in Route53."
}

variable "dns_route53_zone_id" {
  type        = string
  default     = null
  description = "Route53 hosted zone ID for the dns_zone_domain. Required for auto-creating CNAME records."
}

variable "instance_profile_name" {
  type        = string
  default     = null
  description = "Name of an existing IAM instance profile to attach to the DSF nodes (DSF Hub, Agentless Gateway, MX, Agent Gateway, DRA). If null, an IAM role and an instance profile are created for each node, which requires permissions to create IAM roles. The profile's role must have the permissions of all these nodes, see the README. The simulation databases still create IAM resources, so to deploy without permissions to create them, also set simulation_db_types_for_agent and simulation_db_types_for_agentless to []."
}

variable "dam_kms_key_arn" {
  type        = string
  default     = null
  description = "ARN of an existing KMS key for encrypting the MX and Agent Gateway passwords in the instances' user data. It must be a symmetric key in the deployment region. If null, a new key is created for each node, which requires permissions to create KMS keys. When instance_profile_name is set, its role must be allowed to decrypt (kms:Decrypt) with this key, otherwise the MX and Agent Gateways never become ready."
}

variable "manage_vpc_default_resources" {
  type        = bool
  default     = true
  description = "Whether the created VPC's default security group, network ACL and route table are tagged and managed by Terraform. Set to false when the deploying AWS user may only tag resources it creates."
}
