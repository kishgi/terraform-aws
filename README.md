# Terraform Guide & Command Reference

Terraform is an **Infrastructure as Code (IaC)** tool created by **HashiCorp** that enables you to define and provision infrastructure using a **declarative configuration language (HCL - HashiCorp Configuration Language)**.

With Terraform, you can **consistently** create, update, and manage infrastructure across multiple cloud providers (AWS, Azure, GCP, etc.) and services.

### Key Benefits:

* **Consistency**: Infrastructure definitions are stored as code and reproducible.
* **Reusability**: Code can be modularized and shared.
* **Versioning**: Configurations can be tracked in Git like application code.
* **Automation**: Eliminates manual steps in infrastructure provisioning.

---

## 📑 Table of Contents

* [Core Concepts](#-core-concepts)
* [Basic Workflow (The Terraform Lifecycle)](#-basic-workflow-the-terraform-lifecycle)
* [Essential Terraform Commands (In-Depth)](#-essential-terraform-commands-in-depth)
* [Other Useful Commands (Quick Reference)](#-other-useful-commands-quick-reference)
* [Example Configuration](#-example-configuration)
* [Best Practices](#-best-practices)
* [Resources](#-resources)

---

## 🌍 Core Concepts

### Infrastructure as Code (IaC)

* Infrastructure is managed with **code** instead of manual clicks in a console.
* Makes deployments **repeatable, scalable, and version-controlled**.

### Declarative vs. Imperative

* **Declarative (Terraform)**: Define the desired end state → Terraform figures out how to achieve it.
* **Imperative (Scripts)**: Explicitly list step-by-step instructions.

### Providers

* Plugins that let Terraform communicate with APIs (AWS, Azure, GCP, Docker, etc.).

**Example:**

```hcl
provider "aws" {
  region = "us-east-1"
}
```

### Resources

* The building blocks of Terraform.
* Each resource represents an infrastructure object (EC2 instance, S3 bucket, etc.).

**Example:**

```hcl
resource "aws_s3_bucket" "example" {
  bucket = "my-terraform-bucket"
  acl    = "private"
}
```

### State (`terraform.tfstate`)

* Stores the mapping between configuration and real-world resources.
* Must be **secured** (never commit to Git).
* Use **remote backends** (e.g., AWS S3 + DynamoDB) for collaboration.

### Modules

* Containers for multiple resources grouped together.
* Promote **reuse and modularity**.

---

## 🔄 Basic Workflow (The Terraform Lifecycle)

The standard Terraform workflow:

1. **Write** → Define infrastructure in `.tf` files.
2. **Plan** → Preview changes with `terraform plan`.
3. **Apply** → Create or update infrastructure with `terraform apply`.

---

## 🛠 Essential Terraform Commands (In-Depth)

### 1. `terraform init`

**Initializes the working directory. Installs providers, modules, and sets up the backend.**

```bash
terraform init
```

**Example:**

```bash
terraform init
```

**Output:**

```
Initializing provider plugins...
- Finding latest version of hashicorp/aws...
- Installing hashicorp/aws v5.0.1...
Terraform has been successfully initialized!
```

---

### 2. `terraform validate`

**Validates the configuration for syntax errors and issues.**

```bash
terraform validate
```

**Success Example:**

```
Success! The configuration is valid.
```

**Error Example:**

```
Error: Missing required argument
  on main.tf line 12, in resource "aws_s3_bucket" "example":
  The argument "bucket" is required, but no definition was found.
```

---

### 3. `terraform plan`

**Generates an execution plan showing what will change.**

```bash
terraform plan
terraform plan -out=tfplan
```

**Example Output:**

```
Plan: 2 to add, 0 to change, 0 to destroy.
```

---

### 4. `terraform apply`

**Applies the configuration to create/update resources.**

```bash
terraform apply
terraform apply -auto-approve
```

**Output with confirmation:**

```
Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.
Enter a value: yes
```

**Output with `-auto-approve`:**

```
Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
```

---

### 5. `terraform show`

**Displays the current state in a human-readable format.**

```bash
terraform show
```

---

### 6. `terraform destroy`

⚠️ **Destroys all managed infrastructure.**

```bash
terraform destroy
terraform destroy -auto-approve
```

**Output:**

```
Plan: 0 to add, 0 to change, 2 to destroy.
Do you really want to destroy all resources?
  Enter a value: yes
Destroy complete! Resources: 2 destroyed.
```

---

## 📋 Other Useful Commands (Quick Reference)

| Command                | Description                                   | Common Use Case         |
| ---------------------- | --------------------------------------------- | ----------------------- |
| `terraform fmt`        | Formats `.tf` files to standard style         | Keep code clean         |
| `terraform refresh`    | Updates state with real-world infrastructure  | Sync state              |
| `terraform output`     | Shows output values defined in config         | Get S3 bucket name, IPs |
| `terraform state list` | Lists resources in state                      | Debugging               |
| `terraform taint`      | Marks a resource for recreation on next apply | Force recreate          |

---

## 📦 Example Configuration

**main.tf**

```hcl
terraform {
  required_version = ">= 1.5.0"

  backend "s3" {
    bucket = "my-terraform-state-bucket"
    key    = "terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "my-terraform-bucket-12345"
  acl    = "private"

  tags = {
    Name        = "MyBucket"
    Environment = "Dev"
  }
}
```

---

## ✅ Best Practices

* **Version Control**: Track `.tf` files in Git.
* **Secure State**: Use remote backends, not local files.
* **Use Variables**: Avoid hardcoding secrets. Use `terraform.tfvars` or secret managers.
* **Modularize**: Break configurations into reusable modules.
* **Policy as Code**: Use tools like **Sentinel** or **OPA** for compliance checks.

---

## 📚 Resources

* [Terraform Official Docs](https://developer.hashicorp.com/terraform/docs)
* [Terraform Tutorials](https://developer.hashicorp.com/terraform/tutorials)
* [Terraform Registry (Modules)](https://registry.terraform.io/)

---

