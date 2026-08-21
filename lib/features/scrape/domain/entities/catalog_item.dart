import 'package:equatable/equatable.dart';

class CatalogItem extends Equatable {
  const CatalogItem({
    required this.name,
    required this.url,
    required this.imageUrl,
    this.alert = false,
  });

  final String name;
  final String url;
  final String imageUrl;
  final bool alert;

  @override
  List<Object?> get props => [name, url, imageUrl, alert];
}

const catalog = <CatalogItem>[
  CatalogItem(
    name: 'Aurora Wireless Headphones',
    url: 'https://shopalto.xyz/product/aurora-wireless-headphones',
    imageUrl:
        'https://loremflickr.com/800/800/headphones,audio?lock=0011&v=134',
  ),
  CatalogItem(
    name: 'Pulse Smartwatch',
    url: 'https://shopalto.xyz/product/pulse-smartwatch',
    imageUrl:
        'https://loremflickr.com/800/800/smartwatch,watch?lock=0021&v=134',
  ),
  CatalogItem(
    name: 'Clack 75 Mechanical Keyboard',
    url: 'https://shopalto.xyz/product/clack-75-mechanical-keyboard',
    imageUrl:
        'https://loremflickr.com/800/800/mechanical,keyboard?lock=0031&v=134',
  ),
  CatalogItem(
    name: 'Mute Pro Earbuds',
    url: 'https://shopalto.xyz/product/mute-pro-earbuds',
    imageUrl:
        'https://loremflickr.com/800/800/earbuds,wireless?lock=0071&v=134',
    alert: true,
  ),
  CatalogItem(
    name: 'Hub 9 USB-C Dock',
    url: 'https://shopalto.xyz/product/hub-9-usb-c-dock',
    imageUrl: 'https://loremflickr.com/800/800/usb,hub,dock?lock=0061&v=134',
  ),
  CatalogItem(
    name: 'Quiet Fleece Hoodie',
    url: 'https://shopalto.xyz/product/quiet-fleece-hoodie',
    imageUrl:
        'https://loremflickr.com/800/800/hoodie,sweatshirt?lock=0091&v=134',
  ),
];
