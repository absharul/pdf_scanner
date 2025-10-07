import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf_scanner/Screens/Editor/reorder_screen.dart';
import 'package:pdf_scanner/Services/image_service.dart';


class FilterScreen extends StatefulWidget {
  final List<File> images;
  final Future<void> Function({
    required List<File> images,
    required ImageFilterType filterType,
  }) onSave;

  const FilterScreen({
    super.key,
    required this.images,
    required this.onSave,
  });

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late List<File> _orderedImages;
  late File _currentDisplayImage;
  int _currentPageIndex = 0;
  ImageFilterType _selectedFilter = ImageFilterType.none;
  bool _isLoading = false;
  final _imageService = ImageService();

  @override
  void initState() {
    super.initState();
    _orderedImages = List.from(widget.images);
    _currentDisplayImage = _orderedImages.first;
  }

  Future<void> _updateDisplayImage() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final filtered = await _imageService.applyFilter(
        _orderedImages[_currentPageIndex],
        _selectedFilter,
      );

      if (mounted) {
        setState(() {
          _currentDisplayImage = filtered;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error applying filter: $e')),
        );
      }
    }
  }

  void _onFilterSelected(ImageFilterType filter) {
    setState(() => _selectedFilter = filter);
    _updateDisplayImage();
  }

  void _changePage(int newIndex) {
    if (newIndex < 0 || newIndex >= _orderedImages.length) return;
    setState(() => _currentPageIndex = newIndex);
    _updateDisplayImage();
  }

  Future<void> _reorderPages() async {
    final reordered = await Navigator.of(context).push<List<File>>(
      MaterialPageRoute(
        builder: (_) => ReorderPagesScreen(images: _orderedImages),
      ),
    );

    if (reordered != null && reordered.isNotEmpty) {
      setState(() {
        _orderedImages = reordered;
        _currentPageIndex = 0;
      });
      _updateDisplayImage();
    }
  }

  Future<void> _savePDF() async {
    await widget.onSave(
      images: _orderedImages,
      filterType: _selectedFilter,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit & Filter (${_currentPageIndex + 1}/${_orderedImages.length})',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _savePDF,
            tooltip: 'Save PDF',
          ),
        ],
      ),
      body: Column(
        children: [
          // Image preview
          Expanded(
            child: Container(
              color: Colors.black87,
              child: Center(
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : InteractiveViewer(
                        child: Image.file(
                          _currentDisplayImage,
                          fit: BoxFit.contain,
                        ),
                      ),
              ),
            ),
          ),
          // Page navigation (if multiple pages)
          if (_orderedImages.length > 1) _buildPageNavigation(),
          // Filter options
          _buildFilterBar(),
        ],
      ),
    );
  }

  Widget _buildPageNavigation() {
    return Container(
      color: Colors.grey[100],
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: _currentPageIndex > 0
                ? () => _changePage(_currentPageIndex - 1)
                : null,
          ),
          TextButton.icon(
            icon: const Icon(Icons.reorder),
            label: Text('Reorder (${_orderedImages.length})'),
            onPressed: _reorderPages,
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios),
            onPressed: _currentPageIndex < _orderedImages.length - 1
                ? () => _changePage(_currentPageIndex + 1)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      height: 120,
      color: Colors.white,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          _buildFilterOption(ImageFilterType.none, 'Original'),
          const SizedBox(width: 16),
          _buildFilterOption(ImageFilterType.grayscale, 'Grayscale'),
          const SizedBox(width: 16),
          _buildFilterOption(ImageFilterType.blackAndWhite, 'B & W'),
        ],
      ),
    );
  }

  Widget _buildFilterOption(ImageFilterType filter, String name) {
    final isSelected = _selectedFilter == filter;

    return GestureDetector(
      onTap: () => _onFilterSelected(filter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade300,
                width: isSelected ? 3 : 2,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.file(
                _orderedImages[_currentPageIndex],
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}