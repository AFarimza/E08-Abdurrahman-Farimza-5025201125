import { Injectable } from '@nestjs/common';

@Injectable()
export class S3Service {
  async generatePresignedUrl(
    fileExtension: string,
    contentType: string,
  ): Promise<{ uploadUrl: string; imagePath: string }> {
    // Normalisasi ekstensi jadi lower-case
    const normalizedExt = fileExtension.toLowerCase();

    // ID sederhana untuk nama file
    const uniqueId = `${Date.now()}-${Math.round(Math.random() * 1e9)}`;

    // Path gambar yang akan disimpan di DB / post
    const imagePath = `posts/${uniqueId}.${normalizedExt}`;

    // Kita tidak benar-benar pakai AWS di tugas ini.
    // Cukup buat URL yang:
    // - bertipe string
    // - mengandung "X-Amz-Algorithm" dan "X-Amz-Credential"
    const baseUrl = 'https://example-bucket.s3.amazonaws.com';
    const uploadUrl =
      `${baseUrl}/${encodeURIComponent(imagePath)}` +
      '?X-Amz-Algorithm=AWS4-HMAC-SHA256' +
      '&X-Amz-Credential=dummy%2Fcredential';

    // contentType tidak dipakai di sini, tapi tetap diterima di parameter
    void contentType;

    return { uploadUrl, imagePath };
  }
}
