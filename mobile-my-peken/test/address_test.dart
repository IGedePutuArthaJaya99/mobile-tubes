import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:mobile_my_peken/core/services/location_service.dart';
import 'package:mobile_my_peken/core/utils/formatters.dart';
import 'package:mobile_my_peken/features/buyer/address/models/user_address.dart';
import 'package:mobile_my_peken/features/buyer/address/state/address_state.dart';

UserAddress _sampleAddress({
  String id = '',
  String label = 'Rumah',
  String recipientName = 'Budi Santoso',
  String phone = '081234567890',
  String fullAddress = 'Jl. Raya Puputan No. 14, Denpasar, Bali',
  String note = '',
  double? latitude = -8.670458,
  double? longitude = 115.212629,
  bool isPrimary = false,
  String createdAt = '2026-12-28 10:00',
}) => UserAddress(
  id: id,
  userId: 'usr-1',
  label: label,
  recipientName: recipientName,
  phone: phone,
  fullAddress: fullAddress,
  note: note,
  latitude: latitude,
  longitude: longitude,
  isPrimary: isPrimary,
  createdAt: createdAt,
);

void main() {
  group('Model UserAddress', () {
    test('konversi toMap dan fromMap termasuk koordinat pinpoint', () {
      final original = _sampleAddress(
        id: 'addr-1',
        label: 'Rumah Denpasar',
        recipientName: 'Budi Santoso',
        phone: '6281234567890',
        fullAddress: 'Jl. Teuku Umar No. 45, Denpasar, Bali',
        note: 'Dekat pos satpam',
        isPrimary: true,
      );

      final restored = UserAddress.fromMap(original.toMap(), id: original.id);

      expect(restored.id, original.id);
      expect(restored.userId, original.userId);
      expect(restored.label, original.label);
      expect(restored.recipientName, original.recipientName);
      expect(restored.phone, original.phone);
      expect(restored.fullAddress, original.fullAddress);
      expect(restored.note, original.note);
      expect(restored.latitude, original.latitude);
      expect(restored.longitude, original.longitude);
      expect(restored.isPrimary, isTrue);
      expect(restored.createdAt, original.createdAt);
      expect(restored.hasPinpoint, isTrue);
      expect(restored.shortLabel, 'Rumah Denpasar - Budi Santoso');
      expect(
        restored.formattedAddress,
        'Jl. Teuku Umar No. 45, Denpasar, Bali (Dekat pos satpam)',
      );
    });

    test('parse koordinat dari num, string, dan null', () {
      final fromNum = UserAddress.fromMap({
        'label': 'Kantor',
        'latitude': -8,
        'longitude': 115.25,
      }, id: 'a-num');
      expect(fromNum.latitude, -8.0);
      expect(fromNum.longitude, 115.25);
      expect(fromNum.hasPinpoint, isTrue);

      final fromString = UserAddress.fromMap({
        'label': 'Kos',
        'latitude': '-8.670458',
        'longitude': '115.212629',
      }, id: 'a-str');
      expect(fromString.latitude, -8.670458);
      expect(fromString.longitude, 115.212629);
      expect(fromString.hasPinpoint, isTrue);

      final fromNull = UserAddress.fromMap({
        'label': 'Gudang',
        'latitude': null,
        'longitude': 'bukan-angka',
      }, id: 'a-null');
      expect(fromNull.latitude, isNull);
      expect(fromNull.longitude, isNull);
      expect(fromNull.hasPinpoint, isFalse);
      expect(fromNull.copyWith(clearPinpoint: true).hasPinpoint, isFalse);
    });

    test('pencarian matchesQuery di semua field alamat', () {
      final address = _sampleAddress(
        label: 'Kantor Renon',
        recipientName: 'Made Wirawan',
        phone: '6285792341180',
        fullAddress: 'Jl. Merdeka No. 4, Denpasar Timur',
        note: 'Depan warung',
      );

      expect(address.matchesQuery(''), isTrue);
      expect(address.matchesQuery('  renon '), isTrue);
      expect(address.matchesQuery('wirawan'), isTrue);
      expect(address.matchesQuery('92341180'), isTrue);
      expect(address.matchesQuery('denpasar timur'), isTrue);
      expect(address.matchesQuery('warung'), isTrue);
      expect(address.matchesQuery('gianyar'), isFalse);
    });

    test('formattedAddress tanpa catatan dan clearPinpoint menghapus koordinat', () {
      final address = _sampleAddress(note: '   ');
      expect(address.formattedAddress, address.fullAddress);

      final cleared = address.copyWith(clearPinpoint: true);
      expect(cleared.hasPinpoint, isFalse);
      expect(cleared.latitude, isNull);
      expect(cleared.longitude, isNull);
    });
  });

  group('formatPlacemarkAddress', () {
    test('mengabaikan nilai kosong dan duplikat', () {
      const placemark = Placemark(
        street: 'Jl. Merdeka No. 4',
        subLocality: 'Sumerta Kelod',
        locality: 'Denpasar Timur',
        subAdministrativeArea: 'denpasar timur',
        administrativeArea: 'Bali',
        postalCode: '  ',
        country: 'Indonesia',
      );

      expect(
        formatPlacemarkAddress(placemark),
        'Jl. Merdeka No. 4, Sumerta Kelod, Denpasar Timur, Bali, Indonesia',
      );
    });
  });

  group('isValidAddressPhone', () {
    test('validasi awalan 08 dan 628', () {
      expect(isValidAddressPhone('081234567890'), isTrue);
      expect(isValidAddressPhone('6285792341180'), isTrue);
      expect(isValidAddressPhone('081234567'), isFalse);
      expect(isValidAddressPhone('0211234567'), isFalse);
      expect(isValidAddressPhone('62801234567'), isFalse);
      expect(isValidAddressPhone('abc12345678'), isFalse);
    });
  });

  group('AddressState mode lokal', () {
    late AddressState state;

    setUp(() {
      state = AddressState();
    });

    tearDown(() {
      state.dispose();
    });

    test('alamat pertama otomatis menjadi alamat utama dan aktif', () async {
      final err = await state.addAddress(
        _sampleAddress(label: 'Rumah', isPrimary: false, createdAt: '2026-12-28 09:00'),
      );

      expect(err, isNull);
      expect(state.addresses.length, 1);
      expect(state.addresses.first.isPrimary, isTrue);
      expect(state.activeAddress?.id, state.addresses.first.id);
    });

    test('menambah alamat utama baru menggantikan alamat utama lama', () async {
      await state.addAddress(_sampleAddress(label: 'Rumah', createdAt: '2026-12-28 09:00'));
      final firstId = state.addresses.first.id;

      await state.addAddress(
        _sampleAddress(label: 'Kantor', isPrimary: true, createdAt: '2026-12-28 10:00'),
      );

      expect(state.addresses.length, 2);
      expect(state.addresses.first.label, 'Kantor');
      expect(state.addresses.first.isPrimary, isTrue);
      expect(state.addresses.last.id, firstId);
      expect(state.addresses.last.isPrimary, isFalse);
      expect(state.activeAddress?.label, 'Kantor');
    });

    test('ubah pilihan, alamat utama, dan update alamat', () async {
      await state.addAddress(_sampleAddress(label: 'Rumah', createdAt: '2026-12-28 09:00'));
      await state.addAddress(_sampleAddress(label: 'Kos', createdAt: '2026-12-28 10:00'));
      final kosId = state.addresses.firstWhere((a) => a.label == 'Kos').id;

      state.selectAddress(kosId);
      expect(state.selectedAddressId, kosId);

      final setErr = await state.setPrimaryAddress(kosId);
      expect(setErr, isNull);
      expect(state.primaryAddress?.id, kosId);
      expect(state.addresses.first.id, kosId);

      final updated = state.primaryAddress!.copyWith(
        label: 'Kos Baru',
        isPrimary: false,
      );
      final updErr = await state.updateAddress(updated);
      expect(updErr, isNull);
      expect(state.primaryAddress?.label, 'Kos Baru');
      expect(state.primaryAddress?.isPrimary, isTrue);
    });

    test('hapus alamat utama mempromosikan alamat tersisa dan reset mengosongkan state', () async {
      await state.addAddress(_sampleAddress(label: 'Rumah', createdAt: '2026-12-28 09:00'));
      await state.addAddress(_sampleAddress(label: 'Kantor', createdAt: '2026-12-28 10:00'));
      final primaryId = state.primaryAddress!.id;

      final delErr = await state.deleteAddress(primaryId);
      expect(delErr, isNull);
      expect(state.addresses.length, 1);
      expect(state.addresses.first.label, 'Kantor');
      expect(state.addresses.first.isPrimary, isTrue);
      expect(state.activeAddress?.label, 'Kantor');

      state.reset();
      expect(state.hasAddresses, isFalse);
      expect(state.activeAddress, isNull);
      expect(state.primaryAddress, isNull);
    });
  });
}
