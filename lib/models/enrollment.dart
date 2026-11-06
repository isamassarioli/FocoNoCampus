class Subject {
  const Subject(this.id, this.name, this.code);

  final String id;
  final String name;
  final String code;
}

class Enrollment {
  const Enrollment({required this.number, required this.subjects});

  final String number;
  final List<Subject> subjects;

  static const demo = Enrollment(
    number: '20260001',
    subjects: [
      Subject('algoritmos', 'Algoritmos e Programação', 'ALG'),
      Subject('mobile', 'Desenvolvimento Mobile', 'MOB'),
      Subject('banco', 'Banco de Dados', 'BDD'),
      Subject('engenharia', 'Engenharia de Software', 'ENG'),
      Subject('redes', 'Redes de Computadores', 'RED'),
      Subject('matematica', 'Matemática Discreta', 'MAT'),
    ],
  );
}
