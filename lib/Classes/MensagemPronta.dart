import 'package:cloud_firestore/cloud_firestore.dart';

class MensagemPronta {
  String id;
  String titulo;
  String conteudo;
  String categoria;
  DateTime dataCriacao;
  DateTime dataAtualizacao;

  MensagemPronta({
    required this.id,
    required this.titulo,
    required this.conteudo,
    required this.categoria,
    required this.dataCriacao,
    required this.dataAtualizacao,
  });

  // Construtor para criar uma nova mensagem
  MensagemPronta.novo({
    required this.titulo,
    required this.conteudo,
    required this.categoria,
  })  : id = '',
        dataCriacao = DateTime.now(),
        dataAtualizacao = DateTime.now();

  // Converter de Firestore para objeto
  factory MensagemPronta.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return MensagemPronta(
      id: doc.id,
      titulo: data['titulo'] ?? '',
      conteudo: data['conteudo'] ?? '',
      categoria: data['categoria'] ?? 'Planos',
      dataCriacao: (data['dataCriacao'] as Timestamp).toDate(),
      dataAtualizacao: (data['dataAtualizacao'] as Timestamp).toDate(),
    );
  }

  // Converter para Map para salvar no Firestore
  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'conteudo': conteudo,
      'categoria': categoria,
      'dataCriacao': dataCriacao,
      'dataAtualizacao': DateTime.now(),
    };
  }

  // Clonar com alterações
  MensagemPronta copyWith({
    String? titulo,
    String? conteudo,
    String? categoria,
  }) {
    return MensagemPronta(
      id: this.id,
      titulo: titulo ?? this.titulo,
      conteudo: conteudo ?? this.conteudo,
      categoria: categoria ?? this.categoria,
      dataCriacao: this.dataCriacao,
      dataAtualizacao: DateTime.now(),
    );
  }
}

class MensagensService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'mensagens_prontas';

  // Obter todas as mensagens
  Stream<List<MensagemPronta>> getMensagens() {
    return _firestore
        .collection(_collection)
        .orderBy('dataAtualizacao', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MensagemPronta.fromFirestore(doc))
            .toList());
  }

  // Obter mensagens por categoria
  Stream<List<MensagemPronta>> getMensagensPorCategoria(String categoria) {
    return _firestore
        .collection(_collection)
        .where('categoria', isEqualTo: categoria)
        .orderBy('dataAtualizacao', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MensagemPronta.fromFirestore(doc))
            .toList());
  }

  // Adicionar nova mensagem
  Future<String> adicionarMensagem(MensagemPronta mensagem) async {
    DocumentReference docRef = await _firestore
        .collection(_collection)
        .add(mensagem.toMap());
    return docRef.id;
  }

  // Atualizar mensagem existente
  Future<void> atualizarMensagem(MensagemPronta mensagem) async {
    await _firestore
        .collection(_collection)
        .doc(mensagem.id)
        .update(mensagem.toMap());
  }

  // Excluir mensagem
  Future<void> excluirMensagem(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
}