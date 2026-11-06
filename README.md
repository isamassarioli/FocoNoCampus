# Foco no Campus

Aplicativo Flutter/Dart para Android, organizado em MVC. Permite cadastrar atividades por disciplina e marcar sua conclusão, com armazenamento local no aparelho.

## Regras

- Matrícula de demonstração **20260001**, sem autenticação ou integração acadêmica.
- Seis disciplinas prontas e vinculadas à matrícula: Algoritmos e Programação, Desenvolvimento Mobile, Banco de Dados, Engenharia de Software, Redes de Computadores e Matemática Discreta.
- Título, disciplina e prazo obrigatórios. Só é possível selecionar disciplinas da matrícula.
- Após cadastrar, a única alteração permitida é concluir a atividade. Não há edição, exclusão ou reabertura, nem manutenção de disciplinas na interface.
- Uma pendência fica atrasada no dia seguinte ao prazo. Prazo de hoje não está atrasado. Concluídas nunca aparecem atrasadas.
- Pendentes ordenadas por prazo; concluídas pela conclusão mais recente. Filtro por disciplina nas duas listas.
- Dados separados por matrícula e salvos localmente usando `shared_preferences`. Não existe sincronização remota; limpar os dados ou desinstalar pode remover os registros.
- Se ocorrer falha de leitura, a tela permite tentar novamente e bloqueia novos cadastros para evitar sobrescrever dados. Falhas de gravação preservam o estado anterior.

## Executar

Requer Flutter com Dart 3.13 ou superior e ambiente Android configurado.

```sh
flutter pub get
flutter run
```

## Validar e gerar APK

```sh
flutter analyze
flutter test
flutter build apk --debug
```

O APK fica em `build/app/outputs/flutter-apk/app-debug.apk`. O APK de debug é adequado para demonstração, sem assinatura de publicação na loja.

## Estrutura MVC

- `lib/models/`: matrícula, disciplinas e atividade imutável; regra de atraso e conclusão.
- `lib/controllers/`: cadastro, conclusão, validação de vínculo e coordenação da persistência.
- `lib/views/`: página inicial, listas, formulário e confirmação de conclusão.
- `lib/services/`: leitura e gravação local por matrícula.
- `test/`: regras de prazo, persistência, falhas e fluxo de conclusão na interface.

## Demonstração em aula

1. Cadastrar uma atividade com prazo de ontem e conferir o status **Atrasada**.
2. Cadastrar outra com prazo de hoje e conferir **Para hoje**, sem atraso.
3. Concluir a primeira atividade e confirmar a ação. Ela sai de Pendentes e aparece em Concluídas, sem atraso e sem ações de alteração.
4. Fechar e abrir o app para conferir a persistência das duas atividades.
5. Conferir as seis disciplinas e o filtro por disciplina.

Apresentação em **15/12/2026**. Enviar a pasta do código-fonte compactada até **22h do mesmo dia**, conforme briefing. Para compactar, incluir código, testes, `android/`, `pubspec.yaml`, `pubspec.lock` e documentação; omitir `build/`, `.dart_tool/` e `android/local.properties` (caminho específico do computador).
