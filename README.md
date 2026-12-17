# AWS ECS Fargate Deployment Using Terraform



**Infrastructure as Code | AWS Networking | Container Orchestration | Cloud Automation**

## Project Overview

This project demonstrates the provisioning and deployment of a containerized Flask application on **AWS ECS Fargate using Terraform**.

The infrastructure is organized into reusable Terraform modules and follows a public-private subnet architecture. An internet-facing Application Load Balancer (ALB) routes incoming HTTP requests to Flask containers running on ECS Fargate in private subnets.

The project covers infrastructure provisioning, container deployment, network security, application health monitoring and troubleshooting.

## Architecture

![AWS ECS Fargate Architecture](architecture/architecture.jpg)

### Architecture Components

| Component | Responsibility |
|---|---|
| AWS VPC | Isolated networking environment |
| Public Subnets | Host the Application Load Balancer |
| Private Subnets | Host ECS Fargate application tasks |
| Internet Gateway | Provides internet connectivity to public subnets |
| NAT Gateway | Enables outbound internet access from private subnets |
| Application Load Balancer | Distributes incoming HTTP traffic |
| ECS Cluster | Manages containerized application workloads |
| AWS Fargate | Runs containers without managing EC2 instances |
| IAM Execution Role | Allows ECS tasks to retrieve images and publish logs |
| CloudWatch Logs | Collects application container logs |
| Docker Hub | Hosts the Flask application image |

### Application Traffic Flow

1. A user sends an HTTP request to the Application Load Balancer.
2. The ALB receives traffic through its public subnets.
3. The ALB forwards requests to the ECS task's private IP address.
4. ECS Fargate runs the Flask application inside a Docker container.
5. The application responds through the ALB.
6. The ALB periodically checks the application's `/health` endpoint.
7. Container logs are forwarded to Amazon CloudWatch.

## Technology Stack

- **Cloud Platform:** AWS
- **Infrastructure as Code:** Terraform
- **Containerization:** Docker
- **Container Orchestration:** Amazon ECS
- **Compute:** AWS Fargate
- **Networking:** VPC, Public Subnets, Private Subnets, Internet Gateway, NAT Gateway
- **Load Balancing:** Application Load Balancer
- **Security:** IAM Roles, Security Groups
- **Monitoring:** Amazon CloudWatch Logs
- **Application:** Python, Flask
- **Container Registry:** Docker Hub

## Terraform Module Structure

The infrastructure is separated into reusable Terraform modules.

```text
aws-ecs-fargate-terraform/
│
├── modules/
│   ├── vpc/
│   │   ├── main.tf
│   │   ├── variable.tf
│   │   └── output.tf
│   │
│   ├── alb/
│   │   ├── main.tf
│   │   ├── variable.tf
│   │   └── output.tf
│   │
│   └── ecs/
│       ├── main.tf
│       ├── variable.tf
│       └── output.tf
│
├── architecture/
├── screenshots/
│
├── main.tf
├── variable.tf
├── output.tf
├── terraform.tfvars.example
├── .gitignore
├── .terraform.lock.hcl
└── README.md
```

### Module Responsibilities

**1. VPC Module**
- Creates a custom VPC.
- Provisions two public and two private subnets across two Availability Zones.
- Configures Internet Gateway and NAT Gateway.
- Creates route tables and subnet associations.
- Configures separate security groups for ALB and ECS.

**2. ALB Module**
- Provisions an internet-facing Application Load Balancer.
- Creates an HTTP listener on port 80.
- Configures a target group using IP-based target registration.
- Configures application health checks on `/health`.

**3. ECS Module**
- Creates an ECS cluster.
- Defines a Fargate task definition.
- Configures Docker container deployment.
- Creates an ECS service.
- Integrates the ECS service with the ALB target group.
- Configures CloudWatch logging.

## Networking and Security Design

- ALB is deployed in public subnets.
- ECS Fargate tasks run in private subnets.
- ALB security group allows inbound HTTP traffic on port 80.
- ECS security group allows inbound application traffic on port 5000 only from the ALB security group.
- Private subnet outbound internet access is provided through a NAT Gateway.
- ECS tasks use an IAM execution role to retrieve container images and publish logs.

## Deployment Configuration

| Configuration | Value |
|---|---|
| AWS Region | ap-south-1 (Mumbai) |
| VPC CIDR | 10.0.0.0/16 |
| Public Subnets | 10.0.1.0/24, 10.0.2.0/24 |
| Private Subnets | 10.0.11.0/24, 10.0.12.0/24 |
| Availability Zones | ap-south-1a, ap-south-1b |
| ECS Launch Type | Fargate |
| Container Port | 5000 |
| ALB Listener Port | 80 |
| Health Check Path | /health |
| Desired ECS Task Count | 1 |

## Prerequisites

- AWS account
- AWS CLI configured with appropriate permissions
- Terraform installed
- Docker installed
- Docker Hub account
- Git installed

## Deployment Instructions

**1. Clone the repository**

```bash
git clone https://github.com/Kalyanaramansri/aws-ecs-fargate-terraform.git

cd aws-ecs-fargate-terraform
```

**2. Initialize Terraform**

```bash
terraform init
```

**3. Configure project variables**

Create a local `terraform.tfvars` file using the example:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Review the variable values and update the container image if required.

**4. Format and validate**

```bash
terraform fmt -recursive
terraform validate
```

**5. Review the deployment plan**

```bash
terraform plan
```

**6. Provision the infrastructure**

```bash
terraform apply
```

Review the plan and confirm the deployment.

**7. Retrieve infrastructure outputs**

```bash
terraform output
```

Use the ALB DNS output to access the application.

## Application Health Verification

The Flask application exposes a dedicated health endpoint:

```http
GET /health
```

Expected response:

```json
{
  "status": "healthy"
}
```

Verify the application through the ALB:

```bash
curl -i http://<ALB-DNS-NAME>/health
```

Expected HTTP response:

```text
HTTP/1.1 200 OK
```

## Troubleshooting and Problem Resolution

During deployment, the ALB target group initially reported an unhealthy target because the Flask application did not implement the configured `/health` endpoint.

**Root Cause:** The application returned HTTP 404 for the configured health-check path.

**Resolution:**

1. Inspected the container image to examine the Flask application.
2. Identified the missing health-check route.
3. Added the `/health` endpoint to the Flask application.
4. Rebuilt the Docker image.
5. Published the updated image to Docker Hub.
6. Triggered a new ECS deployment using the AWS CLI.
7. Verified that the new ECS target became healthy.

This demonstrated application-level troubleshooting across Docker, ECS and Application Load Balancer integration.

## Deployment Evidence

### 1. AWS VPC and Networking

![VPC Resource Map](screenshots/vpc_resource_map.png)

### 2. ECS Cluster

![ECS Cluster](screenshots/ecs_cluster.png)

### 3. ECS and Application Load Balancer

![ECS ALB](screenshots/ecs_alb.png)

### 4. ALB Target Group Health

![ALB Target Group](screenshots/alb_target_group.png)

### 5. Application Health Verification

![Application Health Status](screenshots/health_status.png)

### 6. Deployed Flask Application

![Flask Application](screenshots/application.png)

## Key Learning Outcomes

- Designed AWS networking using public and private subnets.
- Implemented reusable Terraform modules.
- Configured infrastructure dependencies using Terraform module outputs.
- Deployed containerized workloads using ECS Fargate.
- Integrated ECS services with an Application Load Balancer.
- Applied security group rules for controlled application traffic.
- Configured IAM execution roles and CloudWatch logging.
- Diagnosed and resolved ALB health-check failures.
- Performed application redeployment using AWS CLI.

## Infrastructure Cleanup

To avoid unnecessary AWS charges, destroy the provisioned infrastructure after testing:

```bash
terraform destroy
```

Review the destruction plan and confirm only when you intend to remove the resources.

**Note:** The AWS infrastructure used for this demonstration was deployed and tested successfully. The resources were subsequently destroyed to avoid ongoing infrastructure charges. The repository contains the Terraform configuration and deployment evidence; the live application endpoint is therefore not guaranteed to remain available.

---

## Author

**Kalyan Araman S**

- GitHub: https://github.com/Kalyanaramansri
- LinkedIn: https://www.linkedin.com/in/kalyanaramansri-cloud
- Portfolio: https://kalyanaramansri-cloud-devops-portfolio.vercel.app

**Focus Areas:** AWS Cloud Engineering | DevOps | Infrastructure as Code | Containerization | Cloud Automation
