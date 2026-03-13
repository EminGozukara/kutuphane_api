import 'package:flutter/material.dart';

import '../models/create_kategori_dto.dart';
import '../models/kategori_dto.dart';
import '../models/update_kategori_dto.dart';
import '../services/kategori_service.dart';

class KategoriPage extends StatefulWidget {
  const KategoriPage({super.key});

  @override
  State<KategoriPage> createState() => _KategoriPageState();
}

class _KategoriPageState extends State<KategoriPage> {
  final KategoriService _service = KategoriService();
  final TextEditingController _nameController = TextEditingController();

  bool _loading = true;
  String? _error;
  List<KategoriDto> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final items = await _service.fetchKategoriler();
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<String?> _promptForName({
    required String title,
    String? initialValue,
  }) {
    _nameController.text = initialValue ?? '';

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: _nameController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Kategori Adi',
          ),
          onSubmitted: (_) => Navigator.of(context).pop(_nameController.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Iptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_nameController.text),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  Future<void> _addKategori() async {
    final name = await _promptForName(title: 'Kategori Ekle');
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) {
      if (name != null) {
        _showMessage('Kategori adi bos olamaz.');
      }
      return;
    }

    try {
      await _service.createKategori(CreateKategoriDto(name: trimmed));
      await _load();
      _showMessage('Kategori eklendi.');
    } catch (e) {
      _showMessage('Hata: $e');
    }
  }

  Future<void> _editKategori(KategoriDto kategori) async {
    final name = await _promptForName(
      title: 'Kategori Guncelle',
      initialValue: kategori.name,
    );
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) {
      if (name != null) {
        _showMessage('Kategori adi bos olamaz.');
      }
      return;
    }

    if (trimmed == kategori.name) {
      return;
    }

    try {
      await _service.updateKategori(
        kategori.id,
        UpdateKategoriDto(name: trimmed),
      );
      await _load();
      _showMessage('Kategori guncellendi.');
    } catch (e) {
      _showMessage('Hata: $e');
    }
  }

  Future<void> _deleteKategori(KategoriDto kategori) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silinsin mi?'),
        content: Text('"${kategori.name}" kategorisi silinsin mi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgec'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    try {
      await _service.deleteKategori(kategori.id);
      await _load();
      _showMessage('Kategori silindi.');
    } catch (e) {
      _showMessage('Hata: $e');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kategoriler'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addKategori,
        child: const Icon(Icons.add),
      ),
      body: Builder(
        builder: (context) {
          if (_loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _load,
                      child: const Text('Tekrar Dene'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (_items.isEmpty) {
            return const Center(
              child: Text('Henuz kategori yok.'),
            );
          }

          return RefreshIndicator(
            onRefresh: _load,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (context, index) {
                final kategori = _items[index];
                return ListTile(
                  title: Text(kategori.name),
                  subtitle: Text('Id: ${kategori.id}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _editKategori(kategori),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _deleteKategori(kategori),
                      ),
                    ],
                  ),
                );
              },
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemCount: _items.length,
            ),
          );
        },
      ),
    );
  }
}
