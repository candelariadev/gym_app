import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/branding/tenant_branding_controller.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';

void main() {
  test('displays Gymzas for legacy labels and keeps tenant-specific names', () {
    for (final name in ['GymSAS', 'gym_app', null]) {
      final branding = TenantBranding.fromJson({'brandName': name});
      expect(branding.brandName, 'Gymzas');
    }
    expect(
      TenantBranding.fromJson({'brandName': 'Level Up'}).brandName,
      'Level Up',
    );
  });

  test('resolves panel asset paths and keeps absolute logo URLs', () {
    String? logo(String? url) => TenantBranding.fromJson({
      'brandName': 'Level Up',
      'assets': {'logoUrl': url},
    }).assets.logoUrl;

    expect(
      logo('/assets/tenants/levelup/logo.png'),
      'https://gymzas.com/assets/tenants/levelup/logo.png',
    );
    expect(
      logo('https://cdn.example/logo.png'),
      'https://cdn.example/logo.png',
    );
    expect(logo(' '), isNull);
    expect(logo(null), isNull);
  });

  test(
    'applies branding only to the current tenant and resets on logout',
    () async {
      final client = _FakeGraphQlClient();
      ({String ownerId, String accessToken})? session = (
        ownerId: 'tenant-a',
        accessToken: 'token-a',
      );
      final controller = TenantBrandingController(
        client: client,
        session: () => session,
      );

      await controller.accountChanged();
      expect(controller.branding.brandName, 'Arena Norte');
      expect(
        controller.branding.assets.logoUrl,
        'https://cdn.example/logo.png',
      );

      session = null;
      await controller.accountChanged();
      expect(controller.branding, same(TenantBranding.defaults));
      controller.dispose();
    },
  );
}

class _FakeGraphQlClient implements GraphQlClient {
  @override
  Future<Map<String, dynamic>> execute({
    required String document,
    Map<String, dynamic> variables = const {},
    String? accessToken,
  }) async => {
    'tenantBranding': {
      'brandName': 'Arena Norte',
      'palette': {
        'primary': '#112233',
        'secondary': '#223344',
        'accent': '#334455',
        'background': '#F1F2F3',
        'surface': '#FFFFFF',
        'textPrimary': '#101010',
        'textSecondary': '#505050',
        'border': '#CCCCCC',
      },
      'assets': {'logoUrl': 'https://cdn.example/logo.png'},
    },
  };

  @override
  void close() {}
}
