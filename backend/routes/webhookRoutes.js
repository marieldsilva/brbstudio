const express = require('express');
const quickpayWebhookController = require('../controllers/quickpayWebhookController');

const router = express.Router();

router.post(
  '/quickpay',
  express.raw({ type: 'application/json', limit: '64kb' }),
  quickpayWebhookController.handle
);

module.exports = router;
