import test from "node:test";
import assert from "node:assert/strict";
import {
  normalizeDateTimeLabel,
  createVerificationStamp,
  formatStampText,
} from "./stamp.js";

test("strips legacy (Automated) suffix regardless of casing or spacing", () => {
  assert.equal(normalizeDateTimeLabel("Date & Time: (Automated)"), "Date & Time:");
  assert.equal(normalizeDateTimeLabel("Date & Time (automated)"), "Date & Time:");
  assert.equal(normalizeDateTimeLabel("  (AUTOMATED)  "), "Date & Time:");
});

test("preserves canonical signatory, institution, and export surface", () => {
  const stamp = createVerificationStamp({
    surface: "SlideDeckView",
    dateTimeLabel: "Date & Time: (automated)",
    timestamp: "2026-12-19 14:11 EAT",
  });

  assert.equal(stamp.signatory, "Azanaw Eskeziaw Alemneh");
  assert.equal(stamp.institution, "Bahir Dar Special Boarding School");
  assert.equal(stamp.surface, "SlideDeckView");
  assert.equal(stamp.dateTimeLabel, "Date & Time:");

  const formatted = formatStampText(stamp);
  assert.match(formatted, /Date & Time: 2026-12-19 14:11 EAT/);
  assert.doesNotMatch(formatted, /automated/i);
});
