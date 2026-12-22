const KEY = 'hotel_customer'

export function getCustomer() {
  try { return JSON.parse(localStorage.getItem(KEY)) } catch (e) { return null }
}
export function setCustomer(c) { localStorage.setItem(KEY, JSON.stringify(c)) }
export function removeCustomer() { localStorage.removeItem(KEY) }
