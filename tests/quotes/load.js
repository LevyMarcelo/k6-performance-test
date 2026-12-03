import { sleep } from 'k6';
import { config } from '../../src/config/config.js';
import { getQuotes } from '../../src/requests/quotes-request.js';
import { validateQuotes } from '../../src/validations/quotes-validation.js';

const loadVus = 2;
const rampDownVus = 0;
const iterationSleep = 1;

export const options = {
  scenarios: {
    load: {
      executor: 'ramping-vus',
      stages: [
        { duration: '5s', target: loadVus },
        { duration: '30s', target: loadVus },
        { duration: '5s', target: rampDownVus },
      ],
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
  sleep(iterationSleep);
}
