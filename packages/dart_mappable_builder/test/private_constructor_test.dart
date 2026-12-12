import 'package:build_test/build_test.dart';
import 'package:test/test.dart';

import 'utils/test_mappable.dart';

void main() {
  test(
    'uses the annotated private constructor for decoding and copyWith',
    () async {
      await testMappable(
        singleModel('''
        @MappableClass()
        class Model with ModelMappable {
          final int? value;

          Model() : value = null;

          @MappableConstructor()
          Model._(this.value);
        }
      '''),
        outputs: {
          'model': decodedMatches(
            allOf(
              contains('return Model._('),
              matches(RegExp(r'=>\s+Model\._\(')),
            ),
          ),
        },
      );
    },
  );

  test('ignores a private constructor without an annotation', () async {
    await testMappable(
      singleModel('''
        @MappableClass()
        class Model with ModelMappable {
          Model._();
          Model();
        }
      '''),
      outputs: {'model': decodedMatches(contains('return Model();'))},
    );
  });

  test(
    'an alias cannot call a private constructor in another library',
    () async {
      await testMappable(
        {
          'external': '''
          import 'package:dart_mappable/dart_mappable.dart';

          class External {
            @MappableConstructor()
            External._();
            External();
          }
        ''',
          'model': '''
          import 'package:dart_mappable/dart_mappable.dart';
          import 'external.dart';

          part 'model.mapper.dart';

          @MappableClass()
          typedef Model = External;
        ''',
        },
        outputs: {'model': decodedMatches(contains('return External();'))},
      );
    },
  );
}
