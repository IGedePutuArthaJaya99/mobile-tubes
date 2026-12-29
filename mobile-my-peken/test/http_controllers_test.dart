import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_my_peken/core/http/http_modules.dart';
import 'package:mobile_my_peken/features/addresses/models/address_model.dart';
import 'package:mobile_my_peken/features/auth/models/user_account.dart';
import 'package:mobile_my_peken/features/buyer/cart/models/cart_item.dart';
import 'package:mobile_my_peken/features/buyer/wallet/models/refund_item.dart';
import 'package:mobile_my_peken/features/orders/models/order_model.dart';
import 'package:mobile_my_peken/features/products/models/product_model.dart';
import 'package:mobile_my_peken/features/seller/chat/models/chat_models.dart';
import 'package:mobile_my_peken/features/seller/kyc/models/kyc_submission.dart';
import 'package:mobile_my_peken/features/stores/models/store_model.dart';
import 'package:mobile_my_peken/features/wallet/models/wallet_models.dart';

void main() {
  test('HttpConfig.baseUrl is empty until configured', () {
    expect(HttpConfig.baseUrl, '');
  });

  group('ProductHttpController', () {
    test('create, get, update, delete succeed and send expected requests', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'POST' && request.url.path == '/products') {
          return http.Response('{}', 201);
        }
        if (request.method == 'GET' && request.url.path == '/products') {
          return http.Response(
            jsonEncode([
              {
                'id': '101',
                'title': 'Kopi Kintamani',
                'description': 'Arabika Bali',
                'category': 'groceries',
                'price': '45000',
                'rating': '4.9',
                'stock': '20',
                'weightGram': '250',
                'isHidden': 'false',
                'variants': [
                  {'id': 'v1', 'name': '250g', 'stock': '10', 'priceDelta': '0'},
                ],
                'reviews': [
                  {
                    'reviewerName': 'Budi',
                    'reviewerEmail': 'budi@example.com',
                    'rating': '5',
                    'comment': 'Mantap',
                    'date': '2026-12-01',
                    'variantName': '250g',
                  },
                ],
              },
            ]),
            200,
          );
        }
        if (request.method == 'PUT' && request.url.path == '/products/101') {
          return http.Response('{}', 200);
        }
        if (request.method == 'DELETE' && request.url.path == '/products/101') {
          return http.Response('{}', 200);
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await ProductHttpController.createProduct(
          title: 'Kopi Kintamani',
          description: 'Arabika Bali',
          category: 'groceries',
          price: 45000,
        );

        final products = await ProductHttpController.getProducts();
        expect(products, hasLength(1));
        expect(products.first.id, '101');
        expect(products.first.price, 45000);
        expect(products.first.rating, 4.9);
        expect(products.first.stock, 20);
        expect(products.first.variants.first.stock, 10);
        expect(products.first.reviews.first.rating, 5);

        await ProductHttpController.updateProduct(products.first.copyWith(price: 50000));
        await ProductHttpController.deleteProduct('101');
      }, () => mockClient);

      expect(requests.map((r) => '${r.method} ${r.url.path}').toList(), [
        'POST /products',
        'GET /products',
        'PUT /products/101',
        'DELETE /products/101',
      ]);
      expect(requests[0].headers['content-type'], contains('application/json'));
      final createdBody = jsonDecode(requests[0].body) as Map<String, dynamic>;
      expect(createdBody['title'], 'Kopi Kintamani');
      expect(createdBody['price'], 45000);
      final updatedBody = jsonDecode(requests[2].body) as Map<String, dynamic>;
      expect(updatedBody['id'], '101');
      expect(updatedBody['price'], 50000);
    });

    test('throws Exception on non-success status codes', () async {
      final mockClient = MockClient((_) async => http.Response('Error', 500));
      await http.runWithClient(() async {
        await expectLater(
          ProductHttpController.createProduct(
            title: 'A',
            description: 'B',
            category: 'groceries',
            price: 1000,
          ),
          throwsException,
        );
        await expectLater(ProductHttpController.getProducts(), throwsException);
        await expectLater(
          ProductHttpController.updateProduct(
            const Product(
              id: '1',
              title: 'A',
              description: 'B',
              category: 'groceries',
              price: 1000,
            ),
          ),
          throwsException,
        );
        await expectLater(ProductHttpController.deleteProduct('1'), throwsException);
      }, () => mockClient);
    });
  });

  group('CartHttpController', () {
    test('create, get (with/without userId), update (id & key fallback), delete', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'POST' && request.url.path == '/carts') {
          return http.Response('{}', 201);
        }
        if (request.method == 'GET' && request.url.path == '/carts') {
          return http.Response(
            jsonEncode([
              {
                'id': 'c1',
                'userId': 'u1',
                'productId': '101',
                'title': 'Kopi Kintamani',
                'thumbnail': 'assets/images/products/1g.png',
                'unitPrice': '45000',
                'qty': '2',
                'storeName': 'Toko Bali',
              },
            ]),
            200,
          );
        }
        if (request.method == 'PUT' &&
            (request.url.path == '/carts/c1' || request.url.path == '/carts/fallback-key')) {
          return http.Response('{}', 200);
        }
        if (request.method == 'DELETE' && request.url.path == '/carts/c1') {
          return http.Response('{}', 200);
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await CartHttpController.createCartItem(
          key: '101-default',
          productId: '101',
          title: 'Kopi Kintamani',
          thumbnail: 'assets/images/products/1g.png',
          unitPrice: 45000,
          qty: 2,
          storeName: 'Toko Bali',
          userId: 'u1',
        );

        final allItems = await CartHttpController.getCartItems();
        expect(allItems, hasLength(1));
        expect(allItems.first.id, 'c1');
        expect(allItems.first.userId, 'u1');
        expect(allItems.first.key, 'c1');
        expect(allItems.first.unitPrice, 45000);
        expect(allItems.first.qty, 2);

        final userItems = await CartHttpController.getCartItems(userId: 'u1');
        expect(userItems, hasLength(1));

        await CartHttpController.updateCartItem(allItems.first.copyWith(qty: 3));
        await CartHttpController.updateCartItem(
          const CartItem(
            key: 'fallback-key',
            productId: '101',
            title: 'Kopi Kintamani',
            thumbnail: 'assets/images/products/1g.png',
            unitPrice: 45000,
            qty: 1,
            storeName: 'Toko Bali',
          ),
        );
        await CartHttpController.deleteCartItem('c1');
      }, () => mockClient);

      expect(
        requests.map((r) => '${r.method} ${r.url.path}${r.url.hasQuery ? '?${r.url.query}' : ''}').toList(),
        [
          'POST /carts',
          'GET /carts',
          'GET /carts?userId=u1',
          'PUT /carts/c1',
          'PUT /carts/fallback-key',
          'DELETE /carts/c1',
        ],
      );
      final updatedWithId = jsonDecode(requests[3].body) as Map<String, dynamic>;
      expect(updatedWithId['id'], 'c1');
      expect(updatedWithId['userId'], 'u1');
      expect(updatedWithId['qty'], 3);
    });

    test('throws Exception on non-success status codes', () async {
      final mockClient = MockClient((_) async => http.Response('Error', 400));
      await http.runWithClient(() async {
        await expectLater(
          CartHttpController.createCartItem(
            key: 'k',
            productId: 'p',
            title: 't',
            thumbnail: 'img',
            unitPrice: 1000,
            qty: 1,
            storeName: 's',
          ),
          throwsException,
        );
        await expectLater(CartHttpController.getCartItems(), throwsException);
        await expectLater(
          CartHttpController.updateCartItem(
            const CartItem(
              key: 'k',
              productId: 'p',
              title: 't',
              thumbnail: 'img',
              unitPrice: 1000,
              qty: 1,
              storeName: 's',
            ),
          ),
          throwsException,
        );
        await expectLater(CartHttpController.deleteCartItem('k'), throwsException);
      }, () => mockClient);
    });
  });

  group('AccountHttpController', () {
    test('create, get (with/without usernameLower), update, delete succeed', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'POST' && request.url.path == '/users') {
          return http.Response('{}', 201);
        }
        if (request.method == 'GET' && request.url.path == '/users') {
          return http.Response(
            jsonEncode([
              {
                'id': 'u1',
                'username': 'Artha',
                'usernameLower': 'artha',
                'email': 'artha@mail.com',
                'phone': '081234567890',
                'photoUrl': '',
                'provider': 'password',
                'isSeller': 'true',
                'status': 'active',
                'createdAt': '2026-12-26',
              },
            ]),
            200,
          );
        }
        if (request.method == 'PUT' && request.url.path == '/users/u1') {
          return http.Response('{}', 200);
        }
        if (request.method == 'DELETE' && request.url.path == '/users/u1') {
          return http.Response('{}', 200);
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await AccountHttpController.createAccount(
          username: ' Artha ',
          email: ' Artha@Mail.com ',
          phone: '081234567890',
        );

        final accounts = await AccountHttpController.getAccounts();
        expect(accounts, hasLength(1));
        expect(accounts.first.id, 'u1');
        expect(accounts.first.email, 'artha@mail.com');
        expect(accounts.first.usernameLower, 'artha');
        expect(accounts.first.isSeller, isTrue);

        final filtered = await AccountHttpController.getAccounts(usernameLower: ' Artha ');
        expect(filtered, hasLength(1));

        await AccountHttpController.updateAccount(
          accounts.first.copyWith(phone: '089876543210'),
        );
        await AccountHttpController.deleteAccount('u1');
      }, () => mockClient);

      expect(
        requests.map((r) => '${r.method} ${r.url.path}${r.url.hasQuery ? '?${r.url.query}' : ''}').toList(),
        [
          'POST /users',
          'GET /users',
          'GET /users?usernameLower=artha',
          'PUT /users/u1',
          'DELETE /users/u1',
        ],
      );
      final createdBody = jsonDecode(requests[0].body) as Map<String, dynamic>;
      expect(createdBody['usernameLower'], 'artha');
      expect(createdBody['email'], 'artha@mail.com');
      expect(createdBody.containsKey('password'), isFalse);
      final updatedBody = jsonDecode(requests[3].body) as Map<String, dynamic>;
      expect(updatedBody['id'], 'u1');
      expect(updatedBody['phone'], '089876543210');
      expect(updatedBody['usernameLower'], 'artha');
      expect(updatedBody.containsKey('password'), isFalse);
    });

    test('throws Exception on non-success status codes', () async {
      final mockClient = MockClient((_) async => http.Response('Error', 503));
      await http.runWithClient(() async {
        await expectLater(
          AccountHttpController.createAccount(
            username: 'budi',
            email: 'budi@mail.com',
            phone: '0812',
          ),
          throwsException,
        );
        await expectLater(AccountHttpController.getAccounts(), throwsException);
        await expectLater(
          AccountHttpController.updateAccount(
            const UserAccount(
              id: 'u1',
              username: 'budi',
              email: 'budi@mail.com',
              phone: '0812',
            ),
          ),
          throwsException,
        );
        await expectLater(AccountHttpController.deleteAccount('u1'), throwsException);
      }, () => mockClient);
    });
  });

  group('WalletHttpController', () {
    test('Withdraw, Expense, and Refund CRUD succeed including string IDs', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'POST') {
          return http.Response('{}', 201);
        }
        if (request.method == 'GET' && request.url.path == '/withdrawals') {
          return http.Response(
            jsonEncode([
              {
                'id': '12',
                'role': 'seller',
                'tanggal': '2026-12-01 10:00',
                'jumlah': '250000',
                'nomorRekening': '1234567890',
                'namaBank': 'BCA',
                'status': 'approve',
              },
            ]),
            200,
          );
        }
        if (request.method == 'GET' && request.url.path == '/expenses') {
          return http.Response(
            jsonEncode([
              {
                'id': '7',
                'tanggal': '2026-12-01',
                'keterangan': 'Packaging',
                'jumlah': '50000',
              },
            ]),
            200,
          );
        }
        if (request.method == 'GET' && request.url.path == '/refunds') {
          return http.Response(
            jsonEncode([
              {
                'id': 3,
                'tanggal': '2026-12-01',
                'namaProduk': 'Kopi',
                'jumlah': '45000',
                'alasan': 'Rusak',
              },
            ]),
            200,
          );
        }
        if (request.method == 'PUT' || request.method == 'DELETE') {
          return http.Response('{}', 200);
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        // Withdrawals
        await WalletHttpController.createWithdraw(
          tanggal: '2026-12-01 10:00',
          jumlah: 250000,
          nomorRekening: '1234567890',
          namaBank: 'BCA',
          status: 'pending',
          role: 'seller',
        );
        final withdrawals = await WalletHttpController.getWithdrawals(role: 'seller');
        expect(withdrawals.first.id, 12);
        expect(withdrawals.first.jumlah, 250000);
        expect(withdrawals.first.role, 'seller');
        await WalletHttpController.getWithdrawals();
        await WalletHttpController.updateWithdraw(withdrawals.first.copyWith(status: 'approve'));
        await WalletHttpController.deleteWithdraw('12');

        // Expenses
        await WalletHttpController.createExpense(
          tanggal: '2026-12-01',
          keterangan: 'Packaging',
          jumlah: 50000,
        );
        final expenses = await WalletHttpController.getExpenses();
        expect(expenses.first.id, 7);
        expect(expenses.first.jumlah, 50000);
        await WalletHttpController.updateExpense(expenses.first.copyWith(jumlah: 60000));
        await WalletHttpController.deleteExpense('7');

        // Refunds
        await WalletHttpController.createRefund(
          tanggal: '2026-12-01',
          namaProduk: 'Kopi',
          jumlah: 45000,
          alasan: 'Rusak',
        );
        final refunds = await WalletHttpController.getRefunds();
        expect(refunds.first.id, 3);
        expect(refunds.first.jumlah, 45000);
        await WalletHttpController.updateRefund(refunds.first.copyWith(alasan: 'Salah kirim'));
        await WalletHttpController.deleteRefund('3');
      }, () => mockClient);

      expect(
        requests.map((r) => '${r.method} ${r.url.path}${r.url.hasQuery ? '?${r.url.query}' : ''}').toList(),
        [
          'POST /withdrawals',
          'GET /withdrawals?role=seller',
          'GET /withdrawals',
          'PUT /withdrawals/12',
          'DELETE /withdrawals/12',
          'POST /expenses',
          'GET /expenses',
          'PUT /expenses/7',
          'DELETE /expenses/7',
          'POST /refunds',
          'GET /refunds',
          'PUT /refunds/3',
          'DELETE /refunds/3',
        ],
      );
      expect((jsonDecode(requests[3].body) as Map<String, dynamic>)['role'], 'seller');
      expect((jsonDecode(requests[7].body) as Map<String, dynamic>)['jumlah'], 60000);
      expect((jsonDecode(requests[11].body) as Map<String, dynamic>)['alasan'], 'Salah kirim');
    });

    test('throws Exception on non-success status codes', () async {
      final mockClient = MockClient((_) async => http.Response('Error', 500));
      await http.runWithClient(() async {
        await expectLater(
          WalletHttpController.createWithdraw(
            tanggal: '2026-12-01',
            jumlah: 10000,
            nomorRekening: '12345678',
            namaBank: 'BCA',
            status: 'pending',
          ),
          throwsException,
        );
        await expectLater(WalletHttpController.getWithdrawals(), throwsException);
        await expectLater(
          WalletHttpController.updateWithdraw(
            const WithdrawRecord(
              id: 1,
              tanggal: '2026-12-01',
              jumlah: 10000,
              nomorRekening: '12345678',
              namaBank: 'BCA',
              status: 'pending',
            ),
          ),
          throwsException,
        );
        await expectLater(WalletHttpController.deleteWithdraw('1'), throwsException);

        await expectLater(
          WalletHttpController.createExpense(
            tanggal: '2026-12-01',
            keterangan: 'x',
            jumlah: 1000,
          ),
          throwsException,
        );
        await expectLater(WalletHttpController.getExpenses(), throwsException);
        await expectLater(
          WalletHttpController.updateExpense(
            const ExpenseItem(
              id: 1,
              tanggal: '2026-12-01',
              keterangan: 'x',
              jumlah: 1000,
            ),
          ),
          throwsException,
        );
        await expectLater(WalletHttpController.deleteExpense('1'), throwsException);

        await expectLater(
          WalletHttpController.createRefund(
            tanggal: '2026-12-01',
            namaProduk: 'x',
            jumlah: 1000,
            alasan: 'y',
          ),
          throwsException,
        );
        await expectLater(WalletHttpController.getRefunds(), throwsException);
        await expectLater(
          WalletHttpController.updateRefund(
            const RefundItem(
              id: 1,
              tanggal: '2026-12-01',
              namaProduk: 'x',
              jumlah: 1000,
              alasan: 'y',
            ),
          ),
          throwsException,
        );
        await expectLater(WalletHttpController.deleteRefund('1'), throwsException);
      }, () => mockClient);
    });
  });

  group('OrderHttpController', () {
    test('create, get (with/without userId), update, delete succeed', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'POST' && request.url.path == '/orders') {
          return http.Response('{}', 201);
        }
        if (request.method == 'GET' && request.url.path == '/orders') {
          return http.Response(
            jsonEncode([
              {
                'id': 'ord-1',
                'userId': 'u1',
                'username': 'Aditya',
                'storeName': 'Kriya Ubud Living',
                'items': [
                  {
                    'productId': '5',
                    'qty': '1',
                    'title': 'Keranjang Anyaman Ate Bulat',
                    'unitPrice': '135000',
                    'variantName': 'Varian Standar',
                  },
                ],
                'subtotal': '135000',
                'shippingCost': '12000',
                'serviceFee': '1350',
                'grandTotal': '148350',
                'courier': 'JNE Reguler',
                'payment': 'BCA Virtual Account',
                'location': 'Rumah · Aditya',
                'shippingAddress': {'fullAddress': 'Jl. Babatan Pratama'},
                'status': 'dibayar_escrow',
                'createdAt': '2026-12-28 21:23',
              },
            ]),
            200,
          );
        }
        if (request.method == 'PUT' && request.url.path == '/orders/ord-1') {
          return http.Response('{}', 200);
        }
        if (request.method == 'DELETE' && request.url.path == '/orders/ord-1') {
          return http.Response('{}', 200);
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await OrderHttpController.createOrder(
          userId: 'u1',
          username: 'Aditya',
          storeName: 'Kriya Ubud Living',
          items: const [
            OrderItem(
              productId: '5',
              title: 'Keranjang Anyaman Ate Bulat',
              variantName: 'Varian Standar',
              unitPrice: 135000,
              qty: 1,
            ),
          ],
          subtotal: 135000,
          shippingCost: 12000,
          serviceFee: 1350,
          grandTotal: 148350,
          courier: 'JNE Reguler',
          payment: 'BCA Virtual Account',
          location: 'Rumah · Aditya',
          shippingAddress: const {'fullAddress': 'Jl. Babatan Pratama'},
          createdAt: '2026-12-28 21:23',
        );

        final orders = await OrderHttpController.getOrders();
        expect(orders, hasLength(1));
        expect(orders.first.id, 'ord-1');
        expect(orders.first.grandTotal, 148350);
        expect(orders.first.items.first.unitPrice, 135000);
        expect(orders.first.shippingAddress['fullAddress'], 'Jl. Babatan Pratama');

        await OrderHttpController.getOrders(userId: 'u1');
        await OrderHttpController.updateOrder(orders.first.copyWith(status: 'selesai'));
        await OrderHttpController.deleteOrder('ord-1');
      }, () => mockClient);

      expect(
        requests.map((r) => '${r.method} ${r.url.path}${r.url.hasQuery ? '?${r.url.query}' : ''}').toList(),
        [
          'POST /orders',
          'GET /orders',
          'GET /orders?userId=u1',
          'PUT /orders/ord-1',
          'DELETE /orders/ord-1',
        ],
      );
      final updatedBody = jsonDecode(requests[3].body) as Map<String, dynamic>;
      expect(updatedBody['status'], 'selesai');
      expect((updatedBody['items'] as List).first['productId'], '5');
    });

    test('throws Exception on non-success status codes', () async {
      final mockClient = MockClient((_) async => http.Response('Error', 500));
      await http.runWithClient(() async {
        await expectLater(
          OrderHttpController.createOrder(
            userId: 'u1',
            username: 'Aditya',
            storeName: 'Toko',
            items: const [],
            subtotal: 0,
            shippingCost: 0,
            serviceFee: 0,
            grandTotal: 0,
            courier: 'JNE',
            payment: 'BCA',
            location: 'Bali',
          ),
          throwsException,
        );
        await expectLater(OrderHttpController.getOrders(), throwsException);
        await expectLater(
          OrderHttpController.updateOrder(
            const OrderModel(
              id: 'ord-1',
              userId: 'u1',
              username: 'Aditya',
              storeName: 'Toko',
              items: [],
              subtotal: 0,
              shippingCost: 0,
              serviceFee: 0,
              grandTotal: 0,
              courier: 'JNE',
              payment: 'BCA',
              location: 'Bali',
            ),
          ),
          throwsException,
        );
        await expectLater(OrderHttpController.deleteOrder('ord-1'), throwsException);
      }, () => mockClient);
    });
  });

  group('ChatHttpController', () {
    test('create, get, update, delete succeed including string bool isSeller', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'POST' && request.url.path == '/chats') {
          return http.Response('{}', 201);
        }
        if (request.method == 'GET' && request.url.path == '/chats') {
          return http.Response(
            jsonEncode([
              {
                'id': 'chat-1',
                'name': 'Sakamoto',
                'avatar': 'assets/images/Sakamoto.jpg',
                'messages': [
                  {
                    'id': 'm1',
                    'isSeller': false,
                    'text': 'Halo kak, apakah ready?',
                    'time': '09:15',
                  },
                  {
                    'id': 'm2',
                    'isSeller': 'true',
                    'text': 'Ready kak!',
                    'time': '09:17',
                  },
                ],
              },
            ]),
            200,
          );
        }
        if (request.method == 'PUT' && request.url.path == '/chats/chat-1') {
          return http.Response('{}', 200);
        }
        if (request.method == 'DELETE' && request.url.path == '/chats/chat-1') {
          return http.Response('{}', 200);
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await ChatHttpController.createChat(
          name: 'Sakamoto',
          messages: const [
            ChatMessage(id: 'm1', text: 'Halo kak', isSeller: false, time: '09:15'),
          ],
        );

        final chats = await ChatHttpController.getChats();
        expect(chats, hasLength(1));
        expect(chats.first.id, 'chat-1');
        expect(chats.first.messages, hasLength(2));
        expect(chats.first.messages[0].isSeller, isFalse);
        expect(chats.first.messages[1].isSeller, isTrue);

        await ChatHttpController.updateChat(
          chats.first.copyWith(name: 'Sakamoto Store'),
        );
        await ChatHttpController.deleteChat('chat-1');
      }, () => mockClient);

      expect(requests.map((r) => '${r.method} ${r.url.path}').toList(), [
        'POST /chats',
        'GET /chats',
        'PUT /chats/chat-1',
        'DELETE /chats/chat-1',
      ]);
      final updatedBody = jsonDecode(requests[2].body) as Map<String, dynamic>;
      expect(updatedBody['id'], 'chat-1');
      expect(updatedBody['name'], 'Sakamoto Store');
    });

    test('throws Exception on non-success status codes', () async {
      final mockClient = MockClient((_) async => http.Response('Error', 500));
      await http.runWithClient(() async {
        await expectLater(ChatHttpController.createChat(name: 'Test'), throwsException);
        await expectLater(ChatHttpController.getChats(), throwsException);
        await expectLater(
          ChatHttpController.updateChat(
            const ChatThread(
              id: 'chat-1',
              name: 'Test',
              avatar: 'assets/images/Sakamoto.jpg',
              messages: [],
            ),
          ),
          throwsException,
        );
        await expectLater(ChatHttpController.deleteChat('chat-1'), throwsException);
      }, () => mockClient);
    });
  });

  group('KycHttpController', () {
    test('create, get (with/without userId), update, delete succeed with base64 images', () async {
      final sampleBase64 = base64Encode([1, 2, 3, 4]);
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'POST' && request.url.path == '/kyc_submissions') {
          return http.Response('{}', 201);
        }
        if (request.method == 'GET' && request.url.path == '/kyc_submissions') {
          return http.Response(
            jsonEncode([
              {
                'id': 'kyc-1',
                'userId': 'u1',
                'ownerUsername': 'artha',
                'namaToko': 'toko berkah',
                'nomorTelepon': '08133333333',
                'deskripsiToko': 'toko berkah selalu',
                'nik': '1111111111111111',
                'bank': 'Bank Central Asia (BCA)',
                'nomorRekening': '11111111111111',
                'namaPemilik': 'artha jaya',
                'kabupaten': 'Gianyar',
                'alamatLengkap': 'jalan kenangan',
                'provinsi': 'Provinsi Bali',
                'logoBase64': sampleBase64,
                'ktpBase64': sampleBase64,
                'selfieBase64': sampleBase64,
                'status': 'approved',
                'rejectionReason': '',
                'createdAt': '2026-12-26',
              },
            ]),
            200,
          );
        }
        if (request.method == 'PUT' && request.url.path == '/kyc_submissions/kyc-1') {
          return http.Response('{}', 200);
        }
        if (request.method == 'DELETE' && request.url.path == '/kyc_submissions/kyc-1') {
          return http.Response('{}', 200);
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await KycHttpController.createKyc(
          userId: 'u1',
          ownerUsername: 'artha',
          namaToko: 'toko berkah',
          nomorTelepon: '08133333333',
          deskripsiToko: 'toko berkah selalu',
          nik: '1111111111111111',
          bank: 'Bank Central Asia (BCA)',
          nomorRekening: '11111111111111',
          namaPemilik: 'artha jaya',
          kabupaten: 'Gianyar',
          alamatLengkap: 'jalan kenangan',
          logoBase64: sampleBase64,
          ktpBase64: sampleBase64,
          selfieBase64: sampleBase64,
          createdAt: '2026-12-26',
        );

        final submissions = await KycHttpController.getKycSubmissions();
        expect(submissions, hasLength(1));
        expect(submissions.first.id, 'kyc-1');
        expect(submissions.first.status, KycStatus.approved);
        expect(submissions.first.logoImage?.toBase64(), sampleBase64);
        expect(submissions.first.ktpImage?.toBase64(), sampleBase64);
        expect(submissions.first.selfieImage?.toBase64(), sampleBase64);

        await KycHttpController.getKycSubmissions(userId: 'u1');
        await KycHttpController.updateKyc(
          submissions.first.copyWith(namaToko: 'toko berkah jaya'),
        );
        await KycHttpController.deleteKyc('kyc-1');
      }, () => mockClient);

      expect(
        requests.map((r) => '${r.method} ${r.url.path}${r.url.hasQuery ? '?${r.url.query}' : ''}').toList(),
        [
          'POST /kyc_submissions',
          'GET /kyc_submissions',
          'GET /kyc_submissions?userId=u1',
          'PUT /kyc_submissions/kyc-1',
          'DELETE /kyc_submissions/kyc-1',
        ],
      );
      final updatedBody = jsonDecode(requests[3].body) as Map<String, dynamic>;
      expect(updatedBody['namaToko'], 'toko berkah jaya');
      expect(updatedBody['logoBase64'], sampleBase64);
    });

    test('throws Exception on non-success status codes', () async {
      final mockClient = MockClient((_) async => http.Response('Error', 500));
      await http.runWithClient(() async {
        await expectLater(
          KycHttpController.createKyc(
            userId: 'u1',
            ownerUsername: 'artha',
            namaToko: 'toko',
            nomorTelepon: '0812',
            deskripsiToko: 'desc',
            nik: '123',
            bank: 'BCA',
            nomorRekening: '456',
            namaPemilik: 'artha',
            kabupaten: 'Gianyar',
            alamatLengkap: 'jl',
          ),
          throwsException,
        );
        await expectLater(KycHttpController.getKycSubmissions(), throwsException);
        await expectLater(
          KycHttpController.updateKyc(
            const KycSubmission(
              id: 'kyc-1',
              userId: 'u1',
              ownerUsername: 'artha',
              namaToko: 'toko',
              nomorTelepon: '0812',
              deskripsiToko: 'desc',
              nik: '123',
              bank: 'BCA',
              nomorRekening: '456',
              namaPemilik: 'artha',
              kabupaten: 'Gianyar',
              alamatLengkap: 'jl',
            ),
          ),
          throwsException,
        );
        await expectLater(KycHttpController.deleteKyc('kyc-1'), throwsException);
      }, () => mockClient);
    });
  });

  group('StoreHttpController', () {
    test('create, get (with/without ownerId), update, delete succeed', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'POST' && request.url.path == '/stores') {
          return http.Response('{}', 201);
        }
        if (request.method == 'GET' && request.url.path == '/stores') {
          return http.Response(
            jsonEncode([
              {
                'id': 'st-1',
                'ownerId': 'u1',
                'ownerUsername': 'artha',
                'namaToko': 'toko berkah',
                'nomorTelepon': '08133333333',
                'kabupaten': 'Gianyar',
                'alamatLengkap': 'jalan kenangan',
                'logoBase64': '',
                'status': 'suspended',
                'suspendType': 'temp',
                'suspendUntil': '2026-12-31',
                'suspendReason': 'Verifikasi',
                'createdAt': '2026-12-26',
              },
            ]),
            200,
          );
        }
        if (request.method == 'PUT' && request.url.path == '/stores/st-1') {
          return http.Response('{}', 200);
        }
        if (request.method == 'DELETE' && request.url.path == '/stores/st-1') {
          return http.Response('{}', 200);
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await StoreHttpController.createStore(
          ownerId: 'u1',
          ownerUsername: 'artha',
          namaToko: 'toko berkah',
          nomorTelepon: '08133333333',
          kabupaten: 'Gianyar',
          alamatLengkap: 'jalan kenangan',
          createdAt: '2026-12-26',
        );

        final stores = await StoreHttpController.getStores();
        expect(stores, hasLength(1));
        expect(stores.first.id, 'st-1');
        expect(stores.first.isSuspended, isTrue);

        await StoreHttpController.getStores(ownerId: 'u1');
        await StoreHttpController.updateStore(
          stores.first.copyWith(status: 'active', suspendReason: ''),
        );
        await StoreHttpController.deleteStore('st-1');
      }, () => mockClient);

      expect(
        requests.map((r) => '${r.method} ${r.url.path}${r.url.hasQuery ? '?${r.url.query}' : ''}').toList(),
        [
          'POST /stores',
          'GET /stores',
          'GET /stores?ownerId=u1',
          'PUT /stores/st-1',
          'DELETE /stores/st-1',
        ],
      );
      final updatedBody = jsonDecode(requests[3].body) as Map<String, dynamic>;
      expect(updatedBody['status'], 'active');
      expect(updatedBody['ownerId'], 'u1');
    });

    test('throws Exception on non-success status codes', () async {
      final mockClient = MockClient((_) async => http.Response('Error', 500));
      await http.runWithClient(() async {
        await expectLater(
          StoreHttpController.createStore(
            ownerId: 'u1',
            ownerUsername: 'artha',
            namaToko: 'toko',
            nomorTelepon: '0812',
            kabupaten: 'Gianyar',
            alamatLengkap: 'jl',
          ),
          throwsException,
        );
        await expectLater(StoreHttpController.getStores(), throwsException);
        await expectLater(
          StoreHttpController.updateStore(
            const StoreModel(
              id: 'st-1',
              ownerId: 'u1',
              ownerUsername: 'artha',
              namaToko: 'toko',
              nomorTelepon: '0812',
              kabupaten: 'Gianyar',
              alamatLengkap: 'jl',
            ),
          ),
          throwsException,
        );
        await expectLater(StoreHttpController.deleteStore('st-1'), throwsException);
      }, () => mockClient);
    });
  });

  group('AddressHttpController', () {
    test('create, get (with/without userId), update, delete succeed', () async {
      final requests = <http.Request>[];
      final mockClient = MockClient((request) async {
        requests.add(request);
        if (request.method == 'POST' && request.url.path == '/addresses') {
          return http.Response('{}', 201);
        }
        if (request.method == 'GET' && request.url.path == '/addresses') {
          return http.Response(
            jsonEncode([
              {
                'id': 'addr-1',
                'userId': 'u1',
                'label': 'Rumah',
                'recipientName': 'Aditya',
                'phone': '081234567891',
                'fullAddress': 'Jl. Babatan Pratama VI Blok D No.2',
                'note': '',
                'latitude': '-7.3151474',
                'longitude': 112.6872406,
                'isPrimary': 'true',
                'createdAt': '2026-12-28 21:22',
              },
            ]),
            200,
          );
        }
        if (request.method == 'PUT' && request.url.path == '/addresses/addr-1') {
          return http.Response('{}', 200);
        }
        if (request.method == 'DELETE' && request.url.path == '/addresses/addr-1') {
          return http.Response('{}', 200);
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await AddressHttpController.createAddress(
          userId: 'u1',
          label: 'Rumah',
          recipientName: 'Aditya',
          phone: '081234567891',
          fullAddress: 'Jl. Babatan Pratama VI Blok D No.2',
          latitude: -7.3151474,
          longitude: 112.6872406,
          isPrimary: true,
          createdAt: '2026-12-28 21:22',
        );

        final addresses = await AddressHttpController.getAddresses();
        expect(addresses, hasLength(1));
        expect(addresses.first.id, 'addr-1');
        expect(addresses.first.latitude, closeTo(-7.3151474, 0.0001));
        expect(addresses.first.longitude, closeTo(112.6872406, 0.0001));
        expect(addresses.first.isPrimary, isTrue);

        await AddressHttpController.getAddresses(userId: 'u1');
        await AddressHttpController.updateAddress(
          addresses.first.copyWith(note: 'Pagar hitam'),
        );
        await AddressHttpController.deleteAddress('addr-1');
      }, () => mockClient);

      expect(
        requests.map((r) => '${r.method} ${r.url.path}${r.url.hasQuery ? '?${r.url.query}' : ''}').toList(),
        [
          'POST /addresses',
          'GET /addresses',
          'GET /addresses?userId=u1',
          'PUT /addresses/addr-1',
          'DELETE /addresses/addr-1',
        ],
      );
      final updatedBody = jsonDecode(requests[3].body) as Map<String, dynamic>;
      expect(updatedBody['note'], 'Pagar hitam');
      expect(updatedBody['isPrimary'], isTrue);
    });

    test('throws Exception on non-success status codes', () async {
      final mockClient = MockClient((_) async => http.Response('Error', 500));
      await http.runWithClient(() async {
        await expectLater(
          AddressHttpController.createAddress(
            userId: 'u1',
            label: 'Rumah',
            recipientName: 'Aditya',
            phone: '0812',
            fullAddress: 'Jl. Test',
          ),
          throwsException,
        );
        await expectLater(AddressHttpController.getAddresses(), throwsException);
        await expectLater(
          AddressHttpController.updateAddress(
            const AddressModel(
              id: 'addr-1',
              userId: 'u1',
              label: 'Rumah',
              recipientName: 'Aditya',
              phone: '0812',
              fullAddress: 'Jl. Test',
            ),
          ),
          throwsException,
        );
        await expectLater(AddressHttpController.deleteAddress('addr-1'), throwsException);
      }, () => mockClient);
    });
  });

  test('MonthlySale toJson and fromJson round-trip safely', () {
    final sale = MonthlySale.fromJson({'bulan': '2026-11', 'totalPenjualan': '8200000'});
    expect(sale.bulan, '2026-11');
    expect(sale.totalPenjualan, 8200000);
    expect(sale.toJson(), {'bulan': '2026-11', 'totalPenjualan': 8200000});
  });
}
