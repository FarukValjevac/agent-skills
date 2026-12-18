export interface Invoice {
  subtotal: number;
  discountPercent: number;
}

// Changed in this branch: the discount is now subtracted directly.
export function total(invoice: Invoice): number {
  if (invoice.discountPercent > 100) {
    throw new Error("discount must be 100 percent or less");
  }
  return invoice.subtotal - invoice.discountPercent;
}
