import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../Classes/Cores.dart';
import 'package:flutter/services.dart';
import 'dart:html' as html;
import 'Videos.dart';
import 'VideoPlayerAvancado.dart';

class VideoUsuario extends StatelessWidget {
  final String url;
  final String? titulo;

  const VideoUsuario({
    super.key,
    required this.url,
    this.titulo,
  });

  @override
  Widget build(BuildContext context) {
    // Para web, usamos uma abordagem diferente
    if (kIsWeb) {
      return _buildWebVideoPreview(context);
    }
    
    // Para dispositivos móveis, usamos o player avançado
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => VideoTelaCheia(
              url: url,
              titulo: titulo ?? 'Reproduzir Vídeo',
            ),
          ),
        );
      },
      child: _buildMobileVideoPreview(),
    );
  }

  Widget _buildWebVideoPreview(BuildContext context) {
    return InkWell(
      onTap: () {
        // Mostrar o simulador de player de vídeo
        showGeneralDialog(
          context: context,
          barrierDismissible: false,
          barrierColor: Colors.black,
          transitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (context, animation1, animation2) {
            return SafeArea(
              child: WebVideoPlayerSimulator(url: url),
            );
          },
          transitionBuilder: (context, animation1, animation2, child) {
            return SlideTransition(
              position: Tween(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(animation1),
              child: child,
            );
          },
        );
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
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
              size: 36,
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.azulPrincipal,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.videocam, color: Colors.white, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'VÍDEO',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.play_circle_outline,
                    color: Colors.white,
                    size: 16,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Clique para reproduzir',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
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

  Widget _buildMobileVideoPreview() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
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
          radius: 30,
          child: Icon(
            Icons.play_arrow,
            color: AppColors.azulPrincipal,
            size: 36,
          ),
        ),
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.azulPrincipal,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.videocam, color: Colors.white, size: 16),
                SizedBox(width: 4),
                Text(
                  'VÍDEO',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.play_circle_outline,
                  color: Colors.white,
                  size: 16,
                ),
                SizedBox(width: 6),
                Text(
                  'Toque para reproduzir',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
  
  // Método para abrir o vídeo em uma nova aba (para web)
  void _openVideoInNewTab() {
    if (kIsWeb) {
      html.window.open(url, '_blank');
    }
  }
}