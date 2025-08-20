import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'Classes/Cores.dart';
import 'Classes/MensagemPronta.dart';
import 'FormMensagens.dart';

class ListaMensagensPage extends StatefulWidget {
  final bool isAdmin;

  const ListaMensagensPage({
    Key? key,
    this.isAdmin = true,
  }) : super(key: key);

  @override
  State<ListaMensagensPage> createState() => _ListaMensagensPageState();
}

class _ListaMensagensPageState extends State<ListaMensagensPage> with SingleTickerProviderStateMixin {
  final MensagensService _mensagensService = MensagensService();
  late TabController _tabController;
  String _categoriaAtual = 'Todos';
  final List<String> _categorias = ['Todos', 'Suporte', 'Financeiro','Aplicativo', 'Planos','Procedimentos','Outros'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categorias.length, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _categoriaAtual = _categorias[_tabController.index];
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  //mensagem de apresentação
  void _copiarMensagemApresentacao() {
    Clipboard.setData(const ClipboardData(text: " Olá! Como vai? 😄 \nMe chamo Alisson, darei andamento ao seu atendimento.\n Como posso te ajudar?"
 ));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mensagem de apresentação copiada'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
      
    );
  }

  // Função para copiar mensagem de encerramento adaptada ao horário
  void _copiarMensagemEncerramento() {
    final agora = DateTime.now();
    final mensagem = agora.hour >= 18
        ? "Caso precise de algo mais, só entrar em contato que nossa equipe estará sempre à disposição para te ajudar.\nTenha uma excelente noite. 🤝"
        : "Caso precise de algo mais, só entrar em contato que nossa equipe estará sempre à disposição para te ajudar.\nTenha um excelente dia. 🤝";
    
    Clipboard.setData(ClipboardData(text: mensagem));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mensagem de encerramento copiada'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2)
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mensagens Prontas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: MensagensSearchDelegate(_mensagensService, widget.isAdmin),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: _categorias.map((categoria) {
            IconData icone;
            switch (categoria) {
              case 'Suporte':
                icone = Icons.headset_mic;
                break;
              case 'Financeiro':
                icone = Icons.attach_money;
                break;
              case 'Aplicativo':
                icone = Icons.cell_tower_sharp;
                break;
              case 'Planos':
                icone = Icons.play_lesson_sharp;
                break;
              case 'Procedimentos':
                icone = Icons.propane;
                break;
              case 'Outros':
                icone = Icons.category;
                break;
              default:
                icone = Icons.list;
            }

            return Tab(
              text: categoria,
              icon: Icon(icone),
            );
          }).toList(),
        ),
      ),
      body: Column(
        children: [
          // Botões de mensagens rápidas
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mensagens Rápidas',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _copiarMensagemApresentacao,
                        icon: const Icon(Icons.person),
                        label: const Text('Apresentação'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.azulPrincipal,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _copiarMensagemEncerramento,
                        icon: const Icon(Icons.waving_hand),
                        label: const Text('Encerramento'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.laranjaPrincipal,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // TabBarView com as mensagens
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _categorias.map((categoria) {
                return _buildMensagensList(categoria);
              }).toList(),
            ),
          ),
        ],
      ),
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MensagemFormPage(
                      categoria: _categoriaAtual == 'Todos' ? 'Suporte' : _categoriaAtual,
                      onSave: (mensagem) async {
                        await _mensagensService.adicionarMensagem(mensagem);
                        return true;
                      },
                    ),
                  ),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildMensagensList(String categoria) {
    return StreamBuilder<List<MensagemPronta>>(
      stream: categoria == 'Todos'
          ? _mensagensService.getMensagens()
          : _mensagensService.getMensagensPorCategoria(categoria),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          print(snapshot.error);
          return Center(
            child: Text('Erro ao carregar mensagens: ${snapshot.error}'),
          );
            

        }

        final mensagens = snapshot.data ?? [];

        if (mensagens.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.message,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'Nenhuma mensagem encontrada',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  categoria == 'Todos'
                      ? 'Adicione sua primeira mensagem pronta'
                      : 'Adicione uma mensagem na categoria $categoria',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                if (widget.isAdmin)
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MensagemFormPage(
                            categoria: categoria == 'Todos' ? 'Suporte' : categoria,
                            onSave: (mensagem) async {
                              await _mensagensService.adicionarMensagem(mensagem);
                              return true;
                            },
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar Mensagem'),
                  ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: mensagens.length,
          itemBuilder: (context, index) {
            final mensagem = mensagens[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: MensagemCard(
                mensagem: mensagem,
                isAdmin: widget.isAdmin,
                onEdit: widget.isAdmin
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MensagemFormPage(
                              mensagem: mensagem,
                              onSave: (mensagemAtualizada) async {
                                await _mensagensService.atualizarMensagem(mensagemAtualizada);
                                return true;
                              },
                            ),
                          ),
                        );
                      }
                    : null,
                onDelete: widget.isAdmin
                    ? () async {
                        bool confirmar = await showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Confirmar exclusão'),
                            content: Text(
                              'Deseja realmente excluir a mensagem "${mensagem.titulo}"?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('CANCELAR'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text(
                                  'EXCLUIR',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        ) ?? false;

                        if (confirmar) {
                          await _mensagensService.excluirMensagem(mensagem.id);
                        }
                      }
                    : null,
              ),
            );
          },
        );
      },
    );
  }
}

class MensagemCard extends StatelessWidget {
  final MensagemPronta mensagem;
  final bool isAdmin;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const MensagemCard({
    Key? key,
    required this.mensagem,
    required this.isAdmin,
    this.onEdit,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Definir cor e ícone baseados na categoria
    Color categoriaColor;
    IconData categoriaIcon;
    switch (mensagem.categoria) {
      case 'Financeiro':
        categoriaColor = Colors.green;
        categoriaIcon = Icons.attach_money;
        break;
      case 'Suporte':
        categoriaColor = Colors.purple;
        categoriaIcon = Icons.headset_mic;
        break;
      case 'Aplicativo':
        categoriaColor = Colors.yellow;
        categoriaIcon = Icons.cell_tower;
        break;
      case 'Procedimentos':
        categoriaColor = Colors.brown;
        categoriaIcon = Icons.cell_tower;
        break;
      case 'Outros':
        categoriaColor = Colors.red;
        categoriaIcon = Icons.cell_tower;
        break;
      default:
        categoriaColor = AppColors.cinza;
        categoriaIcon = Icons.category;
    }

    return Card(
      elevation: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabeçalho do card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: categoriaColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: categoriaColor,
                  foregroundColor: AppColors.textoClaro,
                  child: Icon(categoriaIcon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mensagem.titulo,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: categoriaColor,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: categoriaColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              categoriaIcon,
                              size: 12,
                              color: categoriaColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              mensagem.categoria,
                              style: TextStyle(
                                fontSize: 12,
                                color: categoriaColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Conteúdo do card
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mensagem.conteudo,
                  style: textTheme.bodyLarge,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Atualizado: ${_formatarData(mensagem.dataAtualizacao)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.copy,
                            color: colorScheme.primary,
                          ),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: mensagem.conteudo));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Mensagem copiada para a área de transferência'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          tooltip: 'Copiar mensagem',
                        ),
                        if (isAdmin && onEdit != null)
                          IconButton(
                            icon: Icon(
                              Icons.edit,
                              color: colorScheme.secondary,
                            ),
                            onPressed: onEdit,
                            tooltip: 'Editar mensagem',
                          ),
                        if (isAdmin && onDelete != null)
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: onDelete,
                            tooltip: 'Excluir mensagem',
                          ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
  }
}

// Delegate para busca de mensagens
class MensagensSearchDelegate extends SearchDelegate<String> {
  final MensagensService _mensagensService;
  final bool _isAdmin;

  MensagensSearchDelegate(this._mensagensService, this._isAdmin);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    if (query.isEmpty) {
      return const Center(
        child: Text('Digite para buscar mensagens'),
      );
    }

    final lowercaseQuery = query.toLowerCase();

    return StreamBuilder<List<MensagemPronta>>(
      stream: _mensagensService.getMensagens(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Erro: ${snapshot.error}'),
          );
        }

        final mensagens = snapshot.data ?? [];
        final resultados = mensagens.where((mensagem) {
          return mensagem.titulo.toLowerCase().contains(lowercaseQuery) ||
              mensagem.conteudo.toLowerCase().contains(lowercaseQuery) ||
              mensagem.categoria.toLowerCase().contains(lowercaseQuery);
        }).toList();

        if (resultados.isEmpty) {
          return const Center(
            child: Text('Nenhuma mensagem encontrada'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: resultados.length,
          itemBuilder: (context, index) {
            final mensagem = resultados[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: MensagemCard(
                mensagem: mensagem,
                isAdmin: _isAdmin,
                onEdit: _isAdmin
                    ? () {
                        close(context, '');
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MensagemFormPage(
                              mensagem: mensagem,
                              onSave: (mensagemAtualizada) async {
                                await _mensagensService.atualizarMensagem(mensagemAtualizada);
                                return true;
                              },
                            ),
                          ),
                        );
                      }
                    : null,
                onDelete: _isAdmin
                    ? () async {
                        bool confirmar = await showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Confirmar exclusão'),
                            content: Text(
                              'Deseja realmente excluir a mensagem "${mensagem.titulo}"?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('CANCELAR'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text(
                                  'EXCLUIR',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        ) ?? false;

                        if (confirmar) {
                          await _mensagensService.excluirMensagem(mensagem.id);
                        }
                      }
                    : null,
              ),
            );
          },
        );
      },
    );
  }
}