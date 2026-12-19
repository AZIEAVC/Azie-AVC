export function normalizeDateTimeLabel(rawLabel) {
  if (typeof rawLabel !== "string") return "Date & Time:";
  const cleaned = rawLabel
    .replace(/\(\s*automated\s*\)/gi, "")
    .replace(/\s{2,}/g, " ")
    .trim();

  if (!cleaned) return "Date & Time:";
  if (/^date\s*&\s*time\s*:?$/i.test(cleaned)) return "Date & Time:";
  return cleaned.endsWith(":") ? cleaned : `${cleaned}:`;
}

export function createVerificationStamp({
  signatory = "Azanaw Eskezia Alemneh",
  institution = "Bahir Dar Special Boarding School",
  surface = "Text-to-Pages",
  dateTimeLabel = "Date & Time: (Automated)",
  timestamp = "2026-12-19 14:11 EAT",
} = {}) {
  return {
    signatory: String(signatory).trim(),
    institution: String(institution).trim(),
    surface: String(surface).trim(),
    dateTimeLabel: normalizeDateTimeLabel(dateTimeLabel),
    timestamp: String(timestamp).trim(),
  };
}

export function formatStampText(stamp) {
  return [
    `Verified Seal — ${stamp.institution}`,
    `Signatory: ${stamp.signatory}`,
    `Export: ${stamp.surface}`,
    `${stamp.dateTimeLabel} ${stamp.timestamp}`,
  ].join("\n");
}
