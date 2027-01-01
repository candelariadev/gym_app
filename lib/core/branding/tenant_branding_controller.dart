import 'package:flutter/material.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';

class TenantBranding {
  const TenantBranding({
    required this.brandName,
    required this.palette,
    required this.assets,
  });

  final String brandName;
  final TenantBrandPalette palette;
  final TenantBrandAssets assets;

  static const defaults = TenantBranding(
    brandName: 'Gymzas',
    palette: TenantBrandPalette(
      primary: '#456216',
      secondary: '#346345',
      accent: '#C9F73A',
      background: '#F5F7F0',
      surface: '#FFFFFF',
      textPrimary: '#152118',
      textSecondary: '#4C6151',
      border: '#D5DFD3',
    ),
    assets: TenantBrandAssets(),
  );

  factory TenantBranding.fromJson(Map<String, dynamic> json) {
    final name = (json['brandName'] as String?)?.trim();
    final normalizedName = name?.toLowerCase();
    return TenantBranding(
      brandName:
          normalizedName == '' ||
              normalizedName == 'gymsas' ||
              normalizedName == 'gym_app'
          ? defaults.brandName
          : name ?? defaults.brandName,
      palette: TenantBrandPalette.fromJson(
        json['palette'] as Map<String, dynamic>? ?? const {},
      ),
      assets: TenantBrandAssets.fromJson(
        json['assets'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }

  AppColors toAppColors() => AppColors(
    primary: palette.color(palette.primary, AppColors.defaultPalette.primary),
    secondary: palette.color(
      palette.secondary,
      AppColors.defaultPalette.secondary,
    ),
    background: palette.color(
      palette.background,
      AppColors.defaultPalette.background,
    ),
    surface: palette.color(palette.surface, AppColors.defaultPalette.surface),
    textPrimary: palette.color(
      palette.textPrimary,
      AppColors.defaultPalette.textPrimary,
    ),
    textSecondary: palette.color(
      palette.textSecondary,
      AppColors.defaultPalette.textSecondary,
    ),
    border: palette.color(palette.border, AppColors.defaultPalette.border),
    error: AppColors.defaultPalette.error,
    success: palette.color(palette.secondary, AppColors.defaultPalette.success),
  );
}

/// Makes the resolved tenant identity available to every authenticated route.
/// Pages use the Gymzas identity while tenant branding loads.
class TenantBrandingScope extends InheritedWidget {
  const TenantBrandingScope({
    super.key,
    required this.branding,
    required super.child,
  });

  final TenantBranding branding;

  static TenantBranding of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<TenantBrandingScope>()
          ?.branding ??
      TenantBranding.defaults;

  @override
  bool updateShouldNotify(TenantBrandingScope oldWidget) =>
      !identical(branding, oldWidget.branding);
}

class TenantBrandPalette {
  const TenantBrandPalette({
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
  });

  final String primary,
      secondary,
      accent,
      background,
      surface,
      textPrimary,
      textSecondary,
      border;

  factory TenantBrandPalette.fromJson(Map<String, dynamic> json) {
    const fallback = TenantBranding.defaults;
    String read(String key, String value) => json[key] as String? ?? value;
    return TenantBrandPalette(
      primary: read('primary', fallback.palette.primary),
      secondary: read('secondary', fallback.palette.secondary),
      accent: read('accent', fallback.palette.accent),
      background: read('background', fallback.palette.background),
      surface: read('surface', fallback.palette.surface),
      textPrimary: read('textPrimary', fallback.palette.textPrimary),
      textSecondary: read('textSecondary', fallback.palette.textSecondary),
      border: read('border', fallback.palette.border),
    );
  }

  Color color(String source, Color fallback) {
    final match = RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(source);
    return match
        ? Color(int.parse('FF${source.substring(1)}', radix: 16))
        : fallback;
  }
}

class TenantBrandAssets {
  const TenantBrandAssets({
    this.logoUrl,
    this.faviconUrl,
    this.loginBackgroundUrl,
    this.dashboardHeroUrl,
  });
  final String? logoUrl, faviconUrl, loginBackgroundUrl, dashboardHeroUrl;

  static final _site = Uri.https('gymzas.com');

  /// The panel accepts `/assets/` paths, which are published on the website.
  static String? _resolve(Object? value) {
    final url = (value as String?)?.trim();
    if (url == null || url.isEmpty) return null;
    return url.startsWith('/assets/') ? _site.resolve(url).toString() : url;
  }

  factory TenantBrandAssets.fromJson(Map<String, dynamic> json) =>
      TenantBrandAssets(
        logoUrl: _resolve(json['logoUrl']),
        faviconUrl: _resolve(json['faviconUrl']),
        loginBackgroundUrl: _resolve(json['loginBackgroundUrl']),
        dashboardHeroUrl: _resolve(json['dashboardHeroUrl']),
      );
}

class TenantBrandingController extends ChangeNotifier {
  TenantBrandingController({
    required GraphQlClient client,
    required this.session,
  }) : _client = client;
  final GraphQlClient _client;
  final ({String ownerId, String accessToken})? Function() session;
  TenantBranding _branding = TenantBranding.defaults;
  String? _loadedOwner;
  bool _disposed = false;

  TenantBranding get branding => _branding;

  Future<void> accountChanged() async {
    final current = session();
    if (current == null) {
      _loadedOwner = null;
      _set(TenantBranding.defaults);
      return;
    }
    if (_loadedOwner == current.ownerId) return;
    _loadedOwner = current.ownerId;
    _set(TenantBranding.defaults);
    try {
      final data = await _client.execute(
        document: r'''query TenantBranding {
          tenantBranding {
            brandName
            palette { primary secondary accent background surface textPrimary textSecondary border }
            assets { logoUrl faviconUrl loginBackgroundUrl dashboardHeroUrl }
          }
        }''',
        accessToken: current.accessToken,
      );
      if (_loadedOwner != current.ownerId) return;
      final value = data['tenantBranding'];
      if (value is Map<String, dynamic>) _set(TenantBranding.fromJson(value));
    } on Object {
      if (_loadedOwner == current.ownerId) _set(TenantBranding.defaults);
    }
  }

  void _set(TenantBranding value) {
    _branding = value;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _client.close();
    super.dispose();
  }
}
