# Executive Summary: Consumer Credit Risk and EMI Delinquency Analytics

**Audience:** Head of Credit Risk, Collections Operations Lead, Underwriting Policy Team

## The question
Which borrower profiles, past applications and repayment habits go with loan defaults, so that we avoid approving high-risk borrowers without turning away good repeat customers?

## The portfolio today
- **307,511** loans analysed, with total credit of **184.21 billion**.
- **8.07%** (24,825 loans) had serious payment difficulty. The credit tied to those loans, our **capital at risk, is 13.85 billion** (7.52% of exposure).
- Every figure was reconciled between the database and the dashboard, with no double counting across the seven source tables.

## What we found
1. **Risk falls with age and job tenure.** Under-30s default at 11.4% vs 4.9% for 60+. Borrowers with under 2 years in their job default at 11.2% vs 5.2% for 10+ years.
2. **Cash loans are riskier than revolving loans** (8.35% vs 5.48%).
3. **Capital at risk follows loan volume.** It is not concentrated in a few segments, though Laborers and Drivers carry more than their share.
4. **A bureau overdue record is the strongest warning sign.** Those borrowers default at 15.8% vs 7.6% without one, even when they never paid an installment late (13.95%).
5. **Prior refusals matter.** Default rises from 7.1% (no refusals) to 12.6% (3 or more).
6. **Late installments matter.** Default is 12.7% when over 25% of past installments were late, vs 6.8% when none were.
7. **High EMI burden on its own is not a warning.** Those borrowers default at 6.9%, so rejecting on burden alone would turn away good customers.

## Recommended actions
| # | Action | Evidence | Reach |
|---|---|---|---|
| 1 | Manual review for bureau overdue records | 15.78% vs 7.62% | 3,594 loans |
| 2 | Tighter review at 3+ prior refusals | 12.61% vs 7.07% | 31,021 loans |
| 3 | Early-collections watchlist for late rate over 25% | 12.69% default | 25,609 loans |
| 4 | Extra verification for under 2 years of employment | 11.18% vs 5.19% | 58,259 loans |
| 5 | Referral queue for borrowers with 2+ risk flags | 12.60% default | 9,177 loans (3.0%) |
| 6 | Do not reject on annuity-to-income alone | 6.89% default | 23,440 loans |

## Caveats
These are patterns in historical data, not proof of cause, so each action should be piloted and tracked. The 2+ flag queue is precise but narrow: it covers 3.0% of loans and 4.7% of defaults. No predictive model was built, as the project scope was descriptive analytics.

## Deliverables
PostgreSQL staging and reporting layers, a 3-page Power BI dashboard (Portfolio Overview, Underwriting and Bureau Risk, EMI Delinquency and Collections), and full documentation.
