import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'Classes/Cores.dart';
import 'Classes/Procedimentos.dart';
import 'FormProcedimentos.dart';
import 'widgets/ImagemTelaCheia.dart';
import 'widgets/VideoPlayerAvancado.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:html' as html;

class DetalhesProcedimentoPage extends StatelessWidget {
  final Procedimento procedimento;
  final bool isAdmin;
  final Function(Procedimento)? onEdit;
  final Function(String)? onDelete;

  const DetalhesProcedimentoPage({
    super.key,
    required this.procedimento,
    required this.isAdmin,
    this.onEdit,
    this.onDelete,
  });

  // Definir cor baseada no provedor
  Color _getProvedorColor() {
    switch (procedimento.provedor) {
      case 'Bora Fibra':
        return AppColors.azulPrincipal;
      case 'Bahia Fibra':
        return AppColors.laranjaPrincipal;
      case 'JS Fibra':
        return Colors.green;
      default:
        return AppColors.cinza;
    }
  }

  void _confirmarExclusao(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: Text(
          'Tem certeza que deseja excluir o procedimento "${procedimento.nome}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onDelete?.call(procedimento.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Procedimento excluído com sucesso!'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('EXCLUIR'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final provedorColor = _getProvedorColor();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: Text(
          procedimento.nome,
          style: TextStyle(
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: provedorColor,
        actions: [
          if (isAdmin) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProcedimentoFormPage(
                      procedimento: procedimento,
                      onSave: onEdit!,
                    ),
                  ),
                );
              },
              tooltip: 'Editar procedimento',
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _confirmarExclusao(context),
              tooltip: 'Excluir procedimento',
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho com informações do procedimento
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.business,
                          color: provedorColor,
                        ),
                        const SizedBox(width: 8),
                        SelectableText(
                          procedimento.provedor,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: provedorColor,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: provedorColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            procedimento.setor,
                            style: TextStyle(
                              color: provedorColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SelectableText(
                      procedimento.descricao,
                      style: textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SelectableText(
                              'Criado em:',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              dateFormat.format(procedimento.dataCriacao),
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            SelectableText(
                              'Atualizado em:',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            SelectableText(
                              dateFormat.format(procedimento.dataAtualizacao),
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Lista de passos
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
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
                        SelectableText(
                          'Passos do Procedimento',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.laranjaPrincipal,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    
                    // Passos detalhados com mídia
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: procedimento.passosDetalhados?.length ?? procedimento.passos.length,
                      itemBuilder: (context, index) {
                        // Usar passosDetalhados se disponível, senão usar passos
                        final PassoItem? passoDetalhado = procedimento.passosDetalhados?[index];
                        final String texto = passoDetalhado?.descricao ?? procedimento.passos[index];
                        final String? midia = passoDetalhado?.midia;
                        final String? tipoMidia = passoDetalhado?.tipoMidia;
                        
                        return Column(
                          children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: AppColors.laranjaPrincipal,
                                foregroundColor: Colors.white,
                                child: SelectableText('${index + 1}'),
                              ),
                              title: SelectableText(
                                texto,
                                style: textTheme.bodyLarge,
                              ),
                            ),
                            
                            // Exibir mídia se existir
                            // Exibir mídia se existir
if (midia != null) ...[
  const SizedBox(height: 8),
  GestureDetector(
    onTap: () {
      // Abrir mídia em tela cheia ou em nova aba se for web e vídeo
      if (tipoMidia == 'video') {
        if (kIsWeb) {
          // Abrir vídeo em nova aba se estiver na web
          html.window.open(midia, '_blank');
        } else {
          // Usar o player de tela cheia em dispositivos móveis
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VideoTelaCheia(
                url: midia,
                titulo: 'Passo ${index + 1}',
              ),
            ),
          );
        }
      } else {
        // Para imagens, continua usando o visualizador de tela cheia
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ImagemTelaCheia(
              url: midia,
              titulo: 'Passo ${index + 1}',
            ),
          ),
        );
      }
    },
    child: Container(
      height: 200,
      width: double.infinity,
      margin: const EdgeInsets.only(
        left: 48,
        right: 0,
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
      child: tipoMidia == 'video'
          ? Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: Colors.black87,
                ),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.play_circle_fill,
                        color: Colors.white,
                        size: 64,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        kIsWeb ? 'Abrir Vídeo em Nova Aba' : 'Reproduzir Vídeo',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (kIsWeb)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Icon(
                            Icons.open_in_new,
                            color: Colors.white70,
                            size: 16,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            )
          : Image.network(
              midia,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(
                    Icons.error,
                    color: Colors.red,
                    size: 40,
                  ),
                );
              },
            ),
    ),
  ),
],
                            
                            // Divisor entre passos
                            if (index < (procedimento.passosDetalhados?.length ?? procedimento.passos.length) - 1)
                              const Divider(),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}