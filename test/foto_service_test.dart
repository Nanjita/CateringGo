import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pesanan_katering/services/foto_service.dart';

void main() {
  late Directory dokumen;
  late Directory cache;
  late FotoService service;

  setUp(() async {
    dokumen = await Directory.systemTemp.createTemp('dokumen_');
    cache = await Directory.systemTemp.createTemp('cache_');
    service = FotoService(direktoriDokumen: () async => dokumen);
  });

  tearDown(() async {
    await dokumen.delete(recursive: true);
    await cache.delete(recursive: true);
  });

  Future<File> buatFotoSementara(String nama) async {
    final file = File(p.join(cache.path, nama));
    await file.writeAsBytes([1, 2, 3, 4]);
    return file;
  }

  test('salinKeDokumen menyalin foto ke folder foto_menu di direktori dokumen',
      () async {
    final sementara = await buatFotoSementara('image_picker_123.jpg');

    final path = await service.salinKeDokumen(sementara.path);

    expect(p.isWithin(p.join(dokumen.path, 'foto_menu'), path), isTrue);
    expect(p.extension(path), '.jpg');
    expect(await File(path).readAsBytes(), [1, 2, 3, 4]);
  });

  test('dua salinan dari file yang sama mendapat path berbeda', () async {
    final sementara = await buatFotoSementara('foto.png');

    final pertama = await service.salinKeDokumen(sementara.path);
    final kedua = await service.salinKeDokumen(sementara.path);

    expect(pertama, isNot(kedua));
  });

  test('hapus menghapus file dan aman untuk file yang tidak ada / null',
      () async {
    final path = await service.salinKeDokumen(
      (await buatFotoSementara('a.jpg')).path,
    );

    await service.hapus(path);
    expect(File(path).existsSync(), isFalse);

    await service.hapus(path);
    await service.hapus(null);
  });

  test('ada mengecek keberadaan file', () async {
    final path = await service.salinKeDokumen(
      (await buatFotoSementara('b.jpg')).path,
    );

    expect(service.ada(path), isTrue);
    expect(service.ada(p.join(dokumen.path, 'hilang.jpg')), isFalse);
    expect(service.ada(null), isFalse);
  });
}
