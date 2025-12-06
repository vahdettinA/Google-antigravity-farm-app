class BkuModel {
  final List<Data> data;

  BkuModel({required this.data});

  factory BkuModel.fromJson(Map<String, dynamic> json) {
    return BkuModel(
      data: (json['data'] as List<dynamic>)
          .map((e) => Data.fromJson(e))
          .toList(),
    );
  }
}

class Data {
  final String bitkiBirlesikAdi;
  final int bitkiId;
  final String ruhsatBirlesikAdi;
  final int ruhsatId;
  final String aktifMaddeAdi;
  final int aktifMaddeId;
  final String zararliBirlesikAdi;
  final int zararliId;
  final int zararliKaynakId;
  final String ruhsatGrubu;
  final String ruhsatKontrollerAdi;
  final String tavsiyeKontrollerAdi;
  final String tavsiyeGuncelleAksiyonu;
  final String tavsiyeDurumu;
  final int durumId;
  final bool isMrlOraniVar;
  final int id;
  final String dozu;
  final String ilacHasatArasiSure;
  final bool isEntegre;
  final bool isDetayLinkiGorunsun;
  final dynamic tavsiyeTarihi;

  Data({
    required this.bitkiBirlesikAdi,
    required this.bitkiId,
    required this.ruhsatBirlesikAdi,
    required this.ruhsatId,
    required this.aktifMaddeAdi,
    required this.aktifMaddeId,
    required this.zararliBirlesikAdi,
    required this.zararliId,
    required this.zararliKaynakId,
    required this.ruhsatGrubu,
    required this.ruhsatKontrollerAdi,
    required this.tavsiyeKontrollerAdi,
    required this.tavsiyeGuncelleAksiyonu,
    required this.tavsiyeDurumu,
    required this.durumId,
    required this.isMrlOraniVar,
    required this.id,
    required this.dozu,
    required this.ilacHasatArasiSure,
    required this.isEntegre,
    required this.isDetayLinkiGorunsun,
    this.tavsiyeTarihi,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    bool parseBool(dynamic value) {
      if (value == null) return false;
      if (value is bool) return value;
      if (value is int) return value == 1;
      return false;
    }

    String parseString(dynamic value) {
      if (value == null) return '-';
      return value.toString();
    }

    return Data(
      bitkiBirlesikAdi: parseString(json['bitkiBirlesikAdi']),
      bitkiId: parseInt(json['bitkiId']),
      ruhsatBirlesikAdi: parseString(json['ruhsatBirlesikAdi']),
      ruhsatId: parseInt(json['ruhsatId']),
      aktifMaddeAdi: parseString(json['aktifMaddeAdi']),
      aktifMaddeId: parseInt(json['aktifMaddeId']),
      zararliBirlesikAdi: parseString(json['zararliBirlesikAdi']),
      zararliId: parseInt(json['zararliId']),
      zararliKaynakId: parseInt(json['zararliKaynakId']),
      ruhsatGrubu: parseString(json['ruhsatGrubu']),
      ruhsatKontrollerAdi: parseString(json['ruhsatKontrollerAdi']),
      tavsiyeKontrollerAdi: parseString(json['tavsiyeKontrollerAdi']),
      tavsiyeGuncelleAksiyonu: parseString(json['tavsiyeGuncelleAksiyonu']),
      tavsiyeDurumu: parseString(json['tavsiyeDurumu']),
      durumId: parseInt(json['durumId']),
      isMrlOraniVar: parseBool(json['isMrlOraniVar']),
      id: parseInt(json['id']),
      dozu: parseString(json['dozu']),
      ilacHasatArasiSure: parseString(json['ilacHasatArasiSure']),
      isEntegre: parseBool(json['isEntegre']),
      isDetayLinkiGorunsun: parseBool(json['isDetayLinkiGorunsun']),
      tavsiyeTarihi: json['tavsiyeTarihi'],
    );
  }
}
