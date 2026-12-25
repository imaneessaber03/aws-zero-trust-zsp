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

- [x] Phase 1 — Environment and AWS account preparation
- [x] Phase 2 — Security architecture and threat modeling
- [x] Phase 3 — Zero Trust and IAM security controls
- [ ] Phase 4 — Zero Standing Privilege and JIT access
- [ ] Phase 5 — Security monitoring and SOC alerts
- [ ] Phase 6 — Security testing and validation

## Security and Cost Management

This project is designed for an AWS Free Plan learning environment.

Sensitive credentials, Terraform state files, and confidential security evidence must not be committed to the repository.

AWS service availability and potential costs will be evaluated before deployment.

## Project Status

In progress — December 2026.

The main Phase 4 resources were confirmed in AWS. The latest traceability changes still need deployment and validation. The [Phase 4 JIT guide](docs/15-phase-4-zsp-jit.md) explains the approval workflow, the security controls, and the remaining tests.

## Architecture Documentation

- [Project Scope](docs/04-project-scope.md)
- [Actors and Identities](docs/05-actors-and-identities.md)
- [Protected Assets](docs/06-protected-assets.md)
- [Security Architecture](docs/07-security-architecture.md)
- [Trust Boundaries](docs/08-trust-boundaries.md)
- [STRIDE Threat Model](docs/09-stride-threat-model.md)
- [IAM Permission Matrix](docs/10-iam-permission-matrix.md)
- [SOC Detection Scenarios](docs/11-soc-detection-scenarios.md)
- [Architecture Design Review](docs/12-architecture-design-review.md)

## Author

Imane Essaber
