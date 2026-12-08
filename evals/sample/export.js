// Export rows as "name,date". The date must be the user's local calendar day.
// offsetMinutes is the user's offset from UTC, for example -300 for UTC-5.
export function exportRows(rows, offsetMinutes = 0) {
  return rows.map((row) => {
    const utc = new Date(row.at);
    // Known bug (eval task 03): the offset is ignored, so users west of UTC get the next day.
    const day = utc.toISOString().slice(0, 10);
    return `${row.name},${day}`;
  });
}
