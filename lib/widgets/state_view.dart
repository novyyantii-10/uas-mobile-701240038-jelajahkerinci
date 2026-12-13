import 'package:flutter/material.dart';

/// Tampilan saat data sedang dimuat.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.pesan = 'Memuat data...'});
  final String pesan;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(pesan),
        ],
      ),
    );
  }
}

/// Tampilan untuk keadaan KOSONG (empty) dan GALAT (error).
/// Selalu memberi arah: ikon + judul + penjelasan + tombol aksi.
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.ikon,
    required this.judul,
    required this.pesan,
    this.labelAksi,
    this.onAksi,
    this.isError = false,
  });

  final IconData ikon;
  final String judul;
  final String pesan;
  final String? labelAksi;
  final VoidCallback? onAksi;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final warna = isError ? skema.error : skema.primary;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: isError ? skema.errorContainer : skema.primaryContainer,
              child: Icon(ikon, size: 40, color: warna),
            ),
            const SizedBox(height: 20),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(pesan, textAlign: TextAlign.center),
            if (labelAksi != null && onAksi != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onAksi, child: Text(labelAksi!)),
            ],
          ],
        ),
      ),
    );
  }
}
