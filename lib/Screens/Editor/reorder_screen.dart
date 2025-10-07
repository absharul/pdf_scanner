import 'dart:io';
import 'package:flutter/material.dart';

class ReorderPagesScreen extends StatefulWidget {
  final List<File> images;

  const ReorderPagesScreen({
    super.key,
    required this.images,
  });

  @override
  State<ReorderPagesScreen> createState() => _ReorderPagesScreenState();
}

class _ReorderPagesScreenState extends State<ReorderPagesScreen> {
  late List<File> _orderedImages;

  @override
  void initState() {
    super.initState();
    _orderedImages = List.from(widget.images);
  }

  void _deletePage(int index) {
    setState(() {
      _orderedImages.removeAt(index);
    });

    if (_orderedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one page is required')),
      );
      Navigator.of(context).pop(widget.images); // Return original list
    }
  }

  void _confirmOrder() {
    Navigator.of(context).pop(_orderedImages);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reorder Pages'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _confirmOrder,
            tooltip: 'Confirm Order',
          ),
        ],
      ),
      body: _orderedImages.isEmpty
          ? const Center(
              child: Text('No pages available'),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _orderedImages.length,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) {
                    newIndex -= 1;
                  }
                  final item = _orderedImages.removeAt(oldIndex);
                  _orderedImages.insert(newIndex, item);
                });
              },
              itemBuilder: (context, index) {
                return Card(
                  key: ValueKey(_orderedImages[index].path),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.drag_handle, color: Colors.grey),
                        const SizedBox(width: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.file(
                            _orderedImages[index],
                            width: 50,
                            height: 70,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ),
                    title: Text(
                      'Page ${index + 1}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'Drag to reorder',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _showDeleteConfirmation(index),
                      tooltip: 'Delete page',
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showDeleteConfirmation(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Page'),
        content: Text('Are you sure you want to delete page ${index + 1}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deletePage(index);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}