import 'package:gymsas_api_client/gymsas_api_client.dart';

enum TrainingTourScreen { editor, routine }

typedef TrainingTourStep = ({String anchor, String title, String body});
typedef LoadTrainingTour =
    Future<List<TrainingTourStep>> Function(
      TrainingTourScreen screen,
      String language,
    );

class TrainingTourCatalog {
  const TrainingTourCatalog(this._client, this._token);
  final GraphQlClient _client;
  final String? Function() _token;

  Future<List<TrainingTourStep>> load(
    TrainingTourScreen screen,
    String language,
  ) async {
    final data = await _client.execute(
      document:
          r'query Tour($screen:TrainingTourScreen!,$language:TrainingTourLanguage!){trainingTour(screen:$screen,language:$language){anchor title body}}',
      variables: {
        'screen': screen.name.toUpperCase(),
        'language': language == 'en' ? 'EN' : 'ES',
      },
      accessToken: _token(),
    );
    return [
      for (final row in data['trainingTour'] as List)
        (
          anchor: row['anchor'] as String,
          title: row['title'] as String,
          body: row['body'] as String,
        ),
    ];
  }
}
