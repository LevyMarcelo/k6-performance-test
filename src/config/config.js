const baseUrl = (__ENV.BASE_URL || '').trim().replace(/\/+$/, '');

if (!baseUrl) {
  throw new Error('BASE_URL must be configured.');
}

export const config = {
  baseUrl,
};
