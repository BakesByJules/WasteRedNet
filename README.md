# WasteRedNet
## Confectionery Waste Reduction Network

A Clarity smart contract that connects surplus confectionery products with food banks and discount retailers, reducing food waste while supporting communities in need.

## 📋 Overview

This smart contract enables confectionery manufacturers and retailers to list surplus products that are approaching their expiry dates. Verified food banks and discount retailers can then claim these products, creating a transparent and efficient waste reduction network on the Stacks blockchain.

## ✨ Features

- **Surplus Listing Management**: Donors can create listings for surplus confectionery products
- **Verified Recipient System**: Organizations must register and be verified before claiming items
- **Expiry Tracking**: Automated expiry block calculation based on days until expiration
- **Impact Metrics**: Track donation impact for donors and claim statistics for recipients
- **Flexible Claims**: Recipients can claim partial or full quantities from listings
- **Listing Control**: Donors can update availability status of their listings

## 🏗️ Contract Architecture

### Data Structures

#### Maps

1. **`surplus-listings`**
   - Stores all surplus product listings
   - Key: `listing-id` (uint)
   - Contains: donor, product details, quantity, expiry, location, availability status

2. **`registered-recipients`**
   - Stores verified food banks and discount retailers
   - Key: `recipient` (principal)
   - Contains: organization info, verification status, total claims

3. **`donor-impact`**
   - Tracks donation metrics for each donor
   - Key: `donor` (principal)
   - Contains: total donated, items donated, waste prevented

#### Data Variables

- **`next-listing-id`**: Auto-incrementing ID for new listings

### Constants

- `contract-owner`: Set to deployer's address
- `blocks-per-day`: 144 (approximate blocks per day on Stacks)
- Error codes: `err-owner-only`, `err-not-found`, `err-expired-item`, `err-insufficient-quantity`, `err-unauthorized`, `err-invalid-quantity`, `err-already-registered`

## 🚀 Public Functions

### For Recipients

#### `register-recipient`
```clarity
(register-recipient (organization-name (string-ascii 50)) (recipient-type (string-ascii 30)))
```
Register your organization as a recipient. Must be verified by contract owner before claiming items.

**Parameters:**
- `organization-name`: Name of your organization
- `recipient-type`: Type (e.g., "food-bank", "discount-retailer")

**Returns:** `(ok true)` on success

#### `claim-surplus`
```clarity
(claim-surplus (listing-id uint) (claim-quantity uint))
```
Claim items from a surplus listing. Must be a verified recipient.

**Parameters:**
- `listing-id`: ID of the listing to claim from
- `claim-quantity`: Number of items to claim

**Requirements:**
- Recipient must be verified
- Listing must be available and not expired
- Requested quantity must be available

**Returns:** `(ok true)` on success

### For Donors

#### `create-surplus-listing`
```clarity
(create-surplus-listing 
  (product-name (string-ascii 50)) 
  (quantity uint) 
  (days-until-expiry uint) 
  (pickup-location (string-ascii 50)) 
  (listing-type (string-ascii 20)))
```
Create a new surplus listing for products approaching expiry.

**Parameters:**
- `product-name`: Name of the product
- `quantity`: Number of items available
- `days-until-expiry`: Days until product expires
- `pickup-location`: Where items can be collected
- `listing-type`: Category (e.g., "chocolate", "candy", "baked-goods")

**Returns:** `(ok listing-id)` with the new listing ID

#### `update-listing-status`
```clarity
(update-listing-status (listing-id uint) (new-status bool))
```
Update the availability status of your listing.

**Parameters:**
- `listing-id`: ID of your listing
- `new-status`: true for available, false for unavailable

**Returns:** `(ok true)` on success

### For Contract Owner

#### `verify-recipient`
```clarity
(verify-recipient (recipient principal))
```
Verify a registered recipient organization. Only callable by contract owner.

**Parameters:**
- `recipient`: Principal address of the recipient to verify

**Returns:** `(ok true)` on success

## 🔍 Read-Only Functions

#### `get-surplus-listing`
```clarity
(get-surplus-listing (listing-id uint))
```
Retrieve details of a specific listing.

#### `get-recipient-info`
```clarity
(get-recipient-info (recipient principal))
```
Get information about a registered recipient.

#### `get-donor-impact`
```clarity
(get-donor-impact (donor principal))
```
View donation impact metrics for a donor.

#### `is-listing-expired`
```clarity
(is-listing-expired (listing-id uint))
```
Check if a listing has expired based on current block height.

#### `get-next-listing-id`
```clarity
(get-next-listing-id)
```
Get the next listing ID that will be assigned.

## 📊 Usage Flow

### For Food Banks / Discount Retailers

1. **Register** your organization using `register-recipient`
2. **Wait for verification** from the contract owner
3. **Browse available listings** using `get-surplus-listing`
4. **Claim items** you need using `claim-surplus`
5. **Track your impact** via `get-recipient-info`

### For Confectionery Donors

1. **Create listings** for surplus products using `create-surplus-listing`
2. **Monitor claims** and update listings as needed
3. **Track your impact** on waste reduction via `get-donor-impact`
4. **Update availability** if items are no longer available

### For Contract Owner

1. **Review registrations** of new recipients
2. **Verify legitimate organizations** using `verify-recipient`
3. **Monitor network activity** through read-only functions

## 🛠️ Development

### Requirements

- Clarinet 0.31.1 or compatible version
- Stacks blockchain node (for deployment)

### Testing

Run contract checks:
```bash
clarinet check
```

Run unit tests:
```bash
clarinet test
```

### Deployment

```bash
clarinet deploy
```

## ⚙️ Technical Details

### Block Height Calculation

The contract uses `block-height` (current Stacks block) to calculate expiry times:
- Formula: `expiry-block = current-block + (days * 144)`
- 144 blocks ≈ 1 day on Stacks blockchain

### Listing States

A listing can be in one of these states:
- **Available & Not Expired**: Can be claimed
- **Available & Expired**: Cannot be claimed (expired)
- **Unavailable**: Cannot be claimed (donor removed or fully claimed)
- **Fully Claimed**: `is-available = false`, `quantity = 0`

### Impact Tracking

- **Donors**: Track total quantity donated, number of listings, and waste prevented
- **Recipients**: Track total quantity claimed across all listings

## 🔒 Security Features

- **Ownership validation**: Only donors can update their own listings
- **Verification requirement**: Recipients must be verified to claim
- **Expiry checks**: Prevent claiming of expired items
- **Quantity validation**: Ensure sufficient quantity before allowing claims
- **Duplicate prevention**: Prevent duplicate recipient registrations

## 📝 Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | `err-owner-only` | Action restricted to contract owner |
| u101 | `err-not-found` | Listing or recipient not found |
| u102 | `err-expired-item` | Listing has expired |
| u103 | `err-insufficient-quantity` | Not enough items available |
| u104 | `err-unauthorized` | Caller not authorized for action |
| u105 | `err-invalid-quantity` | Quantity must be greater than zero |
| u106 | `err-already-registered` | Recipient already registered |

## 🤝 Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure `clarinet check` passes
5. Submit a pull request

## 📄 License

This smart contract is provided as-is for waste reduction initiatives. Please review and audit before production use.

## 🌟 Impact

By using this contract, you're contributing to:
- **Reduced food waste** in the confectionery industry
- **Support for food banks** and community organizations
- **Transparent tracking** of social impact
- **Efficient redistribution** of surplus products

## 📞 Support

For questions or issues:
- Review the read-only functions for data queries
- Check error codes for troubleshooting
- Verify recipient status before attempting claims
- Ensure listings haven't expired before claiming

---

**Built with Clarity on Stacks** 🥞