# Terraform ECS Web App Project

## Purpose

This mini project demonstrates how to use Terraform to create a
**modular infrastructure** for hosting a dynamic web application on
**Amazon ECS (Elastic Container Service)**.\
The project includes containerizing the web app with Docker, pushing the
Docker image to **Amazon ECR (Elastic Container Registry)**, and
deploying the app on ECS.

------------------------------------------------------------------------

## Objectives

1.  **Terraform Module Creation** -- Learn how to create Terraform
    modules for modular infrastructure provisioning.\
2.  **Dockerization** -- Containerize a dynamic web application using
    Docker.\
3.  **Amazon ECR Configuration** -- Configure Terraform to create an
    Amazon ECR repository for storing Docker images.\
4.  **Amazon ECS Deployment** -- Use Terraform to provision an ECS
    cluster and deploy the Dockerized web app.

------------------------------------------------------------------------

## Step-by-Step Process

### Task 1: Dockerization of Web App

-   Create a dynamic web application using a technology of your choice
    (e.g., Node.js, Flask, Django).\
-   Write a `Dockerfile` to containerize the web application.\
-   Test the Docker image locally to ensure the web app runs
    successfully inside a container.

    ![App runs on localhost](./images/localhost_test.png)  

    To test the app locally;  

    i. Go to the app/ directory. The Dockerfile is inside the app/ folder.
    ```
    cd terraform-ecs-webapp/app
    ```
    ii. Build the Docker image. Run the docker build command and tag the image (e.g., ecs-webapp:latest):  
    ```
    docker build -t ecs-webapp:latest .
    ```
    `-t ecs-webapp:latest` → gives your image a name and tag.

    `.` → means “build using the Dockerfile in the current directory”.

    iii. Run the container. Now start a container from that image.  

    `docker run -d -p 8080:80 ecs-webapp:latest`  

    `-d` → runs container in the background (detached mode).

    `-p 8080:80` → maps your local port `8080` to the container’s port `80` (the port we exposed in the Dockerfile).  

    ![Docker run](./images/docker_image_run.png)  

    iv. Test in your browser or curl. Open a browser and go to:
    ```
    http://localhost:8080
    ```
    Or test via command line:
    ```
    curl http://localhost:8080
    ```
    ✅ You should see something like:
    ```
    <h1>Hello from ECS!</h1><p>Server time: 2025-09-29T08:20:11.123Z</p>
    ```
    v. Stop the container (when done) Find the container ID:  
    ```
    docker ps
    ```
    Then stop it:
    ```
    docker stop <container_id>

    ```
    If this works locally, then your Dockerfile and app are good to go.The next step will be to push the image to ECR so ECS can pull and run it in AWS

### Task 2: Terraform Module for Amazon ECR

-   Create a new directory for your Terraform project:

    ``` bash
    mkdir terraform-ecs-webapp
    cd terraform-ecs-webapp
    ```

-   Create a directory for the Amazon ECR module:

    ``` bash
    mkdir -p modules/ecr
    ```

-   Write the **ECR module configuration** (`modules/ecr/main.tf`) to
    create an Amazon ECR repository for storing Docker images.

### Task 3: Terraform Module for ECS

-   Create a directory for the ECS module:

    ``` bash
    mkdir -p modules/ecs
    ```

-   Write the **ECS module configuration** (`modules/ecs/main.tf`) to
    provision an ECS cluster and deploy the Dockerized web app.

### Task 4: Main Terraform Configuration

-   Create the main Terraform configuration file (`main.tf`) in the
    project directory.\

-   Use the ECR and ECS modules to create the infrastructure:

    ``` hcl
    module "ecr" {
      source          = "./modules/ecr"
      repository_name = "your-webapp-repo"
    }

    module "ecs" {
      source             = "./modules/ecs"
      ecr_repository_url = module.ecr.repository_url
      # Add other variables as needed
    }
    ```

### Task 5: Deployment

1.  Build the Docker image of your web app.\

2.  Push the Docker image to the Amazon ECR repository created by
    Terraform.\

3.  Run the following Terraform commands to deploy the ECS cluster and
    web app:

    ``` bash
    terraform init
    terraform apply
    ```

4.  Access the web app using the public IP or DNS of the ECS service.
![terraform_apply_success](./images/terraform_apply-auto-approve.png)
![container_service](./images/Container_service.png)
![ecs_public_dns](./images/ecs_public_dns.png)

------------------------------------------------------------------------

## Cleanup

Destroy the setup using `terraform destroy` to avoid a supprise billing from AWS.  
![Terraform destroy](./images/Terraform_cleanup.png)
![ECS deleted](./images/webapp_deleted.png)
![webapp removed](./images/ecs_service_stopped.png)

------------------------------------------------------------------------


## Instructions Recap

-   `mkdir terraform-ecs-webapp`\
-   `cd terraform-ecs-webapp`\
-   `mkdir -p modules/ecr modules/ecs`\
-   Write the module configurations (`modules/ecr/main.tf`,
    `modules/ecs/main.tf`).\
-   Write the main Terraform configuration (`main.tf`).\
-   Build and push Docker image.\
-   Run `terraform init` and `terraform apply`.\
-   Access the app via ECS public endpoint.

------------------------------------------------------------------------

## Observations & Challenges

1. Docker image failed to build  

![build failure](./images/image_failure.png)  

**How to fix**  

Launch the installed docker Desktop app on your PC.  

2. Warning: Redundant empty provider block  

![Redundant and Duplicate errors](./images/redundant_and_duplicate.png)

i. Redundant empty provider block:
In modules/ecs/main.tf you had:
```
provider "aws" {}
```

❌ That’s no longer needed and causes the warning.  
✅ Fix: Remove it completely.

ii. Duplicate variable declaration in modules/ecr: In modules/ecr/main.tf you already declared:
```
variable "repository_name" {
  type = string
}
```

But you also have it in modules/ecr/variables.tf.  
❌ That’s a duplicate.  
✅ Fix: Keep it only in variables.tf (best practice), and remove it from main.tf.

iii. Duplicate outputs in modules/ecr: In modules/ecr/main.tf you already defined:
```
output "repository_url" {
  value = aws_ecr_repository.this.repository_url
}
```

And you also have it in modules/ecr/outputs.tf.  
❌ That’s a duplicate.  
✅ Fix: Keep it only in outputs.tf, and remove it from main.tf.

iv. Duplicate outputs in modules/ecs: In modules/ecs/main.tf you already defined:
```
output "service_public_dns" {
  value = aws_lb.alb.dns_name
}
```

And you also have it in modules/ecs/outputs.tf.  
❌ That’s a duplicate.  
✅ Fix: Keep it only in outputs.tf, and remove it from main.tf.

After these changes, run again:
```
terraform init -reconfigure
terraform validate
```

You should get no warnings or errors.


3. Error creating ELBv2 application load balancer (ecs-alb)  

![ELB error](./images/ELB_error.png)  

AWS Application Load Balancers (ALBs) require at least two subnets in two different Availability Zones (AZs) for high availability. Right now, your Terraform code is only passing one subnet

**How to fix**  
You need to create at least two public subnets (in different AZs) and pass both into the ECS module.  

i. Update Root main.tf and add a second subnet:  
```
resource "aws_subnet" "public_b" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true
  tags = { Name = "public-b" }
}

# Associate second subnet with route table
resource "aws_route_table_association" "rta_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}
```
ii. Pass Both Subnets to ECS Module  
Change this line in main.tf:
```
subnet_ids = [aws_subnet.public_a.id]
```
To:  
```
subnet_ids = [aws_subnet.public_a.id, aws_subnet.public_b.id]
```
iii. Re-run Terraform
```
terraform apply -auto-approve
```
Now the ALB will have two subnets in different AZs, and AWS will accept the configuration.

4. Error Creating ECS Service (web-service)
```
Error: creating ECS Service (web-service): operation error ECS: CreateService, https response error StatusCode: 400, RequestID: b0b410fd-de70-443e-949f-2bc016fbe7e9, InvalidParameterException: The provided target group arn:aws:elasticloadbalancing:us-east-1:448049797195:targetgroup/ecs-tg/aff9f587e05c01a7 has target type instance, which is incompatible with the awsvpc network mode specified in the task definition. │ │ with module.ecs.aws_ecs_service.service, │ on modules\ecs\main.tf line 66, in resource "aws_ecs_service" "service": │ 66: resource "aws_ecs_service" "service" {
```
That error is happening because your ECS service is using awsvpc network mode (required for Fargate), but the Target Group in your ALB is configured with target_type = "instance".

For Fargate + awsvpc, the target group must use target_type = "ip".  

**How to fix**  
Update your ECS module (modules/ecs/main.tf)  
Find your ALB target group resource and change it like this:
```
resource "aws_lb_target_group" "tg" {
  name        = "ecs-tg"
  port        = 80
  protocol    = "HTTP"
  target_type = "ip"   # ✅ Must be "ip" for awsvpc / Fargate
  vpc_id      = var.vpc_id

  health_check {
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 5
    unhealthy_threshold = 2
    matcher             = "200"
  }
}
```
Why this works:

`target_type = "instance"` → expects EC2 instances as targets (works for ECS EC2 launch type).

`target_type = "ip"` → expects ENIs (Elastic Network Interfaces), which is how Fargate tasks register with the ALB.  

✅ After making this change:

Run `terraform plan` (to confirm only target group changes).

Run `terraform apply -auto-approve`.  

5. Error deleting ELBv2 Target Group  
```
 Error: deleting ELBv2 Target Group (arn:aws:elasticloadbalancing:us-east-1:448049797195:targetgroup/ecs-tg/aff9f587e05c01a7): operation error Elastic Load Balancing v2: DeleteTargetGroup, https response error StatusCode: 400, RequestID: debfdf0c-e7c5-478d-b51c-6d783ee36d51, ResourceInUse: Target group 'arn:aws:elasticloadbalancing:us-east-1:448049797195:targetgroup/ecs-tg/aff9f587e05c01a7' is currently in use by a listener or a rule
```
This error means Terraform is trying to replace the Target Group (because we changed from instance → ip), but AWS won’t delete the old one since it’s still attached to an ALB listener.

**How to fix**  

Clean reset — fastest for dev/test:

Run:
```
terraform destroy -auto-approve
```

This removes the ALB, target group, ECS service, etc.

Then re-run:
```
terraform apply -auto-approve
```

This ensures Terraform creates the new target group (ip mode) without conflict.