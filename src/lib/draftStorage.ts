const PREFIX = 'maetamwit_lms_draft_v1';

function draftKey(studentCode: string, worksheetId: string): string {
  return `${PREFIX}:${studentCode}:${worksheetId}`;
}

export function loadLocalDraft(
  studentCode: string,
  worksheetId: string
): Record<string, unknown> | null {
  try {
    const raw = localStorage.getItem(draftKey(studentCode, worksheetId));
    if (!raw) return null;
    const parsed = JSON.parse(raw);
    return parsed && typeof parsed === 'object' ? (parsed as Record<string, unknown>) : null;
  } catch {
    return null;
  }
}

export function saveLocalDraft(
  studentCode: string,
  worksheetId: string,
  answers: Record<string, unknown>
): void {
  try {
    localStorage.setItem(draftKey(studentCode, worksheetId), JSON.stringify(answers));
  } catch {
    // Ignore quota errors cleanly
  }
}

export function clearLocalDraft(studentCode: string, worksheetId: string): void {
  try {
    localStorage.removeItem(draftKey(studentCode, worksheetId));
  } catch {
    // Ignore storage errors
  }
}
