import 'dart:io';

void main() async {
  print('=========================================');
  print('   AGENTE DE ENVÍO A GITHUB (DART)   ');
  print('=========================================');

  // 1. Pedir link del repositorio
  stdout.write('1. Introduce el link del nuevo repositorio: ');
  String? repoUrl = stdin.readLineSync()?.trim();
  if (repoUrl == null || repoUrl.isEmpty) {
    print('Error: El link del repositorio es obligatorio.');
    exit(1);
  }

  // 2. Pedir mensaje de commit
  stdout.write('2. Introduce el mensaje del commit: ');
  String? commitMessage = stdin.readLineSync()?.trim();
  if (commitMessage == null || commitMessage.isEmpty) {
    print('Error: El mensaje de commit es obligatorio.');
    exit(1);
  }

  // 3. Pedir nombre de la rama (main por defecto)
  stdout.write('3. Nombre de la rama (presiona Enter para "main"): ');
  String? branchName = stdin.readLineSync()?.trim();
  if (branchName == null || branchName.isEmpty) {
    branchName = 'main';
  }

  print('\n-----------------------------------------');
  print('Iniciando proceso...');

  try {
    // Verificar si git ya está inicializado
    if (!Directory('.git').existsSync()) {
      print('> Inicializando git local...');
      await _runCommand('git', ['init']);
    }

    print('> Agregando archivos...');
    await _runCommand('git', ['add', '.']);

    print('> Realizando commit...');
    await _runCommand('git', ['commit', '-m', commitMessage]);

    print('> Configurando rama: $branchName...');
    await _runCommand('git', ['branch', '-M', branchName]);

    print('> Configurando remote origin...');
    // Intentamos añadir, si falla (porque ya existe) intentamos cambiar la URL
    var remoteStatus = await Process.run('git', ['remote', 'add', 'origin', repoUrl]);
    if (remoteStatus.exitCode != 0) {
      await _runCommand('git', ['remote', 'set-url', 'origin', repoUrl]);
    }

    print('> Subiendo al repositorio (push)...');
    // Usamos Process.start para poder ver el progreso en tiempo real si fuera necesario, 
    // pero para simplicidad mantenemos runCommand.
    await _runCommand('git', ['push', '-u', 'origin', branchName]);

    print('\n=========================================');
    print('¡PROCESO COMPLETADO CON ÉXITO!');
    print('Tu código ya está en GitHub.');
    print('=========================================');
  } catch (e) {
    print('\n[ERROR]: Ocurrió un problema durante la ejecución:');
    print(e);
  }
}

/// Helper para ejecutar comandos de terminal
Future<void> _runCommand(String command, List<String> args) async {
  final result = await Process.run(command, args);
  if (result.exitCode != 0) {
    throw Exception(
      'Fallo en: $command ${args.join(' ')}\n'
      'Salida: ${result.stdout}\n'
      'Error: ${result.stderr}',
    );
  }
}
