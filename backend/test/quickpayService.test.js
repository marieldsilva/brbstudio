const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const test = require('node:test');
const quickpayService = require('../services/quickpayService');

test('verifies QuickPay webhook signatures and rejects stale or altered deliveries', () => {
  const secret = 'whsec_test_secret';
  const now = Date.now();
  const timestamp = Math.floor(now / 1000);
  const body = Buffer.from('{"type":"checkout.paid"}');
  const digest = crypto
    .createHmac('sha256', secret)
    .update(`${timestamp}.`)
    .update(body)
    .digest('hex');
  const header = `t=${timestamp},v1=${digest}`;

  assert.equal(quickpayService.verifyWebhookSignature(body, header, secret, now), true);
  assert.equal(quickpayService.verifyWebhookSignature(Buffer.from('{}'), header, secret, now), false);
  assert.equal(quickpayService.verifyWebhookSignature(body, header, secret, now - 301_000), false);
  assert.equal(quickpayService.verifyWebhookSignature(body, 'invalid', secret, now), false);
});

test('creates a fixed-amount QuickPay checkout with idempotency', async (t) => {
  const originalKey = process.env.QUICKPAY_SECRET_KEY;
  process.env.QUICKPAY_SECRET_KEY = 'qp_test_unit';
  t.after(() => {
    if (originalKey === undefined) delete process.env.QUICKPAY_SECRET_KEY;
    else process.env.QUICKPAY_SECRET_KEY = originalKey;
  });

  let requestUrl;
  let requestOptions;
  t.mock.method(globalThis, 'fetch', async (url, options) => {
    requestUrl = url;
    requestOptions = options;
    return {
      ok: true,
      json: async () => ({
        id: 'cs_8Q2M4X7RJK1V9TNC3H6PWZ5D',
        status: 'open',
        amount: 125000,
        currency: 'PHP',
        url: 'https://quickpayph.com/c/cs_8Q2M4X7RJK1V9TNC3H6PWZ5D',
        qr: {
          channel: 'gcash',
          emv: 'gcash-qr-payload',
          image: 'data:image/png;base64,abc123',
          deeplink: 'gcash://pay',
        },
      }),
    };
  });

  const checkout = await quickpayService.createCheckout({
    amountCents: 125000,
    reference: 'BRB-17',
    description: 'Booking downpayment',
    successUrl: 'https://studio.example/customer/html/my-bookings.html',
    cancelUrl: 'https://studio.example/customer/html/my-bookings.html',
    metadata: { booking_id: '17' },
    idempotencyKey: 'checkout-key',
    channel: 'gcash',
  });

  assert.equal(requestUrl, 'https://quickpayph.com/api/v1/checkouts');
  assert.equal(requestOptions.headers.Authorization, 'Bearer qp_test_unit');
  assert.equal(requestOptions.headers['Idempotency-Key'], 'checkout-key');
  assert.deepEqual(JSON.parse(requestOptions.body), {
    amount: 125000,
    reference: 'BRB-17',
    description: 'Booking downpayment',
    success_url: 'https://studio.example/customer/html/my-bookings.html',
    cancel_url: 'https://studio.example/customer/html/my-bookings.html',
    metadata: { booking_id: '17' },
    channel: 'gcash',
  });
  assert.equal(checkout.id, 'cs_8Q2M4X7RJK1V9TNC3H6PWZ5D');
  assert.equal(checkout.qr.deeplink, 'gcash://pay');
});

test('rejects a checkout response with an insecure URL or mismatched amount', async (t) => {
  const originalKey = process.env.QUICKPAY_SECRET_KEY;
  process.env.QUICKPAY_SECRET_KEY = 'qp_test_unit';
  t.after(() => {
    if (originalKey === undefined) delete process.env.QUICKPAY_SECRET_KEY;
    else process.env.QUICKPAY_SECRET_KEY = originalKey;
  });

  t.mock.method(globalThis, 'fetch', async () => ({
    ok: true,
    json: async () => ({
      id: 'cs_8Q2M4X7RJK1V9TNC3H6PWZ5D',
      status: 'open',
      amount: 100000,
      currency: 'PHP',
      url: 'http://quickpayph.com/c/checkout',
    }),
  }));

  await assert.rejects(
    quickpayService.createCheckout({
      amountCents: 125000,
      reference: 'BRB-17',
      description: 'Booking downpayment',
      metadata: {},
      idempotencyKey: 'checkout-key',
    }),
    /invalid checkout response/i
  );
});

test('rejects a GCash checkout response without safe app and QR details', async (t) => {
  const originalKey = process.env.QUICKPAY_SECRET_KEY;
  process.env.QUICKPAY_SECRET_KEY = 'qp_test_unit';
  t.after(() => {
    if (originalKey === undefined) delete process.env.QUICKPAY_SECRET_KEY;
    else process.env.QUICKPAY_SECRET_KEY = originalKey;
  });

  t.mock.method(globalThis, 'fetch', async () => ({
    ok: true,
    json: async () => ({
      id: 'cs_8Q2M4X7RJK1V9TNC3H6PWZ5D',
      status: 'open',
      amount: 125000,
      currency: 'PHP',
      url: 'https://quickpayph.com/c/cs_8Q2M4X7RJK1V9TNC3H6PWZ5D',
      qr: {
        channel: 'gcash',
        emv: 'gcash-qr-payload',
        image: 'data:image/png;base64,abc123',
        deeplink: 'javascript:alert(1)',
      },
    }),
  }));

  await assert.rejects(
    quickpayService.createCheckout({
      amountCents: 125000,
      reference: 'BRB-17',
      description: 'Booking downpayment',
      metadata: {},
      idempotencyKey: 'checkout-key',
      channel: 'gcash',
    }),
    /invalid GCash payment response/i
  );
});

test('accepts a GCash QR response when the app deeplink is unavailable', async (t) => {
  const originalKey = process.env.QUICKPAY_SECRET_KEY;
  process.env.QUICKPAY_SECRET_KEY = 'qp_test_unit';
  t.after(() => {
    if (originalKey === undefined) delete process.env.QUICKPAY_SECRET_KEY;
    else process.env.QUICKPAY_SECRET_KEY = originalKey;
  });

  t.mock.method(globalThis, 'fetch', async () => ({
    ok: true,
    json: async () => ({
      id: 'cs_8Q2M4X7RJK1V9TNC3H6PWZ5D',
      status: 'open',
      amount: 125000,
      currency: 'PHP',
      url: 'https://quickpayph.com/c/cs_8Q2M4X7RJK1V9TNC3H6PWZ5D',
      qr: {
        channel: 'gcash',
        emv: 'gcash-qr-payload',
        image: 'data:image/png;base64,abc123',
      },
    }),
  }));

  const checkout = await quickpayService.createCheckout({
    amountCents: 125000,
    reference: 'BRB-17',
    description: 'Booking downpayment',
    metadata: {},
    idempotencyKey: 'checkout-key',
    channel: 'gcash',
  });

  assert.equal(checkout.qr.channel, 'gcash');
  assert.equal(checkout.qr.deeplink, undefined);
});
