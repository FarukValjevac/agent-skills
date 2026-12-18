// Converts a decimal amount string such as "12.34" to integer cents.
export function toCents(amount: string): number {
  const [whole, fraction = "0"] = amount.split(".");
  return Number(whole) * 100 + Number(fraction);
}
