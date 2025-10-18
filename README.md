# Biotech-Chain IP Registry

A decentralized smart contract for registering and protecting intellectual property rights in genetic sequences and biotechnology innovations on the Stacks blockchain.

## Overview

Biotech-Chain provides a transparent, immutable registry for biotechnology intellectual property. The system enables researchers, institutions, and companies to register genetic sequences, grant licenses, and establish provable ownership of their innovations on the blockchain.

## Features

### IP Registration
- Register genetic sequences with cryptographic hash verification
- Prevent duplicate registrations through sequence hash mapping
- Set patent duration periods
- Control public/private visibility of innovations
- Include detailed descriptions and innovation type classifications

### Ownership Management
- Establish provable ownership of registered IP
- Transfer ownership between parties
- Query all IP assets owned by an address
- Maintain complete ownership history on-chain

### Licensing System
- Grant time-bound licenses to third parties
- Set custom license durations
- Revoke licenses when necessary
- Track active and inactive licenses
- Verify licensing rights programmatically

### Security and Access Control
- Owner-only operations for sensitive functions
- Authorization validation on all state-changing operations
- Patent expiration enforcement
- Protection against unauthorized transfers

## Contract Functions

### Read-Only Functions

#### get-ip-details
```clarity
(get-ip-details (ip-id uint))
```
Returns complete details of a registered IP including owner, sequence hash, innovation type, description, registration date, patent expiration, and visibility status.

#### get-owner-ips
```clarity
(get-owner-ips (owner principal))
```
Returns a list of all IP IDs owned by a specific principal.

#### get-license
```clarity
(get-license (ip-id uint) (licensee principal))
```
Returns license details for a specific IP and licensee combination.

#### get-ip-count
```clarity
(get-ip-count)
```
Returns the total number of registered IPs in the system.

#### check-sequence-exists
```clarity
(check-sequence-exists (seq-hash (buff 32)))
```
Checks if a genetic sequence hash has already been registered.

#### is-ip-owner
```clarity
(is-ip-owner (ip-id uint) (user principal))
```
Verifies if a user is the owner of a specific IP.

### Public Functions

#### register-ip
```clarity
(register-ip 
    (sequence-hash (buff 32))
    (innovation-type (string-ascii 50))
    (description (string-utf8 500))
    (patent-duration uint)
    (is-public bool))
```
Registers a new biotechnology innovation or genetic sequence. Returns the newly created IP ID.

**Parameters:**
- `sequence-hash`: 32-byte cryptographic hash of the genetic sequence
- `innovation-type`: Classification of the innovation (max 50 characters)
- `description`: Detailed description of the innovation (max 500 characters)
- `patent-duration`: Number of blocks until patent expiration
- `is-public`: Whether the IP is publicly visible

#### transfer-ip
```clarity
(transfer-ip (ip-id uint) (new-owner principal))
```
Transfers ownership of an IP to a new principal. Only callable by current owner.

#### grant-license
```clarity
(grant-license 
    (ip-id uint)
    (licensee principal)
    (duration uint))
```
Grants a time-bound license to use the IP. Only callable by IP owner.

**Parameters:**
- `ip-id`: The IP identifier
- `licensee`: Principal receiving the license
- `duration`: Number of blocks until license expiration

#### revoke-license
```clarity
(revoke-license (ip-id uint) (licensee principal))
```
Revokes an active license. Only callable by IP owner.

#### update-ip-visibility
```clarity
(update-ip-visibility (ip-id uint) (new-visibility bool))
```
Changes the public/private visibility status of an IP. Only callable by IP owner.

## Error Codes

- `u100`: Operation requires contract owner privileges
- `u101`: Requested IP not found
- `u102`: IP or sequence already exists
- `u103`: Unauthorized action
- `u104`: Invalid input provided
- `u105`: Resource not available (e.g., patent expired)

## Data Structures

### IP Registry Entry
- `owner`: Principal address of the IP owner
- `sequence-hash`: 32-byte cryptographic hash of the genetic sequence
- `innovation-type`: Classification string (max 50 chars)
- `description`: UTF-8 description (max 500 chars)
- `registration-date`: Block height at registration
- `patent-expires`: Block height when patent expires
- `is-public`: Visibility flag

### License Entry
- `granted-by`: Principal who granted the license
- `grant-date`: Block height when license was granted
- `expiry-date`: Block height when license expires
- `is-active`: Current license status

## Use Cases

### Academic Research
Researchers can register novel genetic sequences discovered during studies, establishing priority and enabling collaboration through selective licensing.

### Pharmaceutical Development
Biotechnology companies can protect proprietary genetic modifications and therapeutic sequences while managing licensing agreements with research partners.

### Agricultural Innovation
Organizations developing genetically modified crops can register their innovations and control commercial licensing of their intellectual property.

### Collaborative Research
Multiple institutions can use the licensing system to establish clear usage rights for shared research materials and genetic databases.

## Deployment

This contract is written in Clarity for deployment on the Stacks blockchain. To deploy:

1. Ensure you have a Stacks wallet with STX tokens for deployment fees
2. Use the Clarinet development tool or Stacks Explorer to deploy
3. Verify the contract deployment and note the contract address
4. Begin registering IP assets

## Security Considerations

- All genetic sequences should be hashed before registration to protect sensitive data
- Patent durations should be carefully considered based on regulatory requirements
- License agreements should be clearly documented off-chain to supplement on-chain records
- Regular audits of ownership and licensing status are recommended
- Consider implementing additional access controls for sensitive applications

## Future Enhancements

Potential additions to the system could include:
- Integration with legal contract storage systems
- Royalty payment mechanisms for licensed use
- Multi-signature requirements for high-value IP transfers
- Integration with scientific publication databases
- Automated patent renewal systems
- Dispute resolution mechanisms

## License

This smart contract is provided as-is for biotechnology intellectual property management. Users should consult legal professionals regarding intellectual property law compliance in their jurisdiction.

## Contributing

Contributions to improve the contract are welcome. Please ensure all changes maintain backward compatibility and include appropriate test coverage.

## Support

For questions or issues regarding the Biotech-Chain IP Registry, please consult the Stacks documentation and Clarity language reference.