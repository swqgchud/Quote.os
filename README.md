# QuoteOS

Lead → quote → job software for home-service pros (HVAC, plumbing, electrical, general contracting).
Contractors use the app. **Customers only ever get text messages** and a single-page link to view and approve a quote.

- Zero npm dependencies. Node 22+, SQLite (built in). One process, one data folder.
- Contractor app: `/` · Customer quote page: `/q/<token>` · Request-a-quote page: `/r/<business-slug>`

## Run locally
```
npm start            # http://localhost:3000  (texts run in test mode: logged, not delivered)
npm test             # 15 end-to-end tests
npm run stats        # who has signed up and what they're doing
```

## Deploy (any host that runs Docker or Node 22)
1. Create a service from this folder (Dockerfile included). **Attach a persistent disk/volume** and mount it at `/data`.
2. Set env vars (see `.env.example`). At minimum: `APP_URL` (your public https URL, no trailing slash).
3. Point a domain at it. Done: share `APP_URL` with prospects.

Back up the `/data` folder (it holds `quoteos.db`). Single instance only (SQLite).

## Turn on real text messages (Twilio)
1. Create a Twilio account, buy a number (or Messaging Service).
2. **US carriers require registration (A2P 10DLC) before business texts are reliably delivered.** Start this early; approval takes days.
3. Set `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, and `TWILIO_FROM` (or `TWILIO_MESSAGING_SERVICE_SID`).
4. In Twilio, set the number's incoming-message webhook to `APP_URL/api/webhooks/twilio` (POST) so STOP/START replies update customers.
Until then the app shows a "test mode" banner and logs texts in the Text log.

## Turn on billing (Stripe)
1. Create three recurring prices (Basic $60, Professional $99, Premium $120, or edit `server/plans.js`).
2. Set `STRIPE_SECRET_KEY`, `STRIPE_PRICE_BASIC`, `STRIPE_PRICE_PROFESSIONAL`, `STRIPE_PRICE_PREMIUM`.
3. Add a webhook endpoint `APP_URL/api/webhooks/stripe` for: `checkout.session.completed`, `customer.subscription.deleted`, `invoice.payment_failed`, `invoice.paid`. Set `STRIPE_WEBHOOK_SECRET`.
4. Enable the Stripe customer portal so people can manage/cancel.
New accounts get a 30-day free trial with no card. After it ends, creating/sending is blocked until they subscribe; customers can still open quotes and their data is kept.

## What happens, step by step
1. Lead arrives (request page, or added by hand) → owner gets a text, the lead gets a confirmation text.
2. "Create quote" → price-book line items, tax, discount → "Text quote to customer".
3. Customer taps the link (no login) → owner gets "opened" text → customer approves or declines → owner gets a text.
4. Approval creates a job. Scheduling / starting / completing a job texts the customer.
5. Background tasks: one automatic reminder after 3 days, quotes expire on their date, owner nudge if a lead sits 30+ minutes.

## Compliance notes
Texts are only sent to customers marked as having agreed to texts (the request form captures consent; manual customers need the checkbox). Replying STOP blocks further texts. Get your own legal review of the consent wording and your terms before going live.
