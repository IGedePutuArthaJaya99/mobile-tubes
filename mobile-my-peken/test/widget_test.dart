import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_my_peken/app/my_peken_app.dart';
import 'package:mobile_my_peken/features/products/models/product_model.dart';

void main() {
  testWidgets('menampilkan halaman utama MyPeken', (WidgetTester tester) async {
    await tester.pumpWidget(const MyPekenApp());
    expect(find.text('MyPeken'), findsOneWidget);
  });

  testWidgets('menampilkan state kosong saat data produk belum tersedia', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyPekenApp());
    await tester.pump();
    await tester.pump();

    expect(find.text('Kopi Arabika Kintamani 250g'), findsNothing);
    expect(find.text('Belum ada produk.'), findsOneWidget);
  });

  group('Model Product', () {
    test('parse map lengkap dari Firestore', () {
      final product = Product.fromMap(
        {
          'title': 'Kopi Arabika Kintamani 250g',
          'description': 'Biji kopi arabika pilihan',
          'category': 'groceries',
          'price': 75000,
          'rating': 4.9,
          'stock': 34,
          'brand': 'Kintamani Roastery',
          'sku': 'MPK-GRC-001',
          'weightGram': 250,
          'thumbnail': 'https://cdn.mypeken.id/kopi-1.jpg',
          'thumbnailBase64': '',
          'images': [
            'https://cdn.mypeken.id/kopi-1.jpg',
            'https://cdn.mypeken.id/kopi-2.jpg',
          ],
          'storeName': 'Peken Bali Official Store',
          'hook': 'Segar Pilihan Pasar Bali',
          'sellQuantity': 145,
          'variants': [
            {'id': '1-reg', 'name': 'Kemasan Reguler', 'stock': 34, 'priceDelta': 0},
          ],
          'reviews': [
            {
              'reviewerName': 'Made Wirawan',
              'reviewerEmail': 'made@mail.com',
              'rating': 5,
              'comment': 'Aroma kopinya wangi sekali.',
              'date': '2026-10-18',
              'variantName': 'Kemasan Reguler',
            },
          ],
          'isHidden': false,
        },
        id: '1',
      );

      expect(product.id, '1');
      expect(product.title, 'Kopi Arabika Kintamani 250g');
      expect(product.price, 75000);
      expect(product.rating, 4.9);
      expect(product.stock, 34);
      expect(product.images.length, 2);
      expect(product.variants.single.name, 'Kemasan Reguler');
      expect(product.reviews.single.reviewerName, 'Made Wirawan');
      expect(product.isHidden, isFalse);
    });

    test('parse map minimal dengan nilai angka bertipe string', () {
      final product = Product.fromMap(
        {
          'title': 'Produk Manual',
          'price': '25000',
          'stock': '12',
          'weightGram': '500',
          'rating': '4.5',
          'images': ['', ''],
          'variants': [
            {'id': 'v1', 'name': 'Standar', 'stock': '5', 'priceDelta': '1000'},
          ],
          'reviews': [
            {
              'reviewerName': 'Ani',
              'reviewerEmail': 'ani@mail.com',
              'rating': '4',
              'comment': 'Bagus sekali!',
              'date': '2026-12-01',
            },
          ],
        },
        id: 'manual-1',
      );

      expect(product.id, 'manual-1');
      expect(product.title, 'Produk Manual');
      expect(product.category, 'groceries');
      expect(product.price, 25000);
      expect(product.stock, 12);
      expect(product.weightGram, 500);
      expect(product.rating, 4.5);
      expect(product.thumbnail, '');
      expect(product.images, isEmpty);
      expect(product.gallery, ['']);
      expect(product.variants.single.stock, 5);
      expect(product.variants.single.priceDelta, 1000);
      expect(product.reviews.single.rating, 4);
      expect(product.reviews.single.variantName, isNull);
    });

    test('konversi toMap dan fromMap tetap konsisten', () {
      const original = Product(
        id: 'rt-1',
        title: 'Minyak Kelapa Bali',
        description: 'Minyak kelapa murni olahan tradisional.',
        category: 'beauty',
        price: 55000,
        rating: 4.7,
        stock: 8,
        brand: 'Bali Oil',
        sku: 'MPK-BTY-010',
        weightGram: 300,
        thumbnail: 'https://cdn.mypeken.id/minyak.png',
        images: ['https://cdn.mypeken.id/minyak.png'],
        storeName: 'Toko Sehat Bali',
        hook: 'Alami Bali',
        sellQuantity: 20,
        variants: [ProductVariant(id: 'v1', name: '250ml', stock: 8, priceDelta: 5000)],
        reviews: [
          ProductReview(
            reviewerName: 'Putu',
            reviewerEmail: 'putu@mail.com',
            rating: 5,
            comment: 'Sangat bagus dan wangi.',
            date: '2026-12-20',
            variantName: '250ml',
          ),
        ],
        isHidden: true,
      );

      final restored = Product.fromMap(original.toMap(), id: original.id);

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.description, original.description);
      expect(restored.category, original.category);
      expect(restored.price, original.price);
      expect(restored.rating, original.rating);
      expect(restored.stock, original.stock);
      expect(restored.brand, original.brand);
      expect(restored.sku, original.sku);
      expect(restored.weightGram, original.weightGram);
      expect(restored.thumbnail, original.thumbnail);
      expect(restored.images, original.images);
      expect(restored.storeName, original.storeName);
      expect(restored.hook, original.hook);
      expect(restored.sellQuantity, original.sellQuantity);
      expect(restored.variants.single.name, original.variants.single.name);
      expect(restored.variants.single.priceDelta, original.variants.single.priceDelta);
      expect(restored.reviews.single.comment, original.reviews.single.comment);
      expect(restored.isHidden, original.isHidden);
    });
  });
}
