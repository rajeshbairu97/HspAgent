class EasebuzzPaymentModel {
  final String txnid;
  final int amount;
  final String productinfo;
  final String firstname;
  final String email;
  final String phone;
  final String surl;
  final String furl;
  final String hash;
  final String? udf1;
  final String? udf2;
  final String? udf3;
  final String? udf4;
  final String? udf5;

  EasebuzzPaymentModel({
    required this.txnid,
    required this.amount,
    required this.productinfo,
    required this.firstname,
    required this.email,
    required this.phone,
    required this.surl,
    required this.furl,
    required this.hash,
    this.udf1,
    this.udf2,
    this.udf3,
    this.udf4,
    this.udf5,
  });

  Map<String, dynamic> toMap() {
    return {
      'txnid': txnid,
      'amount': amount,
      'productinfo': productinfo,
      'firstname': firstname,
      'email': email,
      'phone': phone,
      'surl': surl,
      'furl': furl,
      'hash': hash,
      'udf1': udf1 ?? '',
      'udf2': udf2 ?? '',
      'udf3': udf3 ?? '',
      'udf4': udf4 ?? '',
      'udf5': udf5 ?? '',
    };
  }
}
