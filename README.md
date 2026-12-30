# MyPortfolio Mobile

Aplikasi portofolio Muhammad Fatahillah Widodo untuk kelas PBP C. Tutorial 08 menghasilkan menu Flutter dengan profil contoh. Tugas 7 mengganti identitas, membedakan warna aksi, dan menyesuaikan tata letak dengan lebar layar.

## Menjalankan aplikasi

Gunakan Flutter stable yang kompatibel dengan pubspec.yaml, Dart, Git, dan Chrome. Dari folder yang memuat pubspec.yaml, jalankan perintah berikut.

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Periksa profil pada jendela lebar dan sempit. Tekan Lihat Proyek (biru), Tambah Proyek (hijau), lalu Logout (merah). Setiap tombol menampilkan pesan “Kamu telah menekan tombol [Nama Tombol]!”. Tahap ini hanya mendemonstrasikan interaksi. Belum ada perubahan data atau sesi pengguna.

## Struktur

- `lib/main.dart` menjalankan aplikasi dan mengatur tema Material 3.
- `lib/menu.dart` menyimpan halaman profil, model aksi, dan kartu.
- `test/widget_test.dart` memeriksa identitas, variasi warna, dan tiga pesan tombol.

### Tugas 7

1. **Bagaimana hubungan induk dan anak dalam widget tree?**

   Widget tree adalah susunan bertingkat yang mendeskripsikan tampilan. Induk menempatkan satu anak melalui `child` atau beberapa anak melalui `children`. Misalnya, halaman memiliki Column yang menampung judul, bagian profil, dan menu. LayoutBuilder memberikan batas ukuran dari induk sehingga menu bisa memilih satu atau tiga kolom. Saat layout, batas ukuran mengalir ke bawah, ukuran hasil pengukuran kembali ke atas, lalu induk menentukan posisi anak.

2. **Widget apa saja yang digunakan dan apa fungsinya?**

   - MyApp dan MaterialApp menjadi titik awal antarmuka dan penyedia tema. MyHomePage menyusun halaman. MyApp, MyHomePage, InfoCard, dan ItemCard mengikuti pola StatelessWidget.
   - Scaffold menyediakan struktur layar dan AppBar menampilkan judul. SingleChildScrollView memungkinkan halaman digulir.
   - Center memusatkan konten, ConstrainedBox membatasi lebarnya, Padding memberi ruang di dalam batas widget, dan SizedBox mengatur ukuran atau jarak.
   - Column menyusun anak secara vertikal. LayoutBuilder membaca ruang yang tersedia. Wrap memindahkan kartu profil ke baris baru jika perlu. GridView.count mengatur jumlah kolom menu.
   - InfoCard menggunakan Card untuk membingkai identitas. Text menampilkan tulisan. ItemCard menggunakan Material untuk bidang berwarna, InkWell untuk sentuhan dan efek riak, serta Icon untuk simbol aksi.
   - SnackBar menampilkan pesan sementara melalui ScaffoldMessenger yang disediakan MaterialApp. MediaQuery menyediakan informasi skala teks. Theme menyediakan skema dan gaya tulisan. ItemHomepage adalah model data yang menyimpan nama, ikon, dan warna.

3. **Apa fungsi MaterialApp?**

   MaterialApp menyiapkan tema, navigasi, pengaturan bahasa dan fasilitas pesan untuk aplikasi Material. Di proyek ini MyApp mengembalikan MaterialApp dengan MyHomePage sebagai home. Menempatkannya di dekat akar membuat halaman di bawahnya dapat memakai tema yang sama tanpa meneruskan konfigurasi melalui setiap konstruktor.

4. **Kapan menggunakan StatelessWidget dan StatefulWidget?**

   StatelessWidget membangun tampilan dari konfigurasi dan konteks tanpa menyimpan keadaan lokal yang berubah. Widget ini tetap dapat dibangun ulang jika induk atau tema berubah. InfoCard cocok memakai pola ini. ItemCard juga cukup stateless karena ScaffoldMessenger mengatur pesan. StatefulWidget memiliki objek State terpisah yang dapat menyimpan perubahan antarpembangunan ulang. Contohnya adalah form yang menyimpan kategori pilihan pengguna dan memanggil setState ketika pilihan berubah.

5. **Apa fungsi BuildContext dalam build?**

   BuildContext menunjukkan posisi sebuah widget dalam pohon elemen. Flutter menyerahkannya ke build agar widget dapat mencari layanan dari leluhurnya. Theme.of(context) mengambil tema terdekat. Di dalam onTap, ScaffoldMessenger.of(context) mencari pengelola SnackBar di atas ItemCard. Jika konteks berada di atas penyedia yang dicari, pencarian itu tidak akan menemukan penyedia di bawahnya.

6. **Kapan menggunakan hot reload, hot restart dan full restart?**

   Hot reload memasukkan perubahan kode Dart dan membangun ulang tampilan sambil mempertahankan state. Ini cocok untuk mengubah jarak antarkartu. main dan initState yang sudah berjalan tidak otomatis dipanggil lagi. Hot restart menjalankan ulang aplikasi Dart dan membuang state sehingga cocok untuk menguji perubahan inisialisasi. Full restart menghentikan lalu menjalankan kembali aplikasi, termasuk proses build platform bila diperlukan, misalnya setelah perubahan kode Kotlin atau Swift pada plugin.

### Penggunaan AI

ChatGPT membantu menelaah instruksi, menyusun kode Flutter, menulis tes widget, membuat draf jawaban reflektif, dan menyiapkan otomatisasi Git. Diskusi dimulai dengan mengikuti tutorial per langkah, kemudian beralih ke implementasi Tugas 7 dari proyek yang sama.

Ringkasan log diskusi dan keputusan:

- Pertanyaan tentang hasil flutter analyze mengungkap dua pesan deprecation. Import lama dari contoh tutorial disesuaikan menjadi material_ui.
- Permintaan melanjutkan Tugas 7 menghasilkan kartu identitas dan warna yang disimpan pada setiap ItemHomepage. Ini memisahkan data dari cara kartu digambar.
- Permintaan menyiapkan commit menghasilkan skrip untuk menjalankan analisis dan tes sebelum publikasi.

Kelas PBP C dikonfirmasi langsung oleh pemilik akun. AI menulis perubahan, tes, dan dokumentasi serta membuat commit melalui integrasi GitHub; kode perlu ditinjau oleh pemilik akun. Tes widget dirancang untuk memeriksa teks, warna, SnackBar, dan layout layar sempit, tetapi tidak menggantikan pemeriksaan visual di perangkat nyata. SDK Flutter tidak tersedia secara lokal dalam lingkungan pengerjaan AI, sehingga verifikasi dijalankan melalui GitHub Actions. Hasil [Flutter checks](https://github.com/wmfatah/myportofolio_mobile/actions/runs/52433053966): `flutter analyze` menghasilkan `No issues found!` dan seluruh 5 tes widget lulus. Aplikasi belum diuji secara visual pada perangkat nyata.

### Tutorial 09

- Memindahkan halaman ke `lib/screens/` dan komponen kartu/drawer ke `lib/widgets/`.
- Menu Home dan Add Project tersedia dalam drawer. Kartu Tambah Proyek membuka formulir dengan Navigator.push.
- Form proyek menggunakan GlobalKey<FormState>, validasi judul/deskripsi/teknologi/URL, pilihan kategori, dan dialog ringkasan. Tahap tutorial ini belum menyimpan data ke server.

### Tugas 8

1. **Navigasi.** Navigator.push menambah route di atas stack, sehingga tombol Back dapat kembali ke halaman sebelumnya. pushReplacement mengganti route teratas; pop menghapusnya. Kartu Tambah Pengalaman memakai push. Drawer Home menutup drawer lalu menggunakan pushAndRemoveUntil untuk kembali ke satu halaman Home tanpa menumpuk duplikat.
2. **Struktur dan tema.** Scaffold menyediakan struktur AppBar, drawer, dan body. LeftDrawer digunakan ulang pada Home, form Project dan form Experience. AppBarTheme memberi seluruh halaman latar biru tua dan teks putih secara konsisten.
3. **Layout.** Form memakai SingleChildScrollView dan Column dengan Padding serta SizedBox agar kolom muncul secara teratur dan tombol dapat digulir saat keyboard memenuhi layar. Dialog ringkasan juga dapat digulir.
4. **Validasi.** GlobalKey<FormState> menyimpan akses ke state Form. validate menjalankan validator tiap field, menampilkan kesalahan, dan hanya membuka showDialog jika semuanya valid. Judul berisi spasi ditolak setelah trim; URL tanpa host atau skema HTTP(S) juga ditolak. Keyboard URL hanya membantu mengetik, bukan memvalidasi format. Date picker menyediakan tanggal selesai opsional sesuai model Experience (tanggal mulai ditentukan server).

#### AI Disclosure — Tutorial 09 dan Tugas 8

ChatGPT digunakan berdasarkan PDF Tutorial 09 dan Tugas 8 yang diberikan untuk memisahkan screen/widget, menulis navigasi, validasi formulir Project/Experience, dialog, tes widget dan draf refleksi. Prompt pengguna meminta menyelesaikan sisa tutorial/tugas dan memberi link commit. Field Experience dipetakan ke model Django yang sudah ada. AI dapat salah mengasumsikan skema atau perilaku pada layar sempit; karena itu kode diperiksa terhadap model Django dan workflow Flutter, serta masih perlu ditinjau pemilik proyek. Pada tahap ini pengisian form tidak mengubah database.

### Tutorial 10

Integrasi Project dengan DRF: `Project` sesuai serializer backend (ID integer, technology, project_url; backend ini tidak memiliki field kategori atau gambar proyek, sehingga tidak ditambahkan pada POST). GET publik, login token, POST terproteksi, logout, detail, refresh, loading/error/empty, dan penanganan 401 tersedia. Flutter menyimpan token hanya di memori melalui AuthState dan menggunakan MultiProvider.

Backend: https://github.com/wmfatah/myportofolio

Jalankan Django menggunakan instruksi pada README backend (migrasi authtoken wajib), kemudian:

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format lib test
flutter analyze
flutter test
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

Emulator Android: URL default http://10.0.2.2:8000. Gunakan HTTPS untuk server production. Untuk APK yang terhubung ke deployment, atur repository variable API_BASE_URL ke URL HTTPS deployment; tanpa variabel, APK memakai alamat emulator lokal. Izin HTTP pada manifest untuk pengembangan lokal; nonaktifkan cleartext traffic untuk rilis production HTTPS saja. Login menggunakan akun Django yang telah ada; hanya pemilik/superuser bisa membuat entri, sesuai permission backend.
