import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/services.dart';
import '../Classes/Cores.dart';

class VideoTelaCheia extends StatefulWidget {
  final String url;
  final String? titulo;

  const VideoTelaCheia({
    super.key, 
    required this.url, 
    this.titulo,
  });

  @override
  State<VideoTelaCheia> createState() => _VideoTelaCheiaState();
}

class _VideoTelaCheiaState extends State<VideoTelaCheia> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _showControls = true;
  bool _isFullScreen = false;
  double _playbackSpeed = 1.0;
  
  // Lista de velocidades disponíveis
  final List<double> _availableSpeeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  void initState() {
    super.initState();
    _initializePlayer();
    
    // Configurar orientação inicial
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }
  
  Future<void> _initializePlayer() async {
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    
    await _controller.initialize();
    
    // Adicionar listener para atualizar a UI quando o vídeo estiver tocando
    _controller.addListener(() {
      if (mounted) {
        setState(() {
          _isPlaying = _controller.value.isPlaying;
        });
      }
    });
    
    if (mounted) {
      setState(() {
        _isInitialized = true;
        // Iniciar automaticamente o vídeo
        _controller.play();
        _isPlaying = true;
        
        // Esconder os controles após alguns segundos
        _autoHideControls();
      });
    }
  }
  
  void _autoHideControls() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _isPlaying) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }
  
  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
        _autoHideControls();
      }
    });
  }
  
  void _skipForward() {
    final newPosition = _controller.value.position + const Duration(seconds: 10);
    _controller.seekTo(newPosition);
  }
  
  void _skipBackward() {
    final newPosition = _controller.value.position - const Duration(seconds: 10);
    _controller.seekTo(newPosition);
  }
  
  void _toggleFullScreen() {
    setState(() {
      _isFullScreen = !_isFullScreen;
      if (_isFullScreen) {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      } else {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    });
  }
  
  void _changePlaybackSpeed() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black87,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Velocidade de reprodução',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Divider(color: Colors.white30),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _availableSpeeds.length,
                  itemBuilder: (context, index) {
                    final speed = _availableSpeeds[index];
                    return ListTile(
                      title: Text(
                        speed == 1.0 ? 'Normal' : '${speed}x',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: _playbackSpeed == speed ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      trailing: _playbackSpeed == speed 
                        ? Icon(Icons.check, color: AppColors.azulPrincipal)
                        : null,
                      onTap: () {
                        Navigator.pop(context);
                        setState(() {
                          _playbackSpeed = speed;
                          _controller.setPlaybackSpeed(speed);
                        });
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    
    return duration.inHours > 0 
        ? '$hours:$minutes:$seconds' 
        : '$minutes:$seconds';
  }

  @override
  void dispose() {
    _controller.dispose();
    // Restaurar orientação padrão ao sair
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: _isFullScreen ? null : AppBar(
          backgroundColor: Colors.black,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            widget.titulo ?? 'Reproduzir Vídeo',
            style: const TextStyle(color: Colors.white),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _isFullScreen ? null : AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          widget.titulo ?? 'Reproduzir Vídeo',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: Icon(_playbackSpeed != 1.0 
                ? Icons.speed 
                : Icons.speed_outlined),
            color: _playbackSpeed != 1.0 
                ? AppColors.azulPrincipal 
                : Colors.white,
            onPressed: _changePlaybackSpeed,
            tooltip: 'Velocidade: ${_playbackSpeed}x',
          ),
          IconButton(
            icon: Icon(_isFullScreen 
                ? Icons.fullscreen_exit 
                : Icons.fullscreen),
            onPressed: _toggleFullScreen,
            tooltip: _isFullScreen 
                ? 'Sair da tela cheia' 
                : 'Tela cheia',
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () {
          setState(() {
            _showControls = !_showControls;
            if (_showControls && _isPlaying) {
              _autoHideControls();
            }
          });
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Vídeo
            Center(
              child: AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
            ),
            
            // Overlay escuro quando os controles estão visíveis
            if (_showControls)
              Container(
                color: Colors.black.withOpacity(0.3),
              ),
            
            // Controles centrais (play/pause, avançar, retroceder)
            if (_showControls)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    iconSize: 40,
                    icon: const Icon(Icons.replay_10, color: Colors.white),
                    onPressed: _skipBackward,
                    tooltip: 'Voltar 10 segundos',
                  ),
                  const SizedBox(width: 24),
                  IconButton(
                    iconSize: 60,
                    icon: Icon(
                      _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                      color: Colors.white,
                    ),
                    onPressed: _togglePlayPause,
                  ),
                  const SizedBox(width: 24),
                  IconButton(
                    iconSize: 40,
                    icon: const Icon(Icons.forward_10, color: Colors.white),
                    onPressed: _skipForward,
                    tooltip: 'Avançar 10 segundos',
                  ),
                ],
              ),
            
            // Barra de progresso e tempo
            if (_showControls)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.7),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          // Tempo atual
                          Text(
                            _formatDuration(_controller.value.position),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                          
                          // Barra de progresso
                          Expanded(
                            child: SliderTheme(
                              data: SliderThemeData(
                                trackHeight: 3,
                                thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 6,
                                ),
                                overlayShape: const RoundSliderOverlayShape(
                                  overlayRadius: 12,
                                ),
                                activeTrackColor: AppColors.azulPrincipal,
                                inactiveTrackColor: Colors.white30,
                                thumbColor: AppColors.azulPrincipal,
                                overlayColor: AppColors.azulPrincipal.withOpacity(0.3),
                              ),
                              child: Slider(
                                value: _controller.value.position.inMilliseconds.toDouble(),
                                min: 0,
                                max: _controller.value.duration.inMilliseconds.toDouble(),
                                onChanged: (value) {
                                  _controller.seekTo(Duration(milliseconds: value.toInt()));
                                },
                              ),
                            ),
                          ),
                          
                          // Tempo total
                          Text(
                            _formatDuration(_controller.value.duration),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      
                      // Indicador de velocidade
                      if (_playbackSpeed != 1.0)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.speed,
                                color: AppColors.azulPrincipal,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Velocidade: ${_playbackSpeed}x',
                                style: TextStyle(
                                  color: AppColors.azulPrincipal,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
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