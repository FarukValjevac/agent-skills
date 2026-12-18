import type { Invoice } from "./types.js";

export function firstInvoiceNumber(invoices: Invoice[]): string {
  const first = invoices[0];
  // error TS18048: 'first' is possibly 'undefined'.
  return first.number;
}
