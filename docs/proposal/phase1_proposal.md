# Phase I · Project proposal

**Campus Lost and Found Management System**  
AUCA INSY 8311 · Mukunzi Prince · 20252IMA128 · Group B (Tuesday)

## Operational problem

People report missing and recovered belongings through group chats, notice boards, and conversations. These channels make reports difficult to search, and staff have limited visibility into ownership decisions, handover verification, and recovery time.

## Objectives

1. Centralize reports, categories, locations, ownership claims, and handovers in a normalized Oracle database.
2. Validate state transitions, require officer approval before handover, and log temporal-policy decisions independently of the application transaction.
3. Provide an authenticated APEX catalog, reporting forms, claim review desk, and live recovery dashboard.

## Stakeholders

| Stakeholder | Responsibilities |
|---|---|
| Students and staff | Submit reports, search found items, and request ownership verification |
| Lost and found officers | Compare physical evidence in person, decide claims, and record verified handovers |
| Supervisors and auditors | Review recovery metrics, aging reports, and policy-denial counts |
| Database administrator | Provision the PDB and manage imports, accounts, calendar and database access |

## Data and ethics

The campus survey targets at least 300 voluntary closed-choice responses. It asks about lost or found experiences, category, campus zone, reporting channel, recovery time, unresolved claims, and preferred features. Use non-identifying response codes and collect answers without names, phone numbers, student IDs, email addresses, or free-text descriptions.

The supplied `NPA_OP1.csv` contains Taiwanese police notices. Its agency and pickup month provide a separate reference analysis. The local demonstration uses synthetic survey responses and fictional campus reports, with the two operational and reference metrics shown independently.

## Measures

Track open reports, found items awaiting claims, verified handovers, the percentage of found reports with a handover, and average hours from report to handover. Use monthly cohorts to monitor outcomes and location rankings to identify where campus reporting patterns concentrate.
