class ThemeConfig {
  final String code;

  final String primaryColor;
  final String secondaryColor;

  final String logoUrl;

  final String albumCoverUrl;
  final String albumBackgroundUrl;

  final String packAnimation;
  final String stickerAnimation;
  final String pageAnimation;

  const ThemeConfig({
    required this.code,
    required this.primaryColor,
    required this.secondaryColor,
    required this.logoUrl,
    required this.albumCoverUrl,
    required this.albumBackgroundUrl,
    required this.packAnimation,
    required this.stickerAnimation,
    required this.pageAnimation,
  });
}
