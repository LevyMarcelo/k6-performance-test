import { config } from '../../src/config/config.js';
import { getQuotes } from '../../src/requests/quotes-request.js';
import { validateQuotes } from '../../src/validations/quotes-validation.js';

const smokeVus = 1;
const smokeIterationsPerVu = 1;

export const options = {
  scenarios: { 
    smoke: {
      executor: 'per-vu-iterations',
      vus: smokeVus,
      iterations: smokeIterationsPerVu,
    },
  },
  thresholds: {
    checks: ['rate==1'],
    http_req_failed: ['rate==0'],
  },
};

export default function () {
  const response = getQuotes(config.baseUrl);
  validateQuotes(response);
}
