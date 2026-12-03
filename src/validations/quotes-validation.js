import { check } from 'k6';

export function validateQuotes(response) {
  return check(response, {
    'Get status is 200': (r) => r.status === 200,
    'Get contains quotes': (r) => Array.isArray(r.json('quotes')),
    'All quotes are strings': (r) =>
      r.json('quotes').every((quote) => typeof quote === 'string'),
  });
}
