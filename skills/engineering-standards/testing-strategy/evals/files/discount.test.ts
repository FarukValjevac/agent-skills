import { describe, expect, it } from "vitest";
import { total } from "./discount.js";

describe("total", () => {
  it("applies a percentage discount", () => {
    expect(total({ subtotal: 200, discountPercent: 10 })).toBe(180);
  });

  it("rejects a discount over 100 percent", () => {
    expect(() => total({ subtotal: 200, discountPercent: 150 })).toThrow(/discount/);
  });
});
