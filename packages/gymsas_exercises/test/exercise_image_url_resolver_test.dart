import 'package:gymsas_exercises/gymsas_exercises.dart';
import 'package:test/test.dart';

void main() {
  const resolver = ExerciseImageUrlResolver(baseUrl: 'https://cdn.example/v1');

  test('resuelve rutas del catálogo manteniendo orden y mayúsculas', () {
    expect(
      resolver.resolveAll([
        ' /3_4_Sit-Up/1.JPG ',
        '3_4_Sit-Up/0.jpg',
        '/3_4_Sit-Up/1.webp',
        'https://example.org/image.png',
      ]),
      [
        'https://cdn.example/v1/3_4_Sit-Up/1.webp',
        'https://cdn.example/v1/3_4_Sit-Up/0.webp',
        'https://example.org/image.png',
      ],
    );
  });

  test('ignora recursos vacíos o rutas fuera del catálogo', () {
    expect(
      resolver.resolveAll([
        '',
        '../Air_Bike/0.jpg',
        '//cdn.example/Air_Bike/0.jpg',
        'Air_Bike/0.jpg?token=x',
        'data:image/png;base64,R0lG',
      ]),
      isEmpty,
    );
  });
}
