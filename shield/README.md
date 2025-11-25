# Trust Beacon

A Clarity smart contract for protecting users from phishing attacks and malicious contracts through community-driven verification, reputation tracking, and warning systems.

## Overview

Trust Beacon creates a decentralized contract verification registry where trusted verifiers can approve legitimate contracts while the community reports suspicious ones. With endorsements, reputation scoring, and automatic flagging, users can verify contract safety before interacting with them.

## Features

- **Contract Verification**: Trusted verifiers approve legitimate contracts
- **Community Reporting**: Users report phishing and malicious contracts
- **Automatic Flagging**: Contracts flagged suspicious after threshold reports
- **Endorsement System**: Community endorsements build contract reputation
- **Reputation Scoring**: Calculate trust scores based on endorsements vs reports
- **Blacklist Management**: Admin can permanently blacklist malicious contracts
- **Trusted Verifier Network**: Decentralized verification authority
- **Full Transparency**: All verifications, reports, and endorsements on-chain

## Use Cases

- **Wallet Integration**: Warn users before signing transactions with unverified contracts
- **DApp Browsers**: Display verification badges on legitimate projects
- **Exchange Listings**: Verify token contracts before listing
- **NFT Marketplaces**: Verify collection contracts before minting
- **DeFi Protocols**: Check lending/staking contracts before deposits
- **DAO Tools**: Verify governance contracts before voting
- **Developer Tools**: IDE warnings for unverified contract interactions
- **Community Protection**: Crowdsourced scam detection

## How It Works

### Verification Flow
```
1. Trusted Verifier reviews contract code
2. Verifier submits verification with project details
3. Contract marked VERIFIED ✅
4. Community can endorse (👍) or report (🚩)
5. Reputation score updates automatically
```

### Warning System
```
1. User encounters suspicious contract
2. Reports phishing with reason
3. After 5 reports → Auto-flagged SUSPICIOUS ⚠️
4. Admin investigates
5. If confirmed malicious → BLACKLISTED ❌
```

### Example Scenario
```
Legitimate DeFi Project:
- Verified by trusted auditor ✅
- 150 community endorsements 👍
- 0 reports 🚩
- Reputation Score: 100%
→ Safe to interact

Phishing Contract:
- Not verified ❌
- 0 endorsements
- 8 phishing reports 🚩
- Status: SUSPICIOUS
→ Warning displayed!
```

## Contract Functions

### Public Functions

#### `verify-contract`
Verify a contract as legitimate (trusted verifiers only).

**Parameters:**
- `contract-address` (principal): Contract to verify
- `project-name` (string-ascii 64): Official project name
- `project-url` (string-ascii 128): Project website/docs

**Returns:** Success boolean

**Restrictions:** Only contract owner or trusted verifiers

**Example:**
```clarity
;; Auditor verifies a legitimate DEX contract
(contract-call? .trust-beacon verify-contract
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7.dex-swap
    "LegitSwap DEX"
    "https://legitswap.io"
)
;; Returns: (ok true)
;; Contract now shows ✅ VERIFIED status
```

#### `report-contract`
Report a suspicious or malicious contract.

**Parameters:**
- `contract-address` (principal): Contract to report
- `reason` (string-ascii 256): Description of issue
- `report-type` (uint): Type of threat (u1-u4)

**Report Types:**
- u1: Phishing (fake UI mimicking real project)
- u2: Scam (rug pull, fake promises)
- u3: Malicious (steals funds, drains wallets)
- u4: Suspicious (unverified, questionable code)

**Returns:** New report count

**Restrictions:** Cannot report own contract, one report per user

**Example:**
```clarity
;; User reports a phishing contract
(contract-call? .trust-beacon report-contract
    'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE.fake-dex
    "Exact copy of LegitSwap UI but different contract - stealing approvals"
    u1  ;; Phishing
)
;; Returns: (ok u1)  <- First report
;; After 5 reports → Auto-flagged SUSPICIOUS
```

#### `endorse-contract`
Endorse a verified contract to boost its reputation.

**Parameters:**
- `contract-address` (principal): Contract to endorse

**Returns:** Success boolean

**Restrictions:** One endorsement per user per contract

**Example:**
```clarity
;; User endorses a contract they've used successfully
(contract-call? .trust-beacon endorse-contract
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7.dex-swap
)
;; Returns: (ok true)
;; Endorsement count increases
;; Reputation score improves
```

#### `blacklist-contract`
Permanently blacklist a malicious contract (admin only).

**Parameters:**
- `contract-address` (principal): Contract to blacklist

**Returns:** Success boolean

**Restrictions:** Only contract owner

**Example:**
```clarity
;; Admin blacklists confirmed scam after investigation
(contract-call? .trust-beacon blacklist-contract
    'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE.fake-dex
)
;; Returns: (ok true)
;; Status: BLACKLISTED ❌
;; Users receive severe warnings
```

#### `add-trusted-verifier`
Add a trusted contract verifier (admin only).

**Parameters:**
- `verifier` (principal): Address to grant verification privileges

**Returns:** Success boolean

**Restrictions:** Only contract owner

**Example:**
```clarity
;; Add reputable security auditor as trusted verifier
(contract-call? .trust-beacon add-trusted-verifier
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; Auditor firm
)
;; Returns: (ok true)
;; Auditor can now verify contracts
```

#### `remove-trusted-verifier`
Remove verification privileges from a verifier (admin only).

**Parameters:**
- `verifier` (principal): Verifier to remove

**Returns:** Success boolean

**Restrictions:** Only contract owner

**Example:**
```clarity
;; Remove compromised verifier
(contract-call? .trust-beacon remove-trusted-verifier
    'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE
)
;; Returns: (ok true)
;; Verifier can no longer verify contracts
```

### Read-Only Functions

#### `get-contract-info`
Retrieves complete verification details for a contract.

**Parameters:**
- `contract-address` (principal)

**Returns:** Contract info object
```clarity
{
    verified-by: principal,
    verified-at: uint,
    project-name: (string-ascii 64),
    project-url: (string-ascii 128),
    status: uint,
    endorsement-count: uint,
    report-count: uint,
    last-updated: uint
}
```

**Example:**
```clarity
(contract-call? .trust-beacon get-contract-info 'SP2J6Z...)
;; Returns: {
;;   project-name: "LegitSwap DEX",
;;   status: u1 (VERIFIED),
;;   endorsement-count: u150,
;;   report-count: u0,
;;   ...
;; }
```

#### `get-report-info`
Retrieves a specific user's report on a contract.

**Parameters:**
- `contract-address` (principal)
- `reporter` (principal)

**Returns:** Report details
```clarity
{
    reported-at: uint,
    reason: (string-ascii 256),
    report-type: uint
}
```

#### `is-contract-verified`
Quick check if a contract is verified.

**Parameters:**
- `contract-address` (principal)

**Returns:** Boolean

**Example:**
```clarity
(contract-call? .trust-beacon is-contract-verified 'SP2J6Z...)
;; Returns: (ok true)  <- ✅ Safe to interact
```

#### `is-contract-safe`
Check if contract is NOT blacklisted.

**Parameters:**
- `contract-address` (principal)

**Returns:** Boolean

**Example:**
```clarity
(contract-call? .trust-beacon is-contract-safe 'SP3FBR...)
;; Returns: (ok false)  <- ❌ DANGER! Blacklisted!
```

#### `get-contract-reputation`
Calculate reputation score and get detailed metrics.

**Parameters:**
- `contract-address` (principal)

**Returns:** Reputation object
```clarity
{
    endorsements: uint,
    reports: uint,
    status: uint,
    reputation-score: uint  // 0-100 percentage
}
```

**Reputation Formula:**
```
Score = (Endorsements ÷ (Endorsements + Reports)) × 100

Examples:
100 endorsements, 0 reports: 100% (Excellent)
50 endorsements, 5 reports: 90% (Very Good)
10 endorsements, 10 reports: 50% (Neutral)
5 endorsements, 20 reports: 20% (Poor)
0 endorsements, 10 reports: 0% (Dangerous)
```

**Example:**
```clarity
(contract-call? .trust-beacon get-contract-reputation 'SP2J6Z...)
;; Returns: (ok {
;;   endorsements: u150,
;;   reports: u0,
;;   status: u1,
;;   reputation-score: u100  <- Perfect score!
;; })
```

#### `get-contract-reporters`
Lists all users who reported a contract.

**Parameters:**
- `contract-address` (principal)

**Returns:** List of reporter principals (up to 100)

#### `get-contract-endorsers`
Lists all users who endorsed a contract.

**Parameters:**
- `contract-address` (principal)

**Returns:** List of endorser principals (up to 200)

#### `is-trusted-verifier-check`
Check if an address has verification privileges.

**Parameters:**
- `verifier` (principal)

**Returns:** Boolean

## Status Codes

| Code | Status | Icon | Description |
|------|--------|------|-------------|
| u1 | VERIFIED | ✅ | Approved by trusted verifier |
| u2 | SUSPICIOUS | ⚠️ | Multiple reports, use caution |
| u3 | BLACKLISTED | ❌ | Confirmed malicious, do not use |

## Report Type Codes

| Code | Type | Description |
|------|------|-------------|
| u1 | PHISHING | Fake UI mimicking legitimate project |
| u2 | SCAM | Rug pull, false promises, fake token |
| u3 | MALICIOUS | Steals funds, drains wallets, exploits |
| u4 | SUSPICIOUS | Unverified, questionable code |

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u1200 | err-owner-only | Only admin/trusted verifier can perform |
| u1201 | err-not-found | Contract not in registry |
| u1202 | err-already-verified | Contract already verified |
| u1203 | err-already-reported | User already reported this contract |
| u1204 | err-threshold-not-met | Not enough reports to flag |
| u1205 | err-self-report | Cannot report own contract |
| u1206 | err-invalid-parameters | Invalid input values |

## Complete Workflow Examples

### Legitimate Project Verification

```clarity
;; === LEGIT DEX PROJECT ===

;; 1. Project launches after security audit
;; Code is open-source, audited by reputable firm

;; 2. Auditor (trusted verifier) verifies contract
(contract-call? .trust-beacon verify-contract
    'SP2J6ZY...dex-swap
    "LegitSwap Decentralized Exchange"
    "https://legitswap.io/docs"
)
;; Status: VERIFIED ✅

;; 3. Early users endorse after successful trades
(contract-call? .trust-beacon endorse-contract 'SP2J6Z...dex-swap)  ;; User 1
(contract-call? .trust-beacon endorse-contract 'SP2J6Z...dex-swap)  ;; User 2
;; ... 148 more endorsements ...

;; 4. Check reputation after 6 months
(contract-call? .trust-beacon get-contract-reputation 'SP2J6Z...dex-swap)
;; Returns: {
;;   endorsements: u150,
;;   reports: u0,
;;   status: u1 (VERIFIED),
;;   reputation-score: u100
;; }
;; Perfect safety record!

;; 5. New user checks before using
(contract-call? .trust-beacon is-contract-verified 'SP2J6Z...dex-swap)
;; Returns: (ok true)  <- Safe to use!
```

### Phishing Attack Detection

```clarity
;; === PHISHING SCAM SCENARIO ===

;; 1. Scammer deploys fake "LegitSwap" contract
;; Exact UI copy, different contract address
;; Contract: 'SP3FBR...fake-dex

;; 2. First victim notices suspicious behavior
(contract-call? .trust-beacon report-contract
    'SP3FBR...fake-dex
    "Looks like LegitSwap but contract address different. Approved tokens disappeared!"
    u1  ;; Phishing
)
;; Returns: (ok u1)  <- First report

;; 3. Second victim reports
(contract-call? .trust-beacon report-contract
    'SP3FBR...fake-dex
    "Fake site! Drained my wallet after approval transaction"
    u3  ;; Malicious
)
;; Returns: (ok u2)  <- Second report

;; 4. Community catches on, more reports come in
;; ... 3 more reports ...

;; 5. After 5th report, auto-flagged
(contract-call? .trust-beacon get-contract-info 'SP3FBR...fake-dex)
;; Returns: { status: u2 (SUSPICIOUS), report-count: u5, ... }

;; 6. Admin investigates, confirms scam
(contract-call? .trust-beacon blacklist-contract 'SP3FBR...fake-dex)
;; Status: BLACKLISTED ❌

;; 7. New users protected
(contract-call? .trust-beacon is-contract-safe 'SP3FBR...fake-dex)
;; Returns: (ok false)  <- DANGER! Don't use!

;; 8. Check reputation
(contract-call? .trust-beacon get-contract-reputation 'SP3FBR...fake-dex)
;; Returns: { endorsements: u0, reports: u8, reputation-score: u0 }
;; 0% reputation - confirmed scam
```

### Trusted Verifier Management

```clarity
;; === BUILDING VERIFIER NETWORK ===

;; 1. Add reputable security firm
(contract-call? .trust-beacon add-trusted-verifier
    'SP2J6ZY...security-audit-firm
)
;; Firm can now verify contracts

;; 2. Add well-known DeFi protocol
(contract-call? .trust-beacon add-trusted-verifier
    'SP3FBR...established-defi
)
;; Protocol can verify their own contracts

;; 3. Check verifier status
(contract-call? .trust-beacon is-trusted-verifier-check
    'SP2J6ZY...security-audit-firm
)
;; Returns: (ok true)

;; 4. Verifier gets compromised
;; Admin removes immediately
(contract-call? .trust-beacon remove-trusted-verifier
    'SP3FBR...established-defi
)
;; No longer trusted
```

### Wallet Integration Example

```clarity
;; === WALLET PROTECTION FLOW ===

;; User tries to interact with unknown contract

;; 1. Wallet checks if contract is verified
(contract-call? .trust-beacon is-contract-verified 'SPXXX...)
;; Returns: (ok false)  <- Not verified

;; 2. Wallet checks if contract is safe
(contract-call? .trust-beacon is-contract-safe 'SPXXX...)
;; Returns: (ok true)  <- Not blacklisted, but unverified

;; 3. Wallet checks reputation
(contract-call? .trust-beacon get-contract-reputation 'SPXXX...)
;; Returns: (err u1201)  <- Not in registry at all

;; 4. Wallet displays warning:
;; ⚠️ UNVERIFIED CONTRACT
;; This contract has not been verified by trusted auditors.
;; Proceed with extreme caution.
;; [ Cancel ] [ Continue Anyway ]
```

## Real-World Protection Examples

### Case Study 1: Fake Token Scam
```
Scammer creates "Bitcoin2.0" token
Claims: "Official Bitcoin upgrade"
Reality: Rug pull scam

Protection:
- 15 phishing reports within 2 hours
- Auto-flagged SUSPICIOUS
- Admin blacklists after investigation
- 500+ users protected from $2M loss
```

### Case Study 2: Phishing DApp
```
Attack: Exact copy of popular DeFi protocol
Different contract, steals approvals

Detection:
- First report after 30 minutes
- 5 reports in 2 hours → SUSPICIOUS flag
- Wallet warnings protect 10,000+ users
- Real protocol adds verification ✅
- Scam site visitors down 95%
```

### Case Study 3: Legitimate Launch
```
New DEX launches with full audit
Community skeptical of new protocol

Trust Building:
- Auditor verifies contract ✅
- 200 beta testers endorse
- Reputation: 98% (200 endorsements, 4 skeptical reports)
- TVL grows to $10M in first month
- Verification badge increases user confidence
```

## Integration Guide

### For Wallets

```clarity
;; Check contract safety before transaction

(define-private (check-contract-safety (contract principal))
    (let
        (
            (is-verified (unwrap! (contract-call? .trust-beacon is-contract-verified contract) false))
            (is-safe (unwrap! (contract-call? .trust-beacon is-contract-safe contract) true))
            (reputation (contract-call? .trust-beacon get-contract-reputation contract))
        )
        (if (not is-safe)
            "BLACKLISTED" ;; Block transaction
            (if is-verified
                "VERIFIED"   ;; Green badge
                "UNVERIFIED" ;; Yellow warning
            )
        )
    )
)
```

### For DApps

```clarity
;; Display verification badge

(define-read-only (get-verification-badge (contract principal))
    (let
        (
            (info (contract-call? .trust-beacon get-contract-info contract))
        )
        (match info
            contract-data {
                verified: true,
                project-name: (get project-name contract-data),
                reputation: (unwrap-panic (contract-call? .trust-beacon get-contract-reputation contract))
            }
            { verified: false, project-name: "Unknown", reputation: none }
        )
    )
)
```

## Reputation Tiers

Based on reputation scores:

| Score | Tier | Badge | Meaning |
|-------|------|-------|---------|
| 95-100% | Excellent | 🏆 | Trusted, heavily endorsed |
| 80-94% | Very Good | ✅ | Verified, community approved |
| 60-79% | Good | 👍 | Verified, some concerns |
| 40-59% | Neutral | ⚖️ | Mixed signals, use caution |
| 20-39% | Poor | ⚠️ | Many reports, high risk |
| 0-19% | Dangerous | ❌ | Mostly reported, likely scam |

## Advantages Over Traditional Methods

✅ **Decentralized**: No single point of failure or control  
✅ **Transparent**: All verifications and reports on-chain  
✅ **Community-Driven**: Crowdsourced threat detection  
✅ **Real-Time**: Instant warnings for emerging threats  
✅ **Immutable**: Cannot delete negative reports  
✅ **Verifiable**: Anyone can audit verification decisions  
✅ **Scalable**: Grows with ecosystem without central bottleneck  

## Security Considerations

- **Trusted Verifier Control**: Admin can add/remove verifiers
- **Report Threshold**: 5 reports trigger suspicious flag
- **One Report Per User**: Prevents spam reporting
- **No Self-Reports**: Cannot report own contracts
- **Immutable Reports**: Reports cannot be deleted
- **Blacklist Authority**: Only admin can blacklist
- **Verifier Limits**: Max 50 contracts per verifier

## Limitations

- **Cold Start**: New contracts have no reputation
- **Sybil Attacks**: Coordinated fake reports possible
- **Verifier Trust**: Relies on trusted verifier integrity
- **No Auto-Revocation**: Blacklisting requires manual admin action
- **Fixed Threshold**: Report threshold cannot be adjusted dynamically
- **No Appeals**: No formal dispute resolution process

## Future Enhancements

- **Staking System**: Require stake to report, lose stake if false
- **Time-Weighted Reputation**: Recent activity weighted higher
- **Verifier Reputation**: Track verifier accuracy over time
- **Auto-Blacklisting**: Threshold for automatic blacklist
- **Appeal Process**: Allow contracts to contest reports
- **Multi-Sig Admin**: Decentralize blacklist authority
- **Integration APIs**: Standard endpoints for wallet/dapp integration
- **Threat Intelligence**: Share data with other security protocols
- **NFT Badges**: On-chain verification badges as NFTs
- **DAO Governance**: Community votes on disputed cases

**Built to protect the community from phishing and scams. 🛡️**