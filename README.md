# Pustaka Buku

Aplikasi Flutter untuk menjelajahi dan mencari buku memakai REST API Open Library. Beranda menampilkan rekomendasi buku acak, pengguna bisa mencari judul atau penulis, lalu membuka halaman detail beserta deskripsinya.

**Demo online:** https://pustaka-buku.vercel.app

## Identitas

| | |
|---|---|
| Mata kuliah | Mobile Programming |
| Kelas | Mitra - D |
| Dosen | Ir. Sri Mulyono, M.Eng |

### Anggota kelompok

| No | Nama |
|---|-----------|
| 1 | Ahmad Choiruman Q |
| 2 | Hendro | 
| 3 | Malika Larasati Dian R |

## Fitur

- Beranda berisi rekomendasi buku acak dari topik yang dipilih secara random, dengan tombol "Acak lagi"
- Pencarian buku berdasarkan judul atau penulis (dikirim saat Enter atau tombol cari ditekan)
- Grid sampul buku yang responsif, jumlah kolom menyesuaikan lebar layar
- Halaman detail: sampul, penulis, tahun terbit pertama, jumlah edisi, dan deskripsi dari endpoint works
- Kondisi loading, empty, error, dan tombol "Coba lagi"
- Fallback ikon untuk buku tanpa sampul atau sampul yang gagal dimuat

## API

Open Library, tanpa API key.

| Kegunaan | Endpoint |
|---|---|
| Cari buku dan rekomendasi | `GET https://openlibrary.org/search.json?q={kata}&limit=20&page=1&fields=key,title,author_name,first_publish_year,cover_i,edition_count` |
| Detail buku | `GET https://openlibrary.org/works/{id}.json` |
| Sampul | `https://covers.openlibrary.org/b/id/{cover_i}-M.jpg` |

Catatan penting dari hasil uji Postman:

- Root JSON berupa object. Daftar buku ada di key `docs`, jumlah total di `numFound`.
- Tidak semua buku punya `cover_i`, `author_name`, atau `first_publish_year`, sehingga field tersebut dibuat nullable di model.
- Pada endpoint detail, `description` bisa berupa teks biasa atau object berisi `type` dan `value`. Keduanya ditangani di `BookService.fetchDescription`.
- Pencarian tanpa hasil mengembalikan status 200 dengan `docs` berupa array kosong, bukan error.
- Open Library membatasi 1 sampai 3 request per detik, sehingga pencarian tidak dijalankan di setiap ketukan huruf.

## Struktur kode

```
lib/
  main.dart                    titik masuk aplikasi, tema, halaman awal
  models/
    book.dart                  model Book dan fromJson
  services/
    book_service.dart          request HTTP, timeout, cek status, parsing
  screens/
    catalog_page.dart          beranda rekomendasi, pencarian, 4 kondisi UI
    book_detail_page.dart      halaman detail dan deskripsi
postman/                       collection Postman (JSON)
screenshots/                   bukti uji
```

## Alur kerja aplikasi

1. `CatalogPage` memilih mode: rekomendasi (kolom pencarian kosong) atau pencarian (ada kata kunci).
2. `BookService` menyusun URL dengan `Uri.https`, mengirim `http.get` dengan timeout 15 detik, dan melempar exception jika status bukan 200.
3. Respons di-decode dengan `jsonDecode`, lalu setiap elemen `docs` dipetakan menjadi objek `Book` lewat `Book.fromJson`.
4. `FutureBuilder` membaca status `Future`: menunggu berarti loading, error berarti pesan dan tombol coba lagi, kosong berarti pesan empty, berisi berarti grid.
5. Mengetuk kartu membuka `BookDetailPage`, yang memanggil `fetchDescription` ke endpoint works dengan pola `FutureBuilder` yang sama.

Keputusan desain:

- **Service dipisah dari halaman** agar urusan HTTP dan parsing berada di satu tempat.
- **`Future` disimpan di state**, bukan dibuat di `build()`, supaya API tidak terpanggil ulang setiap layar digambar ulang.
- **Null safety** (`as String?`, `?? 'default'`) mencegah crash pada data yang tidak lengkap.
- **Timeout dan cek status code** mengubah koneksi menggantung atau respons 404/500 menjadi kondisi error yang jelas.

## Cara menjalankan

1. Pasang Flutter (channel stable)
2. Unduh dependensi: `flutter pub get`
3. Jalankan di Chrome: `flutter run -d chrome`
4. Atau di emulator/HP Android: `flutter devices`, lalu `flutter run -d <id device>`

Build web: `flutter build web --release` (hasil di `build/web`).

## Bukti uji

### Postman

Collection ada di folder [`postman/`](postman/).

| Request | Hasil |
|---|---|
| Cari Buku | ![Cari Buku](screenshots/postman-cari-buku.png) |
| Cari Tanpa Hasil | ![Cari Tanpa Hasil](screenshots/postman-cari-tanpa-hasil.png) |
| Detail Buku | ![Detail Buku](screenshots/postman-detail-buku.png) |

### Skenario uji aplikasi

| No | Skenario | Hasil yang diharapkan | Bukti |
|---|---|---|---|
| 1 | Loading dan beranda | Indikator loading, lalu grid rekomendasi | ![Beranda](screenshots/app-sukses.png) |
| 2 | Pencarian | Grid berganti sesuai kata kunci | ![Pencarian](screenshots/app-pencarian.png) |
| 3 | Empty | Pesan "Buku untuk ... tidak ditemukan" | ![Empty](screenshots/app-empty.png) |
| 4 | Detail | Halaman detail dan deskripsi tampil | ![Detail](screenshots/app-detail.png) |
| 5 | Error | Pesan error dan tombol "Coba lagi" saat offline | ![Error](screenshots/app-error.png) |
| 6 | Retry | Data tampil setelah koneksi kembali | ![Retry](screenshots/app-retry.png) |
| 7 | Responsif | Jumlah kolom grid mengikuti lebar jendela | ![Responsif](screenshots/app-responsif.png) |

### Analisis statis

Perintah: `flutter analyze`

Hasil: `No issues found!`

Analisis memakai aturan `flutter_lints` dari file `analysis_options.yaml`, yang memeriksa null safety, import tak terpakai, dan praktik penulisan widget.

![flutter analyze](screenshots/flutter-analyze.png)

## Deployment

Versi web di-build lokal dengan `flutter build web --release`, lalu folder `build/web` diunggah ke Vercel memakai Vercel CLI (`vercel --prod`). Vercel tidak membangun Flutter dari kode sumber, jadi build dilakukan di komputer pengembang.

## Catatan

- Open Library membatasi 1 sampai 3 request per detik. Pencarian dikirim saat Enter atau tombol cari ditekan.
- Kata pencarian yang sangat umum (misalnya "the") dapat membuat server lambat dan memicu kondisi timeout atau error. Ini menunjukkan penanganan error bekerja.
- Pada versi web, header `User-Agent` tidak dapat dikirim karena dilarang browser. Header ini hanya dikirim di Android/iOS.
- Skema field Open Library tidak dijamin stabil, sehingga model dibuat toleran terhadap field yang hilang.

## Teknologi

Flutter, Dart, package `http`, Open Library API, Postman, Git dan GitHub, Vercel.
