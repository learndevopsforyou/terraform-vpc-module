# AWS VPC Terraform Module

This module creates an AWS VPC with public, private, and database subnets across
two availability zones. It also creates an internet gateway, a NAT gateway,
route tables, and subnet associations. Optionally, it peers the created VPC with
the AWS account's default VPC.

## Requirements

- Terraform
- An AWS provider configured by the calling Terraform configuration
- AWS credentials with permissions to manage VPC, subnet, gateway, route, and
  peering resources

## Usage

```hcl
module "vpc" {
  source = "./terrafrom-aws-vpc" # Adjust this path for your configuration.

  project_name = "expense"
  environment  = "dev"
  vpc_cidr     = "10.0.0.0/16"

  public_subnet_cidrs   = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs  = ["10.0.11.0/24", "10.0.12.0/24"]
  database_subnet_cidrs = ["10.0.21.0/24", "10.0.22.0/24"]

  common_tags = {
    Project     = "expense"
    Environment = "dev"
    Terraform   = "true"
  }

  is_peering_required = false
}
```

The module selects the first two available AWS availability zones in the
configured region. Each subnet CIDR list must contain exactly two CIDRs within
the VPC CIDR range.

## Inputs

| Name | Description | Default |
| --- | --- | --- |
| `project_name` | Project name used in resource names. | Required |
| `environment` | Environment name used in resource names. | Required |
| `vpc_cidr` | CIDR block for the VPC. | Required |
| `public_subnet_cidrs` | CIDRs for the two public subnets. | Required; exactly two |
| `private_subnet_cidrs` | CIDRs for the two private subnets. | Required; exactly two |
| `database_subnet_cidrs` | CIDRs for the two database subnets. | Required; exactly two |
| `enable_dns_hostnames` | Enable DNS hostnames in the VPC. | `true` |
| `common_tags` | Tags applied to supported resources across the module. | `{}` |
| `vpc_tags` | Additional VPC tags. | `{}` |
| `igw_tags` | Additional internet gateway tags. | `{}` |
| `public_subnet_tags` | Additional public subnet tags. | `{}` |
| `private_subnet_tags` | Additional private subnet tags. | `{}` |
| `database_subnet_tags` | Additional database subnet tags. | `{}` |
| `nat_gateway_tags` | Additional NAT gateway tags. | `{}` |
| `public_route_table_tags` | Additional public route table tags. | `{}` |
| `private_route_table_tags` | Additional private route table tags. | `{}` |
| `database_route_table_tags` | Additional database route table tags. | `{}` |
| `is_peering_required` | Peer this VPC with the account's default VPC and add routes in both VPCs. | `false` |
| `vpc_peering_tags` | Additional VPC peering connection tags. | `{}` |

## Resources and routing

- Public subnets route outbound internet traffic through the internet gateway.
- Private and database subnets route outbound traffic through the module's
  single NAT gateway in the first public subnet.
- When `is_peering_required` is `true`, the module creates a VPC peering
  connection with the account's default VPC. It adds routes to the module's
  three route tables and to the default VPC's main route table.

VPC peering requires non-overlapping CIDR ranges. The default VPC and its main
route table must exist in the same AWS region as the module's configured
provider.

## Outputs

| Name | Description |
| --- | --- |
| `azs_info` | Availability-zone data used by the module. |
| `subnets_info` | Public subnet resources. |
| `vpc_info` | Created VPC resource. |
| `aws_route_tables` | Route-table data for the default VPC's main route table. |

To expose a module output from the calling root configuration, declare a root
output, for example:

```hcl
output "vpc_info" {
  value = module.vpc.vpc_info
}
```
