import 'package:flutter/material.dart';
import 'Classes/Cores.dart';
import 'Classes/MensagemPronta.dart';

class MensagemFormPage extends StatefulWidget {
  final MensagemPronta? mensagem;
  final String? categoria;
  final Future<bool> Function(MensagemPronta) onSave;

  const MensagemFormPage({
    Key? key,
    this.mensagem,
    this.categoria,
    required this.onSave,
  }) : super(key: key);

  @override
  State<MensagemFormPage> createState() => _MensagemFormPageState();
}

class _MensagemFormPageState extends State<MensagemFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _conteudoController = TextEditingController();
  String _categoriaAtual = 'Suporte';
  bool _isLoading = false;
  bool _isEditando = false;

  final List<String> _categorias = ['Suporte', 'Financeiro','Aplicativo','Planos','Procedimentos','Outros'];

  @override
  void initState() {
    super.initState();
    _isEditando = widget.mensagem != null;

    if (_isEditando) {
      _tituloController.text = widget.mensagem!.titulo;
      _conteudoController.text = widget.mensagem!.conteudo;
      _categoriaAtual = widget.mensagem!.categoria;
    } else if (widget.categoria != null) {
      _categoriaAtual = widget.categoria!;
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _conteudoController.dispose();
    super.dispose();
  }

  Future<void> _salvarMensagem() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        MensagemPronta mensagem;

        if (_isEditando) {
          mensagem = widget.mensagem!.copyWith(
            titulo: _tituloController.text,
            conteudo: _conteudoController.text,
            categoria: _categoriaAtual,
          );
        } else {
          mensagem = MensagemPronta.novo(
            titulo: _tituloController.text,
            conteudo: _conteudoController.text,
            categoria: _categoriaAtual,
          );
        }

        bool sucesso = await widget.onSave(mensagem);

        if (sucesso && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_isEditando
                  ? 'Mensagem atualizada com sucesso!'
                  : 'Mensagem adicionada com sucesso!'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditando ? 'Editar Mensagem' : 'Nova Mensagem'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : _salvarMensagem,
            tooltip: 'Salvar mensagem',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Seção de informações básicas
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Informações da Mensagem',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 32),
                            
                            // Campo de título
                            TextFormField(
                              controller: _tituloController,
                              decoration: const InputDecoration(
                                labelText: 'Título da Mensagem',
                                hintText: 'Ex: Resposta para problema de conexão',
                                prefixIcon: Icon(Icons.title),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Por favor, informe um título';
                                }
                                return null;
                              },
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 16),
                            
                            // Seleção de categoria
                            DropdownButtonFormField<String>(
                              value: _categoriaAtual,
                              decoration: const InputDecoration(
                                labelText: 'Categoria',
                                prefixIcon: Icon(Icons.category),
                              ),
                              items: _categorias.map((categoria) {
                                IconData icone;
                                Color cor;
                                
                                switch (categoria) {
                                  case 'Suporte':
                                    icone = Icons.headset_mic;
                                    cor = Colors.purple;
                                    break;
                                  case 'Financeiro':
                                    icone = Icons.attach_money;
                                    cor = Colors.green;
                                    break;
                                  case 'Aplicativo':
                                    icone = Icons.headset_mic;
                                    cor = Colors.yellow;
                                    break;
                                  case '`Procedimentos':
                                    icone = Icons.propane;
                                    cor = Colors.yellow;
                                    break;
                                  case 'Outros':
                                    icone = Icons.outbond;
                                    cor = Colors.red;
                                    break;
                                  default:
                                    icone = Icons.category;
                                    cor = AppColors.cinza;
                                }
                                
                                return DropdownMenuItem<String>(
                                  value: categoria,
                                  child: Row(
                                    children: [
                                      Icon(icone, color: cor, size: 20),
                                      const SizedBox(width: 8),
                                      Text(categoria),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _categoriaAtual = value;
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Seção de conteúdo
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.message,
                                  color: colorScheme.secondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Conteúdo da Mensagem',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.secondary,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 32),
                            
                            // Campo de conteúdo
                            TextFormField(
                              controller: _conteudoController,
                              decoration: const InputDecoration(
                                labelText: 'Conteúdo',
                                hintText: 'Digite aqui o texto da mensagem...',
                                alignLabelWithHint: true,
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Por favor, informe o conteúdo da mensagem';
                                }
                                return null;
                              },
                              maxLines: 10,
                              textInputAction: TextInputAction.newline,
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Botões de ação
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _salvarMensagem,
                            icon: const Icon(Icons.save),
                            label: Text(_isEditando ? 'Atualizar Mensagem' : 'Salvar Mensagem'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.cancel),
                          label: const Text('Cancelar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}