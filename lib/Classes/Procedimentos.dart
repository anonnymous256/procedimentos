import 'package:cloud_firestore/cloud_firestore.dart';

// Modelo para representar um passo com mídia
class PassoItem {
  final String descricao;
  final String? midia;
  final String? tipoMidia; // 'imagem' ou 'video'

  PassoItem({
    required this.descricao,
    this.midia,
    this.tipoMidia,
  });

  // Converter para Map para salvar no Firestore
  Map<String, dynamic> toMap() {
    return {
      'descricao': descricao,
      'midia': midia,
      'tipoMidia': tipoMidia,
    };
  }

  // Criar a partir de um Map do Firestore
  factory PassoItem.fromMap(Map<String, dynamic> map) {
    return PassoItem(
      descricao: map['descricao'] ?? '',
      midia: map['midia'],
      tipoMidia: map['tipoMidia'],
    );
  }
}

// Modelo de dados para o procedimento
class Procedimento {
  final String id;
  final String nome;
  final String descricao;
  final List<String> passos;
  final List<PassoItem>? passosDetalhados;
  final String provedor;
  final String setor;
  final DateTime dataCriacao;
  final DateTime dataAtualizacao;

  Procedimento({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.passos,
    this.passosDetalhados,
    required this.provedor,
    required this.setor,
    required this.dataCriacao,
    required this.dataAtualizacao,
  });

  // Converter para Map para salvar no Firestore
  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'descricao': descricao,
      'passos': passos,
      'passosDetalhados': passosDetalhados?.map((p) => p.toMap()).toList(),
      'provedor': provedor,
      'setor': setor,
      'dataCriacao': dataCriacao,
      'dataAtualizacao': dataAtualizacao,
    };
  }

  // Criar objeto a partir de um documento do Firestore
  factory Procedimento.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Processar passosDetalhados se existirem
    List<PassoItem>? passosDetalhados;
    if (data['passosDetalhados'] != null) {
      passosDetalhados = List<PassoItem>.from(
        (data['passosDetalhados'] as List).map(
          (item) => PassoItem.fromMap(item as Map<String, dynamic>),
        ),
      );
    }
    
    return Procedimento(
      id: doc.id,
      nome: data['nome'] ?? '',
      descricao: data['descricao'] ?? '',
      passos: List<String>.from(data['passos'] ?? []),
      passosDetalhados: passosDetalhados,
      provedor: data['provedor'] ?? '',
      setor: data['setor'] ?? 'Suporte', // Valor padrão para documentos antigos
      dataCriacao: (data['dataCriacao'] as Timestamp).toDate(),
      dataAtualizacao: (data['dataAtualizacao'] as Timestamp).toDate(),
    );
  }
}

// Serviço para gerenciar procedimentos no Firestore
class ProcedimentosService {
  final CollectionReference procedimentosCollection = 
      FirebaseFirestore.instance.collection('procedimentos');

  // Obter lista de procedimentos
  Stream<List<Procedimento>> getProcedimentos() {
    return procedimentosCollection
        .orderBy('dataAtualizacao', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Procedimento.fromFirestore(doc);
      }).toList();
    });
  }

  // Adicionar um novo procedimento
  Future<void> adicionarProcedimento(Procedimento procedimento) {
    return procedimentosCollection.add(procedimento.toMap());
  }

  // Atualizar um procedimento existente
  Future<void> atualizarProcedimento(Procedimento procedimento) {
    return procedimentosCollection.doc(procedimento.id).update(procedimento.toMap());
  }

  // Excluir um procedimento
  Future<void> excluirProcedimento(String id) {
    return procedimentosCollection.doc(id).delete();
  }
}