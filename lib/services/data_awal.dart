import '../models/destinasi_model.dart';

const List<DestinasiModel> dataAwalDestinasi = [
  DestinasiModel(
    nama: 'Gunung Kerinci',
    kategori: 'Gunung',
    kecamatan: 'Kayu Aro',
    deskripsi:
        'Gunung api tertinggi di Indonesia dengan ketinggian 3.805 mdpl dan bagian '
        'dari Taman Nasional Kerinci Seblat. Jalur pendakian dimulai dari Kersik Tuo, '
        'melewati hutan hujan tropis hingga puncak berpasir dengan pemandangan '
        'Danau Gunung Tujuh dan hamparan kebun teh. Pendakian biasanya 2 hari 1 malam.',
    estimasiBiaya: 25000,
    jamBuka: 'Registrasi 07.00–17.00 WIB',
    fasilitas: ['Pos registrasi', 'Basecamp', 'Area parkir', 'Toilet', 'Warung', 'Jasa porter'],
    imageAsset: 'assets/images/gunungkerinci.png',
    rating: 4.9,
    latitude: -1.7375,
    longitude: 101.2643,
  ),
  DestinasiModel(
    nama: 'Danau Gunung Tujuh',
    kategori: 'Danau',
    kecamatan: 'Gunung Tujuh',
    deskripsi:
        'Danau vulkanik di ketinggian sekitar 1.950 mdpl yang dikelilingi tujuh puncak '
        'gunung. Airnya tenang dan dingin, cocok untuk berkemah dan menikmati matahari '
        'terbit. Perjalanan dari pintu rimba Pelompek ditempuh dengan trekking 2–3 jam.',
    estimasiBiaya: 15000,
    jamBuka: '07.00–17.00 WIB',
    fasilitas: ['Area parkir', 'Pos jaga', 'Area kemah', 'Toilet', 'Sewa perahu'],
    imageAsset: 'assets/images/danau7.png',
    rating: 4.8,
    latitude: -1.7065,
    longitude: 101.3958,
  ),
  DestinasiModel(
    nama: 'Danau Kaco',
    kategori: 'Danau',
    kecamatan: 'Gunung Raya',
    deskripsi:
        'Danau kecil di tengah hutan dengan air biru jernih seperti kaca. Masyarakat '
        'percaya airnya tampak berkilau saat malam bulan purnama. Untuk mencapainya '
        'perlu trekking sekitar 3 jam dari Desa Lempur melewati hutan TNKS.',
    estimasiBiaya: 10000,
    jamBuka: 'Disarankan berangkat 07.00–10.00 WIB',
    fasilitas: ['Area parkir', 'Pemandu lokal', 'Area kemah'],
    imageAsset: 'assets/images/danaukaco.png',
    rating: 4.8,
    latitude: -2.2350,
    longitude: 101.4870,
  ),
  DestinasiModel(
    nama: 'Air Terjun Telun Berasap',
    kategori: 'Air Terjun',
    kecamatan: 'Gunung Tujuh',
    deskripsi:
        'Air terjun setinggi sekitar 50 meter yang percikan airnya membentuk kabut '
        'seperti asap, sehingga dinamakan Telun Berasap. Lokasinya mudah dijangkau, '
        'hanya beberapa menit berjalan kaki dari jalan raya.',
    estimasiBiaya: 5000,
    jamBuka: '08.00–17.00 WIB',
    fasilitas: ['Area parkir', 'Tangga beton', 'Gazebo', 'Warung', 'Toilet'],
    imageAsset: 'assets/images/airterjun.png',
    rating: 4.6,
    latitude: -1.7330,
    longitude: 101.3290,
  ),
  DestinasiModel(
    nama: 'Kebun Teh Kayu Aro',
    kategori: 'Kebun Teh',
    kecamatan: 'Kayu Aro',
    deskripsi:
        'Salah satu perkebunan teh tertua dan tertinggi di dunia yang dibuka sejak masa '
        'Belanda. Hamparan hijau berlatar Gunung Kerinci menjadikannya spot foto favorit. '
        'Pengunjung juga bisa membeli teh hitam khas Kayu Aro sebagai oleh-oleh.',
    estimasiBiaya: 0,
    jamBuka: '06.00–18.00 WIB',
    fasilitas: ['Area parkir', 'Spot foto', 'Toko oleh-oleh', 'Warung'],
    imageAsset: 'assets/images/kebunteh.png',
    rating: 4.7,
    latitude: -1.7600,
    longitude: 101.2700,
  ),
  DestinasiModel(
    nama: 'Danau Kerinci',
    kategori: 'Danau',
    kecamatan: 'Danau Kerinci',
    deskripsi:
        'Danau terbesar di Kabupaten Kerinci dan lokasi Festival Danau Kerinci. '
        'Cocok untuk bersantai sore, naik perahu, dan menikmati ikan bakar khas '
        'warung-warung di tepi danau.',
    estimasiBiaya: 5000,
    jamBuka: 'Buka 24 jam',
    fasilitas: ['Area parkir', 'Dermaga', 'Sewa perahu', 'Warung makan', 'Mushola'],
    imageAsset: 'assets/images/danaukerinci.png',
    rating: 4.5,
    latitude: -2.1350,
    longitude: 101.4880,
  ),
  DestinasiModel(
    nama: 'Desa Wisata Lempur',
    kategori: 'Budaya/Kuliner',
    kecamatan: 'Gunung Raya',
    deskripsi:
        'Desa adat yang masih menjaga tradisi Kerinci seperti Kenduri Sko. Pengunjung '
        'dapat melihat rumah larik, mencicipi kopi Kerinci dan kuliner lokal, serta '
        'menjadikan desa ini titik awal menuju Danau Kaco.',
    estimasiBiaya: 0,
    jamBuka: '08.00–17.00 WIB',
    fasilitas: ['Homestay', 'Kuliner lokal', 'Pemandu wisata', 'Mushola'],
    imageAsset: 'assets/images/desalempur.png',
    rating: 4.5,
    latitude: -2.2280,
    longitude: 101.4790,
  ),
];