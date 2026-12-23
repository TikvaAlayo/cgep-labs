
# Compliant GCS Bucket Module

## Purpose

This reusable Terraform module creates secure
Google Cloud Storage buckets with built-in
security and compliance controls.

## NIST 800-53 Controls

| Control | Implementation |
|---|---|
| SC-12 | Customer-managed encryption key |
| SC-13 | Cryptographic protection and key rotation |
| SC-28 | Encryption at rest using CMEK |
| AC-3 | Public access prevention and uniform access |
| AU-11 | Configurable data retention |
| CM-6 | Mandatory configuration labels |

## Security Baseline

- Customer-managed AES-256 encryption
- Automatic 90-day key rotation
- Public access prevention
- Uniform bucket-level access
- Object versioning
- Mandatory compliance labels
- Minimum 365-day retention for production

## Compliance Testing

- Dev: 30-day retention - deployed and verified.
- Prod: 365-day retention - plan successful.
- Negative: 30-day production retention - rejected.

## Compliance Evidence

Evidence is stored in evidence/lab-2-4:

- plan.json
- attestation.json

## Tools Used

- Visual Studio Code
- Terraform
- Google Cloud CLI
- Google Cloud Storage
- Google Cloud KMS
- Git and GitHub

## GRC Engineering Concepts

- Infrastructure as Code
- Compliance as Code
- Reusable security controls
- Preventive compliance validation
- Automated evidence collection
- Independent control verification
