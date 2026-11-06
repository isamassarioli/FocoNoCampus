# Projeto 1 — Foco no Campus

Desenvolver em Flutter/Dart, para Android, um organizador de estudos por disciplina. Usar o projeto que a usuária fornecer (pasta com pubspec.yaml). Este é o briefing para iniciar o desenvolvimento.

## Escopo combinado
- Cadastrar atividades com título, disciplina e prazo.
- Exibir as atividades pendentes e concluídas e permitir marcar uma atividade como concluída.
- Sinalizar como atrasada uma atividade pendente cujo prazo já passou. Ao concluir, ela sai das pendentes e deixa de aparecer como atrasada.
- Organizar em MVC. O Model representa a atividade e calcula o atraso, a View exibe o formulário e as listas, e o Controller coordena o cadastro e a conclusão.
- Sugestão para a implementação: salvar os dados no aparelho para que as atividades continuem disponíveis depois de fechar o app.

## Demonstração e entrega
Cadastrar uma atividade com prazo vencido, mostrar o aviso de atraso, concluir a atividade e conferir sua mudança de lista. Testar também uma atividade com prazo de hoje, que deve continuar pendente sem atraso.

Mostrar o primeiro aplicativo funcionando na aula de 15/12/2026. Compactar a pasta do código-fonte e enviar na tarefa do primeiro aplicativo até 22h do mesmo dia (horário escrito pelo professor, embora o AVA mostre vencimento às 23h59). A postagem valida a nota da demonstração.
Tarefa: https://ava3.cefor.ifes.edu.br/mod/assign/view.php?id=1135747

Foco no Campus e MVC são escolhas de projeto. O enunciado consultado confirma a demonstração e o envio do código, mas não especifica tema nem arquitetura. Conferir eventuais orientações adicionais dadas em aula.

## Regras confirmadas com a usuária
- Usar matrícula de demonstração 20260001 com seis disciplinas previamente cadastradas e vinculadas a ela, sem login ou integração acadêmica nesta versão.
- A disciplina da atividade deve ser selecionada entre as disciplinas vinculadas à matrícula.
- Não permitir edição ou exclusão de disciplinas e atividades.
- Após cadastrar uma atividade, a única alteração permitida é marcá-la como concluída. Não permitir reabertura.
- Atividades concluídas continuam disponíveis na lista de concluídas.
- Persistir atividades localmente e exigir título, disciplina e prazo no cadastro.
