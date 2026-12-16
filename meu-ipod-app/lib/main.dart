import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 🟩 ADICIONADO: Necessário para a trava de orientação da tela
import 'package:media_kit/media_kit.dart';
import 'package:provider/provider.dart';
import 'package:meu_ipod_app/controle/controlador_ipod.dart';
import 'package:meu_ipod_app/interface/ipod/tela_ipod_completo.dart';
import 'package:meu_ipod_app/servicos/config_app.dart';

void main() async {
  // Garante a inicialização correta dos bindings do Flutter e do MediaKit
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  
  // 🔒 TRAVA DEFINITIVA NA VERTICAL: Impede o app de girar de lado no celular
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // ⚙️ Preferências salvas (modo de navegação da biblioteca...).
  await ConfigApp.instancia.carregarModoNavegacao();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ControladorIpod()),
        // Configurações do app (modo de animação etc.).
        ChangeNotifierProvider.value(value: ConfigApp.instancia),
      ],
      child: const AppLifecycleManager( // 🛡️ Envolvido em um gerenciador de ciclo de vida
        child: MaterialApp(
          title: 'SAP Player',
          debugShowCheckedModeBanner: false,
          home: TelaIpodCompleto(),
        ),
      ),
    ),
  );
}

// 🛡️ WIDGET AUXILIAR PARA LIMPAR A MEMÓRIA DO ANDROID
class AppLifecycleManager extends StatefulWidget {
  final Widget child;
  const AppLifecycleManager({super.key, required this.child});

  @override
  State<AppLifecycleManager> createState() => _AppLifecycleManagerState();
}

class _AppLifecycleManagerState extends State<AppLifecycleManager> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Se o aplicativo for pausado ou suspenso, desativa os listeners de áudio pesados
    if (state == AppLifecycleState.detached) {
      final controlador = Provider.of<ControladorIpod>(context, listen: false);
      controlador.dispose(); // Força a destruição de escutas e do player nativo
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
