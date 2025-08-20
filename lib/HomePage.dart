import 'package:flutter/material.dart';
import 'Classes/Cores.dart';
import 'ListarProcedimentos.dart';
import 'ListarMensagens.dart';

class HomePage extends StatefulWidget {
  final bool isAdmin;

  const HomePage({
    Key? key,
    this.isAdmin = true,
  }) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  late List<Widget> _telas;

  @override
  void initState() {
    super.initState();
    _telas = [
      ListaProcedimentosPage(isAdmin: widget.isAdmin),
      ListaMensagensPage(isAdmin: widget.isAdmin),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _telas[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.engineering),
            label: 'Procedimentos',
            tooltip: 'Procedimentos técnicos',
          ),
          NavigationDestination(
            icon: Icon(Icons.message),
            label: 'Mensagens',
            tooltip: 'Mensagens prontas',
          ),
        ],
      ),
    );
  }
}