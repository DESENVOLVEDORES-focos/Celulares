import 'dart:io';

import 'package:flutter/material.dart';

class CapaAlbum extends StatelessWidget {
  final String caminhoCapa;
  final double tamanho;

  const CapaAlbum({
    super.key,
    required this.caminhoCapa,
    this.tamanho = 100,
  });

  @override
  Widget build(BuildContext context) {
    final caminho = caminhoCapa.trim();

    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: caminho.isEmpty
            ? const Center(
                child: Icon(
                  Icons.music_note,
                  color: Colors.black38,
                  size: 28,
                ),
              )
            : Image(
                image: caminho.startsWith('http://') ||
                        caminho.startsWith('https://')
                    ? NetworkImage(caminho)
                    : FileImage(File(caminho)),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  print('❌ Erro ao carregar capa: $caminho');
                  print('Erro: $error');

                  return const Center(
                    child: Icon(
                      Icons.music_note,
                      color: Colors.black38,
                      size: 28,
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }

                  return const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}