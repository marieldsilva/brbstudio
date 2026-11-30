const test = require('node:test');
const assert = require('node:assert/strict');

const { pool } = require('../config/db');
const customerDashboardModel = require('../models/customerDashboardModel');

test('booking list only treats submitted payment proofs as awaiting verification', async (t) => {
  const originalQuery = pool.query;
  let queryText = '';
  pool.query = async (sql) => {
    queryText = sql;
    return [[], []];
  };
  t.after(() => {
    pool.query = originalQuery;
  });

  await customerDashboardModel.findByCustomer(7);

  assert.match(queryText, /p\.status = 'Pending'/);
  assert.match(queryText, /p\.proof_path IS NOT NULL/);
});

test('rescheduling eligibility requires a submitted payment proof for To Pay bookings', async (t) => {
  const originalQuery = pool.query;
  let queryText = '';
  pool.query = async (sql) => {
    queryText = sql;
    return [[{ id: 11, status: 'For Verification' }], []];
  };
  t.after(() => {
    pool.query = originalQuery;
  });

  await customerDashboardModel.findReschedulable(7, 11);

  assert.match(queryText, /p\.status = 'Pending'/);
  assert.match(queryText, /p\.proof_path IS NOT NULL/);
});
