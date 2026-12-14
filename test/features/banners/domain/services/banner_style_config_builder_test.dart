import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/entities/banner_template_settings.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/enums/banner_format.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/enums/banner_image_position.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/enums/banner_template.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/services/banner_style_config_builder.dart';

void main() {
  BannerImagePosition positionOf(BannerTemplate template) {
    final config = BannerStyleConfigBuilder.build(
      settings: BannerTemplateSettings(template: template),
      backgroundStartHex: '#AA0000',
      backgroundEndHex: '#00AA00',
    );
    return config.formats[BannerFormat.carouselCard]!.image!.position;
  }

  test('la plantilla imageLeft pone la imagen a la izquierda', () {
    expect(positionOf(BannerTemplate.imageLeft), BannerImagePosition.left);
  });

  test('la plantilla imageRight pone la imagen a la derecha', () {
    expect(positionOf(BannerTemplate.imageRight), BannerImagePosition.right);
  });

  test('el color del texto se aplica al título, al descuento y al subtítulo', () {
    final config = BannerStyleConfigBuilder.build(
      settings: const BannerTemplateSettings(textColor: '#112233'),
      backgroundStartHex: '#AA0000',
      backgroundEndHex: '#00AA00',
    );

    final typography = config.formats[BannerFormat.carouselCard]!.typography;

    expect(typography.title!.color, '#112233');
    expect(typography.discount!.color, '#112233');
    expect(typography.subtitle!.color, '#112233');
  });
}