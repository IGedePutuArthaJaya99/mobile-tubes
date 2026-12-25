import '../../../../core/utils/image_picker_helper.dart';

enum KycStatus { draft, pending, approved }

class KycSubmission {
  const KycSubmission({
    required this.namaToko,
    required this.nomorTelepon,
    required this.deskripsiToko,
    required this.nik,
    required this.bank,
    required this.nomorRekening,
    required this.namaPemilik,
    required this.kabupaten,
    required this.alamatLengkap,
    this.logoImage,
    this.ktpImage,
    this.selfieImage,
    this.provinsi = 'Provinsi Bali',
    this.status = KycStatus.pending,
  });

  final String namaToko, nomorTelepon, deskripsiToko, nik, bank, nomorRekening;
  final String namaPemilik, kabupaten, alamatLengkap, provinsi;
  final PickedImageData? logoImage, ktpImage, selfieImage;
  final KycStatus status;

  bool get isSubmitted => status == KycStatus.pending || status == KycStatus.approved;
  bool get isApproved => status == KycStatus.approved;

  KycSubmission copyWith({KycStatus? status}) => KycSubmission(
    namaToko: namaToko,
    nomorTelepon: nomorTelepon,
    deskripsiToko: deskripsiToko,
    nik: nik,
    bank: bank,
    nomorRekening: nomorRekening,
    namaPemilik: namaPemilik,
    kabupaten: kabupaten,
    alamatLengkap: alamatLengkap,
    logoImage: logoImage,
    ktpImage: ktpImage,
    selfieImage: selfieImage,
    provinsi: provinsi,
    status: status ?? this.status,
  );
}
