# AWS Zero Trust & Zero Standing Privilege

## Project Overview

This project aims to design and implement a secure AWS identity and access management architecture based on Zero Trust and Zero Standing Privilege (ZSP) principles.

The objective is to reduce excessive permissions, eliminate unnecessary permanent privileged access, implement temporary privilege elevation, and improve security monitoring.

## Objectives

- Implement the principle of least privilege.
- Enforce secure authentication and MFA.
- Design IAM roles and permission boundaries.
- Implement Just-in-Time (JIT) privileged access.
- Automate temporary privilege management.
- Monitor and detect sensitive AWS activities.
- Validate security controls through practical tests.
- Manage infrastructure using Infrastructure as Code (IaC).

## Technologies

- AWS IAM
- AWS STS
- AWS Lambda
- Amazon EventBridge
- AWS CloudTrail
- Amazon SNS
- Terraform
- Python
- AWS CLI
- Git & GitHub

## Project Structure

```text
aws-zero-trust-zsp/
├── docs/
├── policies/
├── infra/
├── lambda/
├── scripts/
├── monitoring/
├── tests/
├── evidence/
├── .gitignore
└── README.md
```

## Project Roadmap

- [ ] Phase 1 — Environment and AWS account preparation
- [ ] Phase 2 — Security architecture and threat modeling
- [ ] Phase 3 — Zero Trust and IAM security controls
- [ ] Phase 4 — Zero Standing Privilege and JIT access
- [ ] Phase 5 — Security monitoring and SOC alerts
- [ ] Phase 6 — Security testing and validation

## Security and Cost Management

This project is designed for an AWS Free Plan learning environment.

Sensitive credentials, Terraform state files, and confidential security evidence must not be committed to the repository.

AWS service availability and potential costs will be evaluated before deployment.

## Project Status

In progress — December 2026.

## Author

Imane Essaber