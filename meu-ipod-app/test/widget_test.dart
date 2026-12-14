// Teste mínimo do projeto.
//
// O app inteiro depende de plugins nativos (media_kit,
// path_provider), então não dá para "pumpar" ele num
// teste de widget sem o dispositivo. Este teste só
// garante que a suíte compila e roda.

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('suíte de testes está funcional', () {
    expect(1 + 1, 2);
  });
}
