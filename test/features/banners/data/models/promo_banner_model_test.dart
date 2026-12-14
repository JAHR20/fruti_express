import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/banners/data/models/promo_banner_model.dart';

import '../../../../helpers/fakes.dart';

void main() {
  group('fromDomain', () {
    test('guarda las fechas siempre en UTC', () {
      final banner = buildPromoBanner().copyWith(
        startsAt: DateTime(2026, 6, 1, 12),
        endsAt: DateTime(2026, 6, 30, 12),
      );

      final model = PromoBannerModelX.fromDomain(banner);

      expect(model.startsAt!.isUtc, isTrue);
      expect(model.endsAt!.isUtc, isTrue);
    });

    test('sin fechas las deja vacías', () {
      final model = PromoBannerModelX.fromDomain(buildPromoBanner());

      expect(model.startsAt, isNull);
      expect(model.endsAt, isNull);
    });

    test('sin días de la semana, o con los siete, guarda null', () {
      for (final days in [<int>[], [1, 2, 3, 4, 5, 6, 7]]) {
        final model = PromoBannerModelX.fromDomain(
          buildPromoBanner().copyWith(weekdays: days),
        );

        expect(model.weekdays, isNull, reason: '$days');
      }
    });

    test('ordena los días, quita repetidos y descarta los inválidos', () {
      final model = PromoBannerModelX.fromDomain(
        buildPromoBanner().copyWith(weekdays: [5, 1, 5, 9, 0]),
      );

      expect(model.weekdays, [1, 5]);
    });
  });

  group('toDomain', () {
    test('los días vacíos en la base de datos son una lista vacía', () {
      final banner = PromoBannerModelX.fromDomain(buildPromoBanner()).toDomain();

      expect(banner.weekdays, isEmpty);
    });

    test('conserva los días de la semana', () {
      final banner = PromoBannerModelX.fromDomain(
        buildPromoBanner().copyWith(weekdays: [1, 5]),
      ).toDomain();

      expect(banner.weekdays, [1, 5]);
    });
  });

  test('lee y escribe las columnas de la base de datos', () {
    final json = PromoBannerModelX.fromDomain(buildPromoBanner()).toJson();

    expect(json['start_color'], '#0C700F');
    expect(json['end_color'], '#16A34A');
    expect(json['display_order'], 1);
    expect(json['is_active'], isTrue);
    expect(PromoBannerModel.fromJson(json).toDomain(), buildPromoBanner());
  });
}