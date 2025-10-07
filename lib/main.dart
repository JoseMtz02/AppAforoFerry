import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const ControlAforoPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ControlAforoPage extends StatefulWidget {
  const ControlAforoPage({super.key});

  @override
  State<ControlAforoPage> createState() => _ControlAforoPageState();
}

class _ControlAforoPageState extends State<ControlAforoPage> {
  int aforoActual = 0;
  int capacidadMaxima = 0;
  bool capacidadBloqueada = false; 
  TextEditingController capacidadController = TextEditingController();
  ScrollController scrollController = ScrollController();
  List<String> historial = [];

  @override
  void initState() {
    super.initState();
    capacidadController.text = capacidadMaxima.toString();
  }

  @override
  void dispose() {
    capacidadController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void aplicarCapacidad() {
    int? nuevaCapacidad = int.tryParse(capacidadController.text);
    if (nuevaCapacidad != null && nuevaCapacidad > 0) {
      setState(() {
        capacidadMaxima = nuevaCapacidad;
        capacidadBloqueada = true;
        if (aforoActual > capacidadMaxima) {
          aforoActual = capacidadMaxima;
        }
        historial.insert(
          0,
          "Capacidad establecida: $capacidadMaxima pasajeros",
        );
      });
    } else if (nuevaCapacidad == 0) {
      setState(() {
        capacidadMaxima = 1;
        capacidadBloqueada = true;
        capacidadController.text = '1';
        if (aforoActual > capacidadMaxima) {
          aforoActual = capacidadMaxima;
        }
        historial.insert(0, "Capacidad establecida: 1 pasajero");
      });
    }
  }

  void cambiarAforo(int cambio) {
    setState(() {
      int nuevoAforo = aforoActual + cambio;
      if (nuevoAforo >= 0 && nuevoAforo <= capacidadMaxima) {
        aforoActual = nuevoAforo;
        String evento = cambio > 0
            ? "Entraron +$cambio → Aforo: $aforoActual/$capacidadMaxima"
            : "Salieron ${cambio.abs()} → Aforo: $aforoActual/$capacidadMaxima";
        historial.insert(0, evento);
      }
    });
  }

  void reiniciar() {
    setState(() {
      aforoActual = 0;
      capacidadMaxima = 0;
      capacidadBloqueada =
          false; 
      capacidadController.text = '0';
      historial.clear(); 
      historial.insert(0, "Sistema reiniciado - Configure nueva capacidad");
    });
  }

  Color getSemaforoColor() {
    if (capacidadMaxima == 0) return Colors.grey;
    double porcentaje = aforoActual / capacidadMaxima;
    if (porcentaje < 0.60) return Colors.green;
    if (porcentaje < 0.90) return Colors.yellow;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Control de Aforo - Ferry Isla Mujeres'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.network(
                'https://aquaworld.com.mx/uploads/0000/10/2023/11/09/ultramar.jpg',
                height: 100,
                width: 150,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 100,
                    width: 160,
                    color: Colors.blue[100],
                    child: const Icon(Icons.directions_boat, size: 50),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: capacidadController,
                    enabled:
                        !capacidadBloqueada, 
                    decoration: InputDecoration(
                      labelText: 'Capacidad Máxima',
                      border: const OutlineInputBorder(),
                      helperText: capacidadBloqueada
                          ? 'Capacidad bloqueada - Reinicia para cambiar'
                          : 'Ingresa la capacidad máxima del ferry',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: capacidadBloqueada
                      ? null
                      : aplicarCapacidad, 
                  child: const Text('Aplicar'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Aforo: $aforoActual / $capacidadMaxima',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 15,
                            height: 15,
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: getSemaforoColor() == Colors.red
                                  ? Colors.red
                                  : Colors.grey,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Container(
                            width: 15,
                            height: 15,
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: getSemaforoColor() == Colors.yellow
                                  ? Colors.yellow
                                  : Colors.grey,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Container(
                            width: 15,
                            height: 15,
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: getSemaforoColor() == Colors.green
                                  ? Colors.green
                                  : Colors.grey,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: capacidadMaxima == 0
                        ? 0.0
                        : aforoActual / capacidadMaxima,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      getSemaforoColor(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Entradas:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => cambiarAforo(1),
                  child: const Text('+1'),
                ),
                ElevatedButton(
                  onPressed: () => cambiarAforo(2),
                  child: const Text('+2'),
                ),
                ElevatedButton(
                  onPressed: () => cambiarAforo(5),
                  child: const Text('+5'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Salidas:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => cambiarAforo(-1),
                  child: const Text('-1'),
                ),
                ElevatedButton(
                  onPressed: () => cambiarAforo(-2),
                  child: const Text('-2'),
                ),
                ElevatedButton(
                  onPressed: () => cambiarAforo(-5),
                  child: const Text('-5'),
                ),
                ElevatedButton(
                  onPressed: reiniciar,
                  child: const Text('Reiniciar'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            const Text(
              'Historial:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                controller: scrollController,
                itemCount: historial.length,
                itemBuilder: (context, index) {
                  return ListTile(title: Text(historial[index]));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
