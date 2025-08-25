import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
//import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'Classes/Cores.dart';
import 'Classes/Procedimentos.dart';
import 'ListarProcedimentos.dart';
import 'FormProcedimentos.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:video_player/video_player.dart';
import 'DetalhesProcedimentos.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inicializar Supabase - Substitua com suas credenciais
  await Supabase.initialize(
    url: 'https://rxcwylcfjzxnyzcapmmm.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJ4Y3d5bGNmanp4bnl6Y2FwbW1tIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTE5ODExOTYsImV4cCI6MjA2NzU1NzE5Nn0.XKmKz4JRsjd2jMIOsHXtIHIYlVVJ-DSjuC7ywDYvXVg', 
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Procedimentos Técnicos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.azulPrincipal,
          brightness: Brightness.light,
          primary: AppColors.azulPrincipal,
          secondary: AppColors.laranjaPrincipal,
          tertiary: AppColors.azulSecundario,
          background: AppColors.fundo,
          surface: AppColors.textoClaro,
          onPrimary: AppColors.textoClaro,
          onSecondary: AppColors.textoClaro,
          onBackground: AppColors.textoEscuro,
          onSurface: AppColors.textoEscuro,
        ),
        scaffoldBackgroundColor: AppColors.fundo,
        useMaterial3: true,
        fontFamily: 'Poppins',
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.textoClaro,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.borda),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.borda),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(width: 2, color: AppColors.azulPrincipal),
          ),
          contentPadding: const EdgeInsets.all(16),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
          ),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.azulPrincipal,
          brightness: Brightness.dark,
          primary: AppColors.azulPrincipal,
          secondary: AppColors.laranjaPrincipal,
          tertiary: AppColors.azulSecundario,
          background: const Color(0xFF121212),
          surface: const Color(0xFF1E1E1E),
          onPrimary: AppColors.textoClaro,
          onSecondary: AppColors.textoClaro,
          onBackground: AppColors.textoClaro,
          onSurface: AppColors.textoClaro,
        ),
        useMaterial3: true,
        fontFamily: 'Poppins',
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF2C2C2C),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(width: 2, color: AppColors.azulPrincipal),
          ),
          contentPadding: const EdgeInsets.all(16),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
          ),
        ),
      ),
      themeMode: ThemeMode.system,
      home: const ListaProcedimentosPage(),
    );
  }
}

// Delegate para busca de procedimentos
// Delegate para busca de procedimentos
class ProcedimentosSearchDelegate extends SearchDelegate<String> {
  final ProcedimentosService _procedimentosService;
  final bool _isAdmin;

  ProcedimentosSearchDelegate(this._procedimentosService, this._isAdmin);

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
        child: Text('Digite para buscar procedimentos'),
      );
    }

    final lowercaseQuery = query.toLowerCase();

    return StreamBuilder<List<Procedimento>>(
      stream: _procedimentosService.getProcedimentos(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Erro: ${snapshot.error}'),
          );
        }

        final procedimentos = snapshot.data ?? [];
        final resultados = procedimentos.where((procedimento) {
          return procedimento.nome.toLowerCase().contains(lowercaseQuery) ||
              procedimento.descricao.toLowerCase().contains(lowercaseQuery) ||
              procedimento.provedor.toLowerCase().contains(lowercaseQuery) ||
              procedimento.setor
                  .toLowerCase()
                  .contains(lowercaseQuery); // Adicionando busca por setor
        }).toList();

        if (resultados.isEmpty) {
          return const Center(
            child: Text('Nenhum procedimento encontrado'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: resultados.length,
          itemBuilder: (context, index) {
            final procedimento = resultados[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ProcedimentoCard(
                procedimento: procedimento,
                isAdmin: _isAdmin,
                onTap: () {
                  close(context, procedimento.id);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetalhesProcedimentoPage(
                        procedimento: procedimento,
                        isAdmin: _isAdmin,
                        onEdit: _isAdmin
                            ? (procedimento) => _procedimentosService
                                .atualizarProcedimento(procedimento)
                            : null,
                        onDelete: _isAdmin
                            ? (id) =>
                                _procedimentosService.excluirProcedimento(id)
                            : null,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

// Widget de card para mostrar procedimento na lista
class ProcedimentoCard extends StatelessWidget {
  final Procedimento procedimento;
  final VoidCallback onTap;
  final bool isAdmin;

  const ProcedimentoCard({
    super.key,
    required this.procedimento,
    required this.onTap,
    required this.isAdmin,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Definir cor baseada no provedor
    Color provedorColor;
    switch (procedimento.provedor) {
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

    // Definir cor baseada no setor
    Color setorColor;
    IconData setorIcon;
    switch (procedimento.setor) {
      case 'Financeiro':
        setorColor = Colors.green;
        setorIcon = Icons.attach_money;
        break;
      case 'Suporte':
        setorColor = Colors.purple;
        setorIcon = Icons.headset_mic;
        break;
      default:
        setorColor = AppColors.cinza;
        setorIcon = Icons.category;
    }

    return Card(
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho do card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: provedorColor.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: provedorColor,
                    foregroundColor: AppColors.textoClaro,
                    child: const Icon(Icons.engineering),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          procedimento.nome,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: provedorColor,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              procedimento.provedor,
                              style: textTheme.bodyMedium?.copyWith(
                                color: provedorColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: setorColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    setorIcon,
                                    size: 12,
                                    color: setorColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    procedimento.setor,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: setorColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: provedorColor),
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
                    procedimento.descricao,
                    style: textTheme.bodyLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.format_list_numbered,
                            size: 16,
                            color: colorScheme.secondary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${procedimento.passos.length} passos',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      if (isAdmin)
                        Chip(
                          backgroundColor:
                              AppColors.azulSecundario.withOpacity(0.2),
                          label: Text(
                            'Admin',
                            style: TextStyle(
                              color: AppColors.azulPrincipal,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          avatar: Icon(
                            Icons.admin_panel_settings,
                            color: AppColors.azulPrincipal,
                            size: 16,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// // Página de detalhes do procedimento
// class DetalhesProcedimentoPage extends StatelessWidget {
//   final Procedimento procedimento;
//   final bool isAdmin;
//   final Function(Procedimento)? onEdit;
//   final Function(String)? onDelete;

//   const DetalhesProcedimentoPage({
//     super.key,
//     required this.procedimento,
//     required this.isAdmin,
//     this.onEdit,
//     this.onDelete,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;
//     final textTheme = Theme.of(context).textTheme;

//     // Definir cor baseada no provedor
//     Color provedorColor;
//     switch (procedimento.provedor) {
//       case 'Bora Fibra':
//         provedorColor = AppColors.azulPrincipal;
//         break;
//       case 'Bahia Fibra':
//         provedorColor = AppColors.laranjaPrincipal;
//         break;
//       case 'JS Fibra':
//         provedorColor = Colors.green;
//         break;
//       default:
//         provedorColor = AppColors.cinza;
//     }

//     // Definir cor e ícone baseados no setor
//     Color setorColor;
//     IconData setorIcon;
//     switch (procedimento.setor) {
//       case 'Financeiro':
//         setorColor = Colors.green;
//         setorIcon = Icons.attach_money;
//         break;
//       case 'Suporte':
//         setorColor = Colors.purple;
//         setorIcon = Icons.headset_mic;
//         break;
//       default:
//         setorColor = AppColors.cinza;
//         setorIcon = Icons.category;
//     }

//     return Scaffold(
//       backgroundColor: colorScheme.background,
//       appBar: AppBar(
//         title: Text(
//           'Detalhes do Procedimento',
//           style: TextStyle(color: colorScheme.onPrimary),
//         ),
//         backgroundColor: provedorColor,
//         actions: isAdmin
//             ? [
//                 IconButton(
//                   icon: const Icon(Icons.edit),
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => ProcedimentoFormPage(
//                           procedimento: procedimento,
//                           onSave: onEdit!,
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.delete),
//                   onPressed: () {
//                     showDialog(
//                       context: context,
//                       builder: (context) => AlertDialog(
//                         title: const Text('Confirmar exclusão'),
//                         content: Text(
//                           'Deseja realmente excluir o procedimento "${procedimento.nome}"?',
//                         ),
//                         actions: [
//                           TextButton(
//                             onPressed: () => Navigator.pop(context),
//                             child: const Text('CANCELAR'),
//                           ),
//                           TextButton(
//                             onPressed: () {
//                               Navigator.pop(context);
//                               onDelete!(procedimento.id);
//                               Navigator.pop(context);
//                             },
//                             child: const Text(
//                               'EXCLUIR',
//                               style: TextStyle(color: Colors.red),
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//                   },
//                 ),
//               ]
//             : null,
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Cabeçalho com nome e descrição
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(24),
//               decoration: BoxDecoration(
//                 color: provedorColor,
//                 borderRadius: const BorderRadius.only(
//                   bottomLeft: Radius.circular(32),
//                   bottomRight: Radius.circular(32),
//                 ),
//                 boxShadow: [
//                   BoxShadow(
//                     color: provedorColor.withOpacity(0.3),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Badge do provedor
//                   Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 12, vertical: 6),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             const Icon(
//                               Icons.business,
//                               color: AppColors.textoClaro,
//                               size: 16,
//                             ),
//                             const SizedBox(width: 6),
//                             Text(
//                               procedimento.provedor,
//                               style: const TextStyle(
//                                 color: AppColors.textoClaro,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       // Badge do setor
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 12, vertical: 6),
//                         decoration: BoxDecoration(
//                           color: setorColor.withOpacity(0.3),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Icon(
//                               setorIcon,
//                               color: AppColors.textoClaro,
//                               size: 16,
//                             ),
//                             const SizedBox(width: 6),
//                             Text(
//                               procedimento.setor,
//                               style: const TextStyle(
//                                 color: AppColors.textoClaro,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     procedimento.nome,
//                     style: textTheme.headlineMedium?.copyWith(
//                       fontWeight: FontWeight.bold,
//                       color: colorScheme.onPrimary,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     procedimento.descricao,
//                     style: textTheme.bodyLarge?.copyWith(
//                       color: colorScheme.onPrimary.withOpacity(0.8),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     'Atualizado em: ${_formatarData(procedimento.dataAtualizacao)}',
//                     style: textTheme.bodySmall?.copyWith(
//                       color: colorScheme.onPrimary.withOpacity(0.7),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             // Passos do procedimento
//             Padding(
//               padding: const EdgeInsets.all(16),
//               child: Card(
//                 elevation: 2,
//                 child: Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Icon(
//                             Icons.format_list_numbered,
//                             color: provedorColor,
//                           ),
//                           const SizedBox(width: 8),
//                           Text(
//                             'Passos do Procedimento',
//                             style: textTheme.titleLarge?.copyWith(
//                               fontWeight: FontWeight.bold,
//                               color: provedorColor,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const Divider(height: 32),
//                       // Modifique o método build da classe DetalhesProcedimentoPage para incluir a exibição de mídia

// // Dentro do ListView.builder que mostra os passos do procedimento, substitua o builder por:

//                       ListView.builder(
//                         shrinkWrap: true,
//                         physics: const NeverScrollableScrollPhysics(),
//                         itemCount: procedimento.passos.length,
//                         itemBuilder: (context, index) {
//                           // Verificar se existe mídia para este passo
//                           String? midia;
//                           String? tipoMidia;

//                           if (procedimento.passosDetalhados != null &&
//                               index < procedimento.passosDetalhados!.length) {
//                             midia = procedimento.passosDetalhados![index].midia;
//                             tipoMidia =
//                                 procedimento.passosDetalhados![index].tipoMidia;
//                           }

//                           return Padding(
//                             padding: const EdgeInsets.only(bottom: 24),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     CircleAvatar(
//                                       radius: 16,
//                                       backgroundColor: provedorColor,
//                                       foregroundColor: colorScheme.onPrimary,
//                                       child: Text('${index + 1}'),
//                                     ),
//                                     const SizedBox(width: 16),
//                                     Expanded(
//                                       child: Text(
//                                         procedimento.passos[index],
//                                         style: textTheme.bodyLarge,
//                                       ),
//                                     ),
//                                   ],
//                                 ),

//                                 // Mostrar mídia se existir
//                                 if (midia != null) ...[
//                                   const SizedBox(height: 16),
//                                   Container(
//                                     width: double.infinity,
//                                     decoration: BoxDecoration(
//                                       borderRadius: BorderRadius.circular(12),
//                                       border: Border.all(
//                                         color: AppColors.borda,
//                                         width: 1,
//                                       ),
//                                     ),
//                                     clipBehavior: Clip.antiAlias,
//                                     margin: const EdgeInsets.only(left: 48),
//                                     child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Container(
//                                           padding: const EdgeInsets.all(8),
//                                           color: provedorColor.withOpacity(0.1),
//                                           child: Row(
//                                             children: [
//                                               Icon(
//                                                 tipoMidia == 'video'
//                                                     ? Icons.videocam
//                                                     : Icons.image,
//                                                 color: provedorColor,
//                                                 size: 18,
//                                               ),
//                                               const SizedBox(width: 8),
//                                               Text(
//                                                 tipoMidia == 'video'
//                                                     ? 'Vídeo ilustrativo'
//                                                     : 'Imagem ilustrativa',
//                                                 style: TextStyle(
//                                                   fontWeight: FontWeight.bold,
//                                                   color: provedorColor,
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                         if (tipoMidia == 'imagem')
//                                           GestureDetector(
//                                             onTap: () {
//                                               // Abrir visualização em tela cheia
//                                               Navigator.push(
//                                                 context,
//                                                 MaterialPageRoute(
//                                                   builder: (context) =>
//                                                       ImagemTelaCheia(
//                                                           url: midia!),
//                                                 ),
//                                               );
//                                             },
//                                             child: Image.network(
//                                               midia,
//                                               fit: BoxFit.cover,
//                                               height: 200,
//                                               width: double.infinity,
//                                               loadingBuilder: (context, child,
//                                                   loadingProgress) {
//                                                 if (loadingProgress == null)
//                                                   return child;
//                                                 return SizedBox(
//                                                   height: 200,
//                                                   child: Center(
//                                                     child:
//                                                         CircularProgressIndicator(
//                                                       value: loadingProgress
//                                                                   .expectedTotalBytes !=
//                                                               null
//                                                           ? loadingProgress
//                                                                   .cumulativeBytesLoaded /
//                                                               loadingProgress
//                                                                   .expectedTotalBytes!
//                                                           : null,
//                                                     ),
//                                                   ),
//                                                 );
//                                               },
//                                               errorBuilder:
//                                                   (context, error, stackTrace) {
//                                                 return Container(
//                                                   height: 200,
//                                                   color: Colors.grey[300],
//                                                   child: const Center(
//                                                     child: Icon(
//                                                       Icons.error,
//                                                       color: Colors.red,
//                                                       size: 40,
//                                                     ),
//                                                   ),
//                                                 );
//                                               },
//                                             ),
//                                           )
//                                         else if (tipoMidia == 'video')
//                                           GestureDetector(
//                                             onTap: () {
//                                               // Abrir player de vídeo em tela cheia
//                                               Navigator.push(
//                                                 context,
//                                                 MaterialPageRoute(
//                                                   builder: (context) =>
//                                                       VideoTelaCheia(
//                                                           url: midia!),
//                                                 ),
//                                               );
//                                             },
//                                             child: Stack(
//                                               alignment: Alignment.center,
//                                               children: [
//                                                 Container(
//                                                   height: 200,
//                                                   width: double.infinity,
//                                                   color: Colors.black,
//                                                 ),
//                                                 const CircleAvatar(
//                                                   backgroundColor:
//                                                       Colors.white70,
//                                                   radius: 30,
//                                                   child: Icon(
//                                                     Icons.play_arrow,
//                                                     size: 40,
//                                                     color:
//                                                         AppColors.azulPrincipal,
//                                                   ),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ],
//                             ),
//                           );
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   String _formatarData(DateTime data) {
//     return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year} às ${data.hour.toString().padLeft(2, '0')}:${data.minute.toString().padLeft(2, '0')}';
//   }
// }

// Adicione estas classes ao final do arquivo main.dart

// Widget para visualizar imagem em tela cheia
class ImagemTelaCheia extends StatelessWidget {
  final String url;

  const ImagemTelaCheia({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Visualizar Imagem',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: Image.network(
            url,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                  color: Colors.white,
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 60,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Erro ao carregar a imagem',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// Widget para visualizar vídeo em tela cheia
class VideoTelaCheia extends StatefulWidget {
  final String url;

  const VideoTelaCheia({super.key, required this.url});

  @override
  State<VideoTelaCheia> createState() => _VideoTelaCheiaState();
}

class _VideoTelaCheiaState extends State<VideoTelaCheia> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        if (mounted) {
          setState(() {
            _isInitialized = true;
            _controller.play();
          });
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Reproduzir Vídeo',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Center(
        child: _isInitialized
            ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    VideoPlayer(_controller),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _controller.value.isPlaying
                              ? _controller.pause()
                              : _controller.play();
                        });
                      },
                      child: Container(
                        color: Colors.transparent,
                        child: Center(
                          child: _controller.value.isPlaying
                              ? const SizedBox.shrink()
                              : Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black45,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Icon(
                                      Icons.play_arrow,
                                      size: 50,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
      ),
    );
  }
}
