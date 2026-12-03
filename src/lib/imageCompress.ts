const MAX_WIDTH = 1280;
const TARGET_MAX_BYTES = 300 * 1024; // <= 300 KB client-side target

export async function compressImageForUpload(file: File): Promise<Blob> {
  if (!file.type.startsWith('image/')) {
    throw new Error('กรุณาเลือกไฟล์รูปภาพ (JPG, PNG หรือ WebP) เท่านั้น');
  }

  const bitmap = await createImageBitmap(file);
  const scale = bitmap.width > MAX_WIDTH ? MAX_WIDTH / bitmap.width : 1;
  const width = Math.max(1, Math.round(bitmap.width * scale));
  const height = Math.max(1, Math.round(bitmap.height * scale));

  const canvas = document.createElement('canvas');
  canvas.width = width;
  canvas.height = height;
  const ctx = canvas.getContext('2d');
  if (!ctx) throw new Error('เบราว์เซอร์ไม่รองรับการย่อขนาดภาพ');

  ctx.drawImage(bitmap, 0, 0, width, height);
  bitmap.close();

  const qualities = [0.82, 0.72, 0.6, 0.48, 0.36];
  let bestBlob: Blob | null = null;
  for (const q of qualities) {
    const blob = await new Promise<Blob | null>((resolve) =>
      canvas.toBlob((b) => resolve(b), 'image/jpeg', q)
    );
    if (!blob) continue;
    bestBlob = blob;
    if (blob.size <= TARGET_MAX_BYTES) return blob;
  }

  if (!bestBlob) throw new Error('ไม่สามารถย่อขนาดภาพได้');
  return bestBlob;
}
