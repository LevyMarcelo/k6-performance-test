import http from 'k6/http';

export function getQuotes(baseUrl) {
  return http.get(`${baseUrl}/api/quotes`);
}
