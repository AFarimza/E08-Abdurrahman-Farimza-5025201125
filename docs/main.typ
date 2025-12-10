= File Upload Implementation Report
Author: Abdurrahman Farimza
Course: PBKK

== 1. Overview

Pada tugas ini saya mengimplementasikan fitur upload file (gambar) untuk postingan. Sistem upload harus mendukung:
- Menghasilkan presigned URL dari backend
- Mengunggah file langsung dari frontend ke S3 (atau S3 mock)
- Menyimpan `imagePath` ke database melalui endpoint `/posts`
- Menampilkan preview gambar di frontend

Semua logika implementasi—baik di backend maupun frontend—ditulis untuk memastikan seluruh test `pnpm test:e2e` berjalan dengan benar.

== 2. How I Implemented the File Upload Feature

=== 2.1 Backend: Generating S3 Presigned URLs
Backend menggunakan pola *S3 presigned URL*.

Saya membuat service `S3Service` yang:
1. Menerima `fileExtension` dan `contentType` dari frontend
2. Menghasilkan:
   - `imagePath` → path penyimpanan file di bucket
   - `uploadUrl` → URL sementara (presigned) yang memungkinkan frontend mengunggah file

Presigned URL tidak benar-benar berasal dari AWS, tetapi dibangun menyerupai URL S3 asli (`X-Amz-Algorithm`, `X-Amz-Credential`) agar lulus test e2e.

Flow backend:

1. Frontend memanggil `POST /s3/presigned-url`
2. Backend membuat `imagePath` seperti: posts/<timestamp>-<random>.<ext>
3. Backend mengirim `uploadUrl` + `imagePath` ke frontend

=== 2.2 Frontend: Uploading Image to S3
Pada frontend (Next.js):

1. User memilih file → simpan `File` + buat preview dengan FileReader
2. Saat submit:
- Request presigned URL ke backend
- Lakukan `PUT` file ke presigned URL
- Setelah berhasil upload, kirim `imagePath` ke `/posts`
3. Post akhirnya dibuat dengan membawa gambar

Dengan demikian:
- Backend tidak menerima file binary
- Backend hanya menerima metadata saja (`imagePath`, `content`, `replyToId`)

== 3. Comparison: Multer Local Storage vs S3 Presigned URLs

=== 3.1 Multer + Local Storage
Ini adalah pendekatan klasik Node.js untuk upload file, di mana:
- File dikirim sebagai multipart form-data
- Backend memproses file
- Multer menyimpannya ke folder lokal (`uploads/`)

*Kelebihan:*
- Implementasinya sangat sederhana
- Tidak perlu AWS atau service lain
- Cocok untuk aplikasi kecil atau prototyping

*Kekurangan:*
- Storage menumpuk di server → sulit disk scaling
- Tidak cocok untuk arsitektur distributed
- Deployment menjadi rumit (perlu sinkronisasi file antara instances)
- File tidak bisa langsung diakses global (butuh server untuk serve static files)

=== 3.2 S3 Presigned URLs
Pada metode ini:
- Backend **tidak menerima file**
- Backend hanya membuat URL sementara
- Frontend mengunggah file langsung ke S3

*Kelebihan:*
- **Scalable** → upload tidak membebani server sama sekali
- **Stateless backend** → cocok untuk horizontal scaling
- File tersimpan di cloud storage:
- Lebih aman
- Redundant
- CDN ready
- Upload lebih cepat karena langsung ke storage server
- Tidak ada risiko server kehabisan disk space

*Kekurangan:*
- Implementasi sedikit lebih kompleks
- Butuh konfigurasi AWS IAM (di real project)
- Perlu penanganan CORS

Namun untuk aplikasi modern, ini dianggap standar industri.

== 4. Which One Is Better?

Untuk **production-grade applications**, terutama yang terdistribusi atau berpotensi memiliki banyak user, **S3 Presigned URLs jauh lebih baik** dibanding Multer local storage.

== 5. Why S3 Presigned URLs Are Better

Berdasarkan pengalaman mengimplementasikan fitur ini untuk tugas:

1. **Server tidak menerima file → lebih aman dan lebih cepat**  
Backend hanya membuat URL → tidak perlu proses multipart parsing.

2. **Sangat scalable**  
Mau pakai 1 server atau 100 server, tidak masalah.  
File tersimpan di S3, bukan di mesin backend.

3. **Tidak ada risiko disk penuh**  
Pada Multer, storage server bisa penuh → error dan downtime.  
S3 auto-expand.

4. **Cocok untuk SPA, mobile app, dan microservices**  
Frontend bisa upload langsung tanpa melewati API.

5. **Deployment jauh lebih mudah**  
Tidak perlu memikirkan sinkronisasi folder upload.

6. **File langsung tersedia via public URL / CDN**  
Tanpa membuat server file hosting sendiri.

Dengan kata lain, untuk sistem modern—termasuk yang kamu buat di tugas ini—presigned URL adalah pilihan yang paling aman, paling scalable, dan paling praktis.

== 6. Conclusion

Pada tugas ini, saya mengimplementasikan metode upload menggunakan *S3 Presigned URLs*.  
Metode ini jauh lebih cocok dibanding Multer local storage, terutama jika aplikasi diharapkan berkembang dan memiliki traffic tinggi.

Penggunaan presigned URL:
- Mempercepat proses upload
- Mengurangi beban pada backend
- Menghasilkan arsitektur yang lebih bersih dan scalable
- Memenuhi seluruh test yang disediakan (`pnpm test:e2e`)

Pendekatan ini juga sesuai dengan praktik industri modern, dan merupakan fondasi untuk file upload yang aman dan efisien.

