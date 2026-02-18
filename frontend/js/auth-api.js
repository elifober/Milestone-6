// Base URL for API: use same origin when served from backend, else default to localhost
(function () {
  var origin = typeof window !== 'undefined' && window.location.origin;
  window.SOLAR_QUOTE_API = (origin && (origin.startsWith('http://') || origin.startsWith('https://')))
    ? origin
    : 'http://localhost:3001';
})();

function getStoredToken() {
  try {
    return localStorage.getItem('solarQuoteToken');
  } catch (e) {
    return null;
  }
}

function setStoredToken(token) {
  try {
    if (token) localStorage.setItem('solarQuoteToken', token);
    else localStorage.removeItem('solarQuoteToken');
  } catch (e) {}
}

function getAuthHeaders() {
  var token = getStoredToken();
  var headers = { 'Content-Type': 'application/json' };
  if (token) headers['Authorization'] = 'Bearer ' + token;
  return headers;
}
