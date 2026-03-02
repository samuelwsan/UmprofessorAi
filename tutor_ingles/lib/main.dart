import 'dart:html' as html; // pra Web Speech API
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tutor Inglês - Repita e Corrija',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const TutorPage(),
    );
  }
}

class TutorPage extends StatefulWidget {
  const TutorPage({super.key});

  @override
  State<TutorPage> createState() => _TutorPageState();
}

class _TutorPageState extends State<TutorPage> {
  String fraseParaRepetir = "The quick brown fox jumps over the lazy dog.";
  String suaFala = "";
  String correcao = "";
  bool gravando = false;

  // Função STT (Web Speech Recognition)
  void startListening() {
    final recognition = html.SpeechRecognition();
    recognition.lang = 'en-US';
    recognition.interimResults = false;
    recognition.maxAlternatives = 1;

    recognition.onResult.listen((event) {
      setState(() {
        suaFala = event.results[0][0].transcript;
      });
      corrigirFrase();
    });

    recognition.onError.listen((event) {
      setState(() {
        correcao = "Erro ao ouvir: ${event.error}";
      });
    });

    recognition.start();
    setState(() => gravando = true);

    // Para parar automaticamente após silêncio
    recognition.onEnd.listen((_) {
      setState(() => gravando = false);
    });
  }

  // Função TTS (falar correção)
  void falar(String texto) {
    final utterance = html.SpeechSynthesisUtterance(texto);
    utterance.lang = 'en-US'; // ou 'pt-BR' pra explicação
    utterance.rate = 1.0;
    html.window.speechSynthesis.speak(utterance);
  }

  // Envia pra IA corrigir (use Groq ou prompt local)
  Future<void> corrigirFrase() async {
    if (suaFala.isEmpty) return;

    // Prompt simples pra IA
    final prompt = """
Frase correta: "$fraseParaRepetir"
Usuário disse: "$suaFala"

Corrija pronúncia, gramática e vocabulário. Responda curto:
- O que ele errou
- Correção
- Fale o correto devagar
""";

    // Aqui você chama Groq ou simula
    // Por enquanto, simulação simples
    String respostaSimulada = suaFala.contains("jumps")
        ? "Perfeito! Você disse certo."
        : "Você disse '$suaFala'. O correto é 'jumps over'. Tente novamente: The quick brown fox jumps over the lazy dog.";

    setState(() {
      correcao = respostaSimulada;
    });

    falar(respostaSimulada); // Fala a correção
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tutor Inglês Simples')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Frase para repetir:", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Text(fraseParaRepetir, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: gravando ? null : startListening,
              icon: const Icon(Icons.mic),
              label: Text(gravando ? "Gravando..." : "Repetir agora"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
            const SizedBox(height: 32),
            Text("Sua fala: $suaFala", style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            Text("Correção: $correcao", style: const TextStyle(fontSize: 18, color: Colors.green)),
          ],
        ),
      ),
    );
  }
}
