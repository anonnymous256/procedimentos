import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as path;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'Classes/Cores.dart';
import 'Classes/Procedimentos.dart';
import 'dart:html' as html;
import 'widgets/Videos.dart';
import 'package:flutter/services.dart';

class ProcedimentoFormPage extends StatefulWidget {
  final Procedimento? procedimento;
  final Function(Procedimento) onSave;

  const ProcedimentoFormPage({
    super.key,
    this.procedimento,
    required this.onSave,
  });

  @override
  State<ProcedimentoFormPage> createState() => _ProcedimentoFormPageState();
}

class _ProcedimentoFormPageState extends State<ProcedimentoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _descricaoController = TextEditingController();
  final TextEditingController _passoController = TextEditingController();

  // Nova estrutura para armazenar passos com mídia
  final List<PassoItem> _passos = [];

  String _provedor = 'Bora Fibra'; // Valor padrão
  String _setor = 'Suporte'; // Valor padrão para setor
  int? _editingIndex;
  bool _isEditing = false;
  bool _isUploading = false;

  // Referência ao cliente Supabase
  late final SupabaseClient supabase;

  @override
  void initState() {
    super.initState();
    // Inicializa o cliente Supabase
    supabase = Supabase.instance.client;

    if (widget.procedimento != null) {
      _isEditing = true;
      _nomeController.text = widget.procedimento!.nome;
      _descricaoController.text = widget.procedimento!.descricao;
      _provedor = widget.procedimento!.provedor;
      _setor = widget.procedimento!.setor;

      // Carregar passos com mídia se existirem
      if (widget.procedimento!.passosDetalhados != null) {
        _passos.addAll(widget.procedimento!.passosDetalhados!);
      } else {
        // Compatibilidade com versão anterior
        for (var texto in widget.procedimento!.passos) {
          _passos.add(PassoItem(descricao: texto));
        }
      }
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    _passoController.dispose();
    super.dispose();
  }

  // Sanitizar nome de arquivo para evitar problemas no upload
  String _sanitizeFileName(String fileName) {
    // Remove caracteres especiais e espaços
    return fileName.replaceAll(RegExp(r'[^\w\s\.\-]'), '').replaceAll(' ', '_');
  }

  // Função para fazer upload de arquivo para o Supabase
  Future<String?> _uploadFile(XFile pickedFile) async {
    setState(() {
      _isUploading = true;
    });

    // Sanitizar o nome do arquivo
    final sanitizedName = _sanitizeFileName(pickedFile.name);
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_$sanitizedName';
    final filePath = 'uploads/$fileName';

    // Lê os bytes de forma compatível com web/mobile
    Uint8List fileBytes = await pickedFile.readAsBytes();

    try {
      await supabase.storage.from('media').uploadBinary(
            filePath,
            fileBytes,
            fileOptions: const FileOptions(upsert: true),
          );

      // Retorna a URL pública do arquivo
      final fileUrl = supabase.storage.from('media').getPublicUrl(filePath);
      return fileUrl;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(child: Text('Erro no upload: $e')),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return null;
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  // Função para selecionar imagem da câmera ou galeria
  Future<void> _selecionarImagem(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? imagem = await picker.pickImage(
      source: source,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );

    if (imagem != null) {
      final url = await _uploadFile(imagem);
      if (url != null && _editingIndex != null) {
        setState(() {
          _passos[_editingIndex!] = PassoItem(
            descricao: _passos[_editingIndex!].descricao,
            midia: url,
            tipoMidia: 'imagem',
          );
        });
      }
    }
  }

  // Função para selecionar vídeo da câmera ou galeria
  Future<void> _selecionarVideo(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? video = await picker.pickVideo(
      source: source,
      maxDuration: const Duration(minutes: 5),
    );

    if (video != null) {
      final url = await _uploadFile(video);
      if (url != null && _editingIndex != null) {
        setState(() {
          _passos[_editingIndex!] = PassoItem(
            descricao: _passos[_editingIndex!].descricao,
            midia: url,
            tipoMidia: 'video',
          );
        });
      }
    }
  }

  // Função para selecionar arquivo (para web) - MODIFICADA
  Future<void> _selecionarArquivo() async {
    if (kIsWeb) {
      // Implementação específica para web usando dart:html
      final html.FileUploadInputElement uploadInput =
          html.FileUploadInputElement();
      uploadInput.accept = 'image/*,video/*';
      uploadInput.click();

      uploadInput.onChange.listen((e) async {
        if (uploadInput.files!.isNotEmpty) {
          final file = uploadInput.files!.first;
          final reader = html.FileReader();

          setState(() {
            _isUploading = true;
          });

          reader.onLoadEnd.listen((e) async {
            if (reader.readyState == html.FileReader.DONE) {
              final Uint8List bytes = reader.result as Uint8List;

              // Criar XFile a partir dos bytes
              final xFile = XFile.fromData(
                bytes,
                name: file.name,
                mimeType: file.type,
              );

              final url = await _uploadFile(xFile);
              if (url != null && _editingIndex != null) {
                final isVideo = file.type.startsWith('video/');

                setState(() {
                  _passos[_editingIndex!] = PassoItem(
                    descricao: _passos[_editingIndex!].descricao,
                    midia: url,
                    tipoMidia: isVideo ? 'video' : 'imagem',
                  );
                });
              }

              setState(() {
                _isUploading = false;
              });
            }
          });

          reader.readAsArrayBuffer(file);
        }
      });
    } else {
      // Implementação original para mobile
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'mp4', 'mov'],
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final bytes = file.bytes;
        final name = file.name;

        if (bytes != null) {
          // Cria um XFile a partir dos bytes
          final xFile = XFile.fromData(
            bytes,
            name: name,
            mimeType: _getMimeType(name),
          );

          final url = await _uploadFile(xFile);
          if (url != null && _editingIndex != null) {
            final extension = path.extension(name).toLowerCase();
            final isVideo =
                ['.mp4', '.mov', '.avi', '.wmv'].contains(extension);

            setState(() {
              _passos[_editingIndex!] = PassoItem(
                descricao: _passos[_editingIndex!].descricao,
                midia: url,
                tipoMidia: isVideo ? 'video' : 'imagem',
              );
            });
          }
        }
      }
    }
  }

  // Determina o tipo MIME com base na extensão do arquivo
  String _getMimeType(String fileName) {
    final extension = path.extension(fileName).toLowerCase();
    switch (extension) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.mp4':
        return 'video/mp4';
      case '.mov':
        return 'video/quicktime';
      default:
        return 'application/octet-stream';
    }
  }

  void _adicionarPasso() {
    if (_passoController.text.trim().isEmpty) return;

    setState(() {
      if (_editingIndex != null) {
        // Preservar mídia se existir
        final midiaAtual = _passos[_editingIndex!].midia;
        final tipoMidiaAtual = _passos[_editingIndex!].tipoMidia;

        _passos[_editingIndex!] = PassoItem(
          descricao: _passoController.text,
          midia: midiaAtual,
          tipoMidia: tipoMidiaAtual,
        );
        _editingIndex = null;
      } else {
        _passos.add(PassoItem(descricao: _passoController.text));
      }
      _passoController.clear();
    });
  }

  void _editarPasso(int index) {
    setState(() {
      _passoController.text = _passos[index].descricao;
      _editingIndex = index;
    });
  }

  void _excluirPasso(int index) {
    setState(() {
      _passos.removeAt(index);
      if (_editingIndex == index) {
        _editingIndex = null;
        _passoController.clear();
      } else if (_editingIndex != null && _editingIndex! > index) {
        _editingIndex = _editingIndex! - 1;
      }
    });
  }

  void _removerMidia(int index) {
    setState(() {
      _passos[index] = PassoItem(
        descricao: _passos[index].descricao,
        midia: null,
        tipoMidia: null,
      );
    });
  }

  void _moverPasso(int oldIndex, int newIndex) {
    setState(() {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = _passos.removeAt(oldIndex);
      _passos.insert(newIndex, item);
    });
  }

  void _mostrarOpcoesMedia() {
    if (_editingIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione um passo para adicionar mídia'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (kIsWeb) {
      // Opções simplificadas para web
      showModalBottomSheet(
        context: context,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.upload_file),
                title: const Text('Selecionar arquivo (imagem ou vídeo)'),
                onTap: () {
                  Navigator.pop(context);
                  _selecionarArquivo();
                },
              ),
            ],
          ),
        ),
      );
    } else {
      // Opções completas para mobile
      showModalBottomSheet(
        context: context,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Tirar foto'),
                onTap: () {
                  Navigator.pop(context);
                  _selecionarImagem(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Escolher da galeria'),
                onTap: () {
                  Navigator.pop(context);
                  _selecionarImagem(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.videocam),
                title: const Text('Gravar vídeo'),
                onTap: () {
                  Navigator.pop(context);
                  _selecionarVideo(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.video_library),
                title: const Text('Escolher vídeo da galeria'),
                onTap: () {
                  Navigator.pop(context);
                  _selecionarVideo(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      );
    }
  }

  void _salvarProcedimento() {
    if (_formKey.currentState!.validate()) {
      if (_passos.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Adicione pelo menos um passo ao procedimento'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final agora = DateTime.now();

      // Extrair apenas as descrições dos passos para manter compatibilidade
      final List<String> passosTexto = _passos.map((p) => p.descricao).toList();

      final procedimento = Procedimento(
        id: _isEditing ? widget.procedimento!.id : DateTime.now().toString(),
        nome: _nomeController.text,
        descricao: _descricaoController.text,
        passos: passosTexto,
        passosDetalhados: _passos,
        provedor: _provedor,
        setor: _setor,
        dataCriacao: _isEditing ? widget.procedimento!.dataCriacao : agora,
        dataAtualizacao: agora,
      );

      widget.onSave(procedimento);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Definir cor baseada no provedor selecionado
    Color provedorColor;
    switch (_provedor) {
      case 'Bora Fibra':
        provedorColor = AppColors.azulPrincipal;
        break;
      case 'Bahia Fibra':
        provedorColor = AppColors.laranjaPrincipal;
        break;
      case 'JS Fibra':
        provedorColor = Colors.green;
        break;
      default:
        provedorColor = AppColors.cinza;
    }

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Editar Procedimento' : 'Novo Procedimento',
          style: TextStyle(color: colorScheme.onPrimary),
        ),
        backgroundColor: provedorColor,
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Seção de informações básicas
                  Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, color: provedorColor),
                            const SizedBox(width: 8),
                            Text(
                              'Informações Básicas',
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: provedorColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Campo Provedor
                        Text(
                          'Provedor',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.business,
                              color: provedorColor,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          value: _provedor,
                          items: ['Bora Fibra', 'Bahia Fibra', 'JS Fibra']
                              .map((provedor) {
                            return DropdownMenuItem(
                              value: provedor,
                              child: Text(provedor),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _provedor = value!;
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // Campo Setor
                        Text(
                          'Setor',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.category,
                              color: provedorColor,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          value: _setor,
                          items: ['Financeiro', 'Suporte'].map((setor) {
                            return DropdownMenuItem(
                              value: setor,
                              child: Text(setor),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _setor = value!;
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // Campo Nome
                        Text(
                          'Nome do Procedimento',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _nomeController,
                          decoration: InputDecoration(
                            hintText: 'Ex: Instalação de ONU',
                            prefixIcon: Icon(
                              Icons.engineering_outlined,
                              color: provedorColor,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Por favor, informe o nome do procedimento';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Campo Descrição
                        Text(
                          'Descrição',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _descricaoController,
                          decoration: InputDecoration(
                            hintText:
                                'Descreva brevemente o objetivo do procedimento',
                            prefixIcon: Icon(
                              Icons.description_outlined,
                              color: provedorColor,
                            ),
                          ),
                          maxLines: 3,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Por favor, informe uma descrição';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),

                  // Seção de passos
                  Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.format_list_numbered,
                              color: AppColors.laranjaPrincipal,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Passos do Procedimento',
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.laranjaPrincipal,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Campo para adicionar passo
                        Text(
                          _editingIndex != null
                              ? 'Editar Passo ${_editingIndex! + 1}'
                              : 'Adicionar Passo',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _passoController,
                                decoration: InputDecoration(
                                  hintText: 'Descreva o passo a ser realizado',
                                  prefixIcon: _editingIndex != null
                                      ? CircleAvatar(
                                          radius: 12,
                                          backgroundColor:
                                              AppColors.laranjaPrincipal,
                                          foregroundColor: AppColors.textoClaro,
                                          child: Text('${_editingIndex! + 1}'),
                                        )
                                      : Icon(
                                          Icons.add_task,
                                          color: AppColors.laranjaPrincipal,
                                        ),
                                ),
                                maxLines: 3,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              children: [
                                ElevatedButton(
                                  onPressed: _adicionarPasso,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.laranjaPrincipal,
                                    foregroundColor: AppColors.textoClaro,
                                    minimumSize: const Size(48, 48),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Icon(
                                    _editingIndex != null
                                        ? Icons.check
                                        : Icons.add,
                                  ),
                                ),
                                if (_editingIndex != null) ...[
                                  const SizedBox(height: 8),
                                  ElevatedButton(
                                    onPressed: _mostrarOpcoesMedia,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.azulSecundario,
                                      foregroundColor: AppColors.textoClaro,
                                      minimumSize: const Size(48, 48),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child:
                                        const Icon(Icons.add_photo_alternate),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),

                        // Prévia da mídia do passo atual
                        if (_editingIndex != null &&
                            _passos[_editingIndex!].midia != null) ...[
                          const SizedBox(height: 16),
                          Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _passos[_editingIndex!].tipoMidia ==
                                                'video'
                                            ? Icons.videocam
                                            : Icons.image,
                                        color: AppColors.azulSecundario,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Mídia do Passo ${_editingIndex! + 1}',
                                        style: textTheme.titleMedium,
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        icon: const Icon(Icons.delete,
                                            color: Colors.red),
                                        onPressed: () =>
                                            _removerMidia(_editingIndex!),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_passos[_editingIndex!].tipoMidia ==
                                    'imagem')
                                  Image.network(
                                    _passos[_editingIndex!].midia!,
                                    height: 200,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    loadingBuilder:
                                        (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return SizedBox(
                                        height: 200,
                                        child: Center(
                                          child: CircularProgressIndicator(
                                            value: loadingProgress
                                                        .expectedTotalBytes !=
                                                    null
                                                ? loadingProgress
                                                        .cumulativeBytesLoaded /
                                                    loadingProgress
                                                        .expectedTotalBytes!
                                                : null,
                                          ),
                                        ),
                                      );
                                    },
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 200,
                                        color: Colors.grey[300],
                                        child: const Center(
                                          child: Icon(
                                            Icons.error,
                                            color: Colors.red,
                                            size: 40,
                                          ),
                                        ),
                                      );
                                    },
                                  )
                                else if (_passos[_editingIndex!].tipoMidia ==
                                    'video')
                                  VideoPreview(
                                      url: _passos[_editingIndex!].midia!),
                              ],
                            ),
                          ),
                        ],

                        // Lista de passos adicionados
                        if (_passos.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          Text(
                            'Passos Adicionados',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color:
                                  colorScheme.surfaceVariant.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ReorderableListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _passos.length,
                              onReorder: _moverPasso,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              itemBuilder: (context, index) {
                                final passo = _passos[index];
                                return Card(
                                  key: Key('passo_$index'),
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  color: _editingIndex == index
                                      ? AppColors.laranjaSecundaria
                                          .withOpacity(0.2)
                                      : colorScheme.surface,
                                  elevation: _editingIndex == index ? 3 : 1,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: _editingIndex == index
                                        ? BorderSide(
                                            color: AppColors.laranjaPrincipal,
                                            width: 2,
                                          )
                                        : BorderSide.none,
                                  ),
                                  child: Column(
                                    children: [
                                      ListTile(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        leading: CircleAvatar(
                                          backgroundColor:
                                              _editingIndex == index
                                                  ? AppColors.laranjaPrincipal
                                                  : AppColors.laranjaPrincipal
                                                      .withOpacity(0.7),
                                          foregroundColor: AppColors.textoClaro,
                                          child: Text('${index + 1}'),
                                        ),
                                        title: Text(
                                          passo.descricao,
                                          style: textTheme.bodyLarge,
                                        ),
                                        subtitle: passo.midia != null
                                            ? Row(
                                                children: [
                                                  Icon(
                                                    passo.tipoMidia == 'video'
                                                        ? Icons.videocam
                                                        : Icons.image,
                                                    size: 16,
                                                    color: AppColors
                                                        .azulSecundario,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    passo.tipoMidia == 'video'
                                                        ? 'Vídeo anexado'
                                                        : 'Imagem anexada',
                                                    style: TextStyle(
                                                      color: AppColors
                                                          .azulSecundario,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : null,
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: Icon(
                                                Icons.edit_outlined,
                                                color:
                                                    AppColors.laranjaPrincipal,
                                              ),
                                              onPressed: () =>
                                                  _editarPasso(index),
                                              tooltip: 'Editar passo',
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: Colors.red,
                                              ),
                                              onPressed: () =>
                                                  _excluirPasso(index),
                                              tooltip: 'Excluir passo',
                                            ),
                                            ReorderableDragStartListener(
                                              index: index,
                                              child: Icon(
                                                Icons.drag_handle,
                                                color: colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Prévia da mídia (se existir)
                                      // Substitua a parte que mostra o vídeo na lista de passos com:

                                      // Substitua a parte que mostra o vídeo na lista de passos com:

                                      if (passo.midia != null)
  Container(
    height: 120,
    width: double.infinity,
    margin: const EdgeInsets.only(
      left: 16,
      right: 16,
      bottom: 16,
    ),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
        color: AppColors.borda,
        width: 1,
      ),
    ),
    child: passo.tipoMidia == 'imagem'
      ? Image.network(
          passo.midia!,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Icon(Icons.error, color: Colors.red),
            );
          },
        )
      : InkWell(
          onTap: () {
            if (kIsWeb) {
              // Abrir diretamente em uma nova aba
              html.window.open(passo.midia!, '_blank');
            }
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              ColorFiltered(
                colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.5),
                  BlendMode.darken,
                ),
                child: Container(
                  color: Colors.grey[800],
                ),
              ),
              const CircleAvatar(
                backgroundColor: Colors.white70,
                child: Icon(
                  Icons.play_arrow,
                  color: AppColors.azulPrincipal,
                ),
              ),
              if (kIsWeb)
                Positioned(
                  bottom: 5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.open_in_new,
                          color: Colors.white,
                          size: 12,
                        ),
                        SizedBox(width: 2),
                        Text(
                          'Abrir vídeo em nova aba',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
  ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Botão Salvar
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _salvarProcedimento,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: provedorColor,
                        foregroundColor: AppColors.textoClaro,
                      ),
                      icon: const Icon(Icons.save),
                      label: Text(
                        'SALVAR PROCEDIMENTO',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textoClaro,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Overlay de carregamento durante upload
          if (_isUploading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Colors.white,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Enviando arquivo...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
