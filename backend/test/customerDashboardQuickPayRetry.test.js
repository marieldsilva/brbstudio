const test = require('node:test');
const assert = require('node:assert/strict');

const db = require('../config/db');
const bookingManagementModel = require('../models/bookingManagementModel');
const paymentModel = require('../models/paymentModel');
const quickpayService = require('../services/quickpayService');
const voucherRedemptionService = require('../services/voucherRedemptionService');

test('replays an existing QuickPay checkout request to restore its GCash QR details', async (t) => {
  const servicePath = require.resolve('../services/customerDashboardService');
  const originalWithTransaction = db.withTransaction;
  const originalLockById = bookingManagementModel.lockById;
  const originalFindPending = paymentModel.findPendingForBooking;
  const originalConsume = voucherRedemptionService.consumeForBooking;
  const originalAppBaseUrl = process.env.APP_BASE_URL;
  const originalSecretKey = process.env.QUICKPAY_SECRET_KEY;
  const checkoutKey = '1c6b3b0f-1234-4a56-8bcd-1234567890ab';
  let replayedRequest;

  db.withTransaction = async (work) => work({});
  bookingManagementModel.lockById = async () => ({
    id: 21,
    customerId: 7,
    status: 'To Pay',
    totalAmount: 1600,
    amountPaid: 0,
  });
  paymentModel.findPendingForBooking = async () => ({
    id: 38,
    type: 'Downpayment',
    method: 'GCash',
    referenceNumber: 'cs_8Q2M4X7RJK1V9TNC3H6PWZ5D',
    amount: 800,
    proofUrl: null,
  });
  voucherRedemptionService.consumeForBooking = async () => {};
  process.env.APP_BASE_URL = 'http://localhost:3000';
  process.env.QUICKPAY_SECRET_KEY = 'qp_test_unit';

  t.mock.method(quickpayService, 'getCheckout', async () => ({
    id: 'cs_8Q2M4X7RJK1V9TNC3H6PWZ5D',
    status: 'open',
    amount: 80000,
    currency: 'PHP',
    url: 'https://quickpayph.com/c/cs_8Q2M4X7RJK1V9TNC3H6PWZ5D',
    metadata: { checkout_key: checkoutKey },
  }));
  t.mock.method(quickpayService, 'createCheckout', async (input) => {
    replayedRequest = input;
    return {
      id: 'cs_8Q2M4X7RJK1V9TNC3H6PWZ5D',
      status: 'open',
      amount: 80000,
      currency: 'PHP',
      url: 'https://quickpayph.com/c/cs_8Q2M4X7RJK1V9TNC3H6PWZ5D',
      expires_at: '2026-11-29T01:00:00Z',
      qr: {
        channel: 'gcash',
        emv: 'gcash-qr-payload',
        image: 'data:image/png;base64,abc123',
        deeplink: 'gcash://pay',
      },
    };
  });

  delete require.cache[servicePath];
  const customerDashboardService = require(servicePath);
  t.after(() => {
    db.withTransaction = originalWithTransaction;
    bookingManagementModel.lockById = originalLockById;
    paymentModel.findPendingForBooking = originalFindPending;
    voucherRedemptionService.consumeForBooking = originalConsume;
    if (originalAppBaseUrl === undefined) delete process.env.APP_BASE_URL;
    else process.env.APP_BASE_URL = originalAppBaseUrl;
    if (originalSecretKey === undefined) delete process.env.QUICKPAY_SECRET_KEY;
    else process.env.QUICKPAY_SECRET_KEY = originalSecretKey;
    delete require.cache[servicePath];
  });

  const result = await customerDashboardService.startQuickPayPayment(7, 21);

  assert.equal(replayedRequest.idempotencyKey, checkoutKey);
  assert.equal(replayedRequest.channel, 'gcash');
  assert.equal(replayedRequest.metadata.checkout_key, checkoutKey);
  assert.equal(result.gcash.deeplink, 'gcash://pay');
  assert.equal(result.gcash.qrImage, 'data:image/png;base64,abc123');
});
