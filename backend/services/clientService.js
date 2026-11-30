const AppError = require('./appError');
const clientModel = require('../models/clientModel');
const { toCents, fromCents } = require('./money');

const DEFAULT_PAGE_SIZE = 10;
const MAX_PAGE_SIZE = 50;
const MAX_SEARCH_LENGTH = 100;

const asText = (value) => String(value ?? '').trim();

function readListQuery(query) {
  const sort = asText(query.sort) || clientModel.DEFAULT_SORT;

  if (!(sort in clientModel.SORT_ORDERS)) {
    throw new AppError('Unknown sort option.', 400, { sort: 'Unknown sort option.' });
  }

  return {
    search: asText(query.search).slice(0, MAX_SEARCH_LENGTH),
    sort,
    page: parsePositiveInteger(query.page, 1),
    pageSize: Math.min(parsePositiveInteger(query.pageSize, DEFAULT_PAGE_SIZE), MAX_PAGE_SIZE),
  };
}

function toClientEntry(row) {
  return {
    id: row.id,
    name: toFullName(row),
    email: row.email,
    contactNumber: row.contactNumber,
    totalBookings: row.totalBookings,
    completedBookings: row.completedBookings,
    totalPaid: fromCents(toCents(row.totalPaid)),
    lastBookingDate: row.lastBookingDate,
    hasOngoingWorkshop: Boolean(row.hasOngoingWorkshop),
  };
}

async function listClients(query = {}) {
  const { search, sort, page, pageSize } = readListQuery(query);

  const [rows, total, summary] = await Promise.all([
    clientModel.findPage({ search, sort, limit: pageSize, offset: (page - 1) * pageSize }),
    clientModel.countMatching(search),
    clientModel.findSummary(),
  ]);

  return {
    clients: rows.map(toClientEntry),
    page,
    pageSize,
    total,
    summary: {
      totalClients: summary.totalClients,
      repeatClients: Number(summary.repeatClients),
      activeClients: Number(summary.activeClients),
    },
  };
}

module.exports = { listClients };
