# BookShelf App

Aplikasi ini dibuat menggunakan **Flutter** dengan fokus pada dua tugas utama:

## Tugas 1: Interface (UI)
- Membuat tampilan aplikasi dengan desain modern dan mudah digunakan.
- Elemen utama yang diimplementasikan:
  - **Halaman Utama** dengan sambutan pengguna.
  - **Daftar Buku** dalam bentuk kartu (card) yang menampilkan judul, penulis, dan harga.
  - **Kategori** untuk memfilter buku berdasarkan genre (Fiction, Science, History, dll).

## Tugas 2: Riverpod untuk State Management
State management menggunakan **Riverpod** diterapkan pada tiga fitur utama:

1. **Cart (Keranjang)**
   - Pengguna bisa menambahkan buku ke keranjang belanja.
   - State keranjang ditangani dengan Riverpod agar jumlah item dan total harga otomatis terupdate di seluruh halaman.

2. **Favorite (Favorit)**
   - Pengguna bisa menandai buku sebagai favorit.
   - Daftar favorit tersimpan di state global sehingga dapat diakses dari halaman manapun.

3. **Search (Pencarian)**
   - Pengguna dapat mencari buku berdasarkan judul.
   - Hasil pencarian otomatis menyesuaikan daftar buku dengan memanfaatkan provider Riverpod.

## Tampilan Aplikasi

<img width="300" alt="BookShelf App Screenshot" src="https://github.com/user-attachments/assets/44226005-2b73-43fe-baf0-58da491756d3" />
