# GCash Payment Integration Setup Guide

## Overview
This guide will help you set up GCash payment integration for the SkillSwap transactions system.

## Prerequisites
1. GCash merchant account
2. GCash API credentials (API Key, Secret Key, Merchant ID)
3. PHP with cURL extension enabled

## Step-by-Step Setup

### 1. Get GCash Credentials
- Sign up for a GCash merchant account at https://business.gcash.com
- Retrieve your:
  - API Key
  - Secret Key
  - Merchant ID

### 2. Configure GCash Settings
Edit `config/gcash.php` and replace:
```php
define('GCASH_API_KEY', 'your_gcash_api_key_here');
define('GCASH_SECRET_KEY', 'your_gcash_secret_key_here');
define('GCASH_MERCHANT_ID', 'your_merchant_id_here');
define('GCASH_WEBHOOK_SECRET', 'your_webhook_secret_here');
```

### 3. Setup Database
Run the migration SQL to create the gcash_payments table:
```sql
-- Execute the SQL from: database_migrations/gcashpay.sql
```

Or manually in phpMyAdmin:
1. Go to your skillswapdb database
2. Create a new query
3. Copy and paste the SQL from `database_migrations/gcashpay.sql`
4. Execute the query

### 4. Configure Webhook URL
In GCash Dashboard:
1. Go to Settings → Webhooks
2. Set webhook URL to: `http://yourserver.com/Pagsuyuin/webhooks/gcash_webhook.php`
3. Subscribe to events:
   - payment.completed
   - payment.failed
   - payment.cancelled

### 5. Environment Settings
Update webhook URL in `config/gcash.php`:
```php
define('GCASH_WEBHOOK_URL', 'http://your-domain.com/Pagsuyuin/webhooks/gcash_webhook.php');
define('GCASH_SUCCESS_URL', 'http://your-domain.com/Pagsuyuin/app/Views/transactions.php?payment_success=1');
define('GCASH_FAILURE_URL', 'http://your-domain.com/Pagsuyuin/app/Views/transactions.php?payment_failed=1');
define('GCASH_CANCEL_URL', 'http://your-domain.com/Pagsuyuin/app/Views/transactions.php?payment_cancelled=1');
```

## Testing

### Development/Sandbox Mode
For testing, use GCash Sandbox:
```php
// In config/gcash.php, comment out production and use:
define('GCASH_API_URL', 'https://sandbox.gcash.com');
```

### Test Payment Flow
1. Go to Transactions page
2. Find a pending transaction (as a client)
3. Click "Pay with GCash"
4. You'll be redirected to GCash payment page
5. Complete the payment (use sandbox test credentials)
6. You'll be redirected back to transactions page with payment confirmation

## Files Created/Modified

### New Files:
- `config/gcash.php` - GCash configuration
- `app/Controllers/GCashPaymentController.php` - Payment controller
- `app/Controllers/initiate_payment.php` - Payment initiation endpoint
- `webhooks/gcash_webhook.php` - Webhook handler for payment notifications
- `database_migrations/gcashpay.sql` - Database migration

### Modified Files:
- `app/Views/transactions.php` - Updated with GCash payment button
- `public/css/transactions.css` - (optional styling updates)

## API Endpoints

### Initiate Payment
**POST** `/app/Controllers/initiate_payment.php`
```
Parameters:
- transaction_id (required): Transaction ID to pay

Response:
{
  "success": true,
  "payment_url": "https://gcash.com/pay/...",
  "payment_id": "GCP_xxx"
}
```

### Webhook Receiver
**POST** `/webhooks/gcash_webhook.php`
- Receives payment notifications from GCash
- Automatically updates transaction status
- Requires valid X-GCASH-SIGNATURE header

## Payment Flow

```
Client clicks "Pay with GCash"
         ↓
Initiate payment request to initiate_payment.php
         ↓
GCash API creates payment session
         ↓
Redirect to GCash payment page
         ↓
Client enters payment details
         ↓
GCash processes payment
         ↓
Webhook notification sent to your server
         ↓
Payment status updated in database
         ↓
Client redirected back to transactions page
         ↓
Receipt available for download
```

## Troubleshooting

### Payment Not Completing
- Check if webhook URL is accessible from GCash servers
- Verify API credentials are correct
- Check error logs in `/app/logs/` or browser console

### Webhook Not Receiving
- Ensure webhook URL is publicly accessible (not localhost)
- Verify webhook secret matches in GCash Dashboard
- Check server firewall allows connections from GCash IP addresses

### Payment Already Marked as Paid
- Check `gcash_payments` table for status
- Ensure unique transaction_id constraint

## Production Checklist

- [ ] Update production GCash API URL
- [ ] Use production API credentials
- [ ] Test payment flow end-to-end
- [ ] Configure SSL/HTTPS on webhook URL
- [ ] Set up error logging and monitoring
- [ ] Test failed payment handling
- [ ] Verify webhook signature validation
- [ ] Test receipt generation after payment
- [ ] Backup database before going live

## Support

For GCash API documentation: https://api.gcash.com/docs
For issues: Check logs and webhook status in GCash Dashboard
