\# Phase 1 — Environment Setup



\## 1. Objective



Prepare a secure local and cloud environment for implementing an AWS Zero Trust and Zero Standing Privilege (ZSP) architecture.



\## 2. AWS Environment



| Parameter | Configuration |

|---|---|

| AWS Plan | Free Plan |

| Initial AWS Credits | 100 USD |

| AWS Project | Index Zero |

| AWS Region | eu-north-1 (Stockholm) |

| Authentication | AWS Builder ID |

| MFA | Enabled on Builder ID |

| Budget | Zero-Spend Budget created |

| Email Notifications | Recipient email verified |



No paid plan upgrade or advanced AWS features were intentionally activated during this phase.



The exact budget notification threshold and root access security configuration remain to be verified.



\## 3. Local Development Environment



| Tool | Version |

|---|---|

| Operating System | Windows 11 |

| Visual Studio Code | Installed |

| Python | 3.13.7 |

| Git | 2.56.1 |

| Terraform | 1.17.2 |

| AWS CLI | 2.43.6 |

| GitHub | Private repository |



\## 4. Secure AWS CLI Authentication



AWS CLI authentication was established using temporary credentials obtained through the AWS console sign-in process.



Authentication command:



```powershell

aws login --profile zero-trust-lab --region eu-north-1

```



Identity verification:



```powershell

aws sts get-caller-identity --profile zero-trust-lab

```



Results:



\- Authentication successful.

\- Dedicated AWS CLI profile configured.

\- Temporary STS credentials obtained.

\- Existing AccountFullAccessRole assumed.

\- No permanent AWS access keys manually created.



Temporary credentials reduce exposure to long-lived credential theft but do not independently guarantee Zero Standing Privilege.



\## 5. Version Control



The project is developed locally using VS Code and Git.



A private GitHub repository is used to maintain a progressive development history.



Sensitive files are excluded through .gitignore, including:



\- AWS credentials.

\- Terraform state files.

\- Environment variables.

\- Private keys.

\- Confidential security evidence.



\## 6. Technical Issues Encountered



\### GitHub Connectivity



Intermittent HTTPS connectivity caused Git push failures.



Network troubleshooting included TCP connectivity tests and IPv4/IPv6 comparisons.



### AWS IAM Endpoint Connectivity

Initial AWS CLI requests to iam.amazonaws.com
experienced connection timeouts.

A subsequent connectivity test confirmed successful
TCP communication over port 443.

The following command was executed successfully:

aws iam list-roles --profile zero-trust-lab --max-items 5

IAM API connectivity and role enumeration were validated.

The root cause of the previous intermittent network
issue remains unidentified.

\## 7. Phase Status



\- \[x] AWS Free Plan preparation

\- \[x] Builder ID MFA configuration

\- \[x] Budget creation

\- \[x] Notification email verification

\- \[x] Local development tools installation

\- \[x] Git and GitHub configuration

\- \[x] Temporary AWS CLI authentication

\- \[ ] Final budget threshold verification

\- \[ ] Root access security verification



\## 8. Security Evidence



Security evidence is stored locally and excluded from GitHub.



Sensitive account identifiers, authentication URLs and credentials must not be published.

## 9. Final Security Verification

### AWS Budget

- Budget name: My Zero-Spend Budget
- Monthly budget: 1 USD
- Alert threshold: Actual cost greater than 0.01 USD
- Renewal: Recurring
- Scope: All AWS services
- Email recipient: Configured and verified
- Automatic budget actions: None

Credit treatment remains unconfirmed.
Actual email alert delivery has not been tested.

### Root Access Security

The AWS environment uses a project-based access
model with AWS Builder ID.

Builder ID MFA is enabled.

Administrative access is provided through
AccountFullAccessRole.

Traditional root user access was not available
for direct verification in the observed interface.

### IAM API Connectivity

- TCP port 443: Successful
- IAM API authentication: Successful
- IAM role enumeration: Successful

No IAM resources or permissions were modified
during these verification tests.

