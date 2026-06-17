// lib/screens/recipe_detail_screen.dart (COMPLETE AND CORRECTED FILE)

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mutfak_zekasi/models/recipe.dart';
import 'package:mutfak_zekasi/services/ai_service.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;
  const RecipeDetailScreen({Key? key, required this.recipe}) : super(key: key);

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final AiService _aiService = AiService();
  final TextEditingController _promptController = TextEditingController();

  String? _transformedRecipeText;
  bool _isLoading = false;

  void _showTransformDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Tarifi Nasıl Dönüştürelim?"),
          content: TextField(
            controller: _promptController,
            autofocus: true,
            decoration: const InputDecoration(hintText: "Örn: vegan yap, iki kişilik..."),
          ),
          actions: [
            TextButton(child: const Text("İptal"), onPressed: () => Navigator.of(context).pop()),
            ElevatedButton(
              child: const Text("Dönüştür"),
              onPressed: () {
                if (_promptController.text.isNotEmpty) {
                  final prompt = _promptController.text;
                  _promptController.clear();
                  Navigator.of(context).pop();
                  _transformRecipe(prompt);
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _transformRecipe(String userPrompt) async {
    setState(() {
      _isLoading = true;
      _transformedRecipeText = null;
    });

    final result = await _aiService.transformRecipe(widget.recipe, userPrompt);

    setState(() {
      _transformedRecipeText = result;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.recipe.title,
                style: GoogleFonts.lora(fontWeight: FontWeight.bold),
              ),
              background: Hero(
                tag: widget.recipe.id,
                child: FadeInImage(
                  placeholder: const AssetImage('assets/placeholder.png'),
                  image: NetworkImage(widget.recipe.imageUrl),
                  fit: BoxFit.cover,
                  imageErrorBuilder: (context, error, stackTrace) {
                    return Image.asset('assets/placeholder.png', fit: BoxFit.cover);
                  },
                ),
              ),
              stretchModes: const [StretchMode.zoomBackground],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.auto_awesome),
                tooltip: "Yapay Zekâ ile Dönüştür",
                onPressed: _showTransformDialog,
              )
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(context, "Malzemeler"),
                  const SizedBox(height: 12),
                  _buildIngredientList(widget.recipe.ingredients),
                  const SizedBox(height: 24),
                  _buildSectionTitle(context, "Yapılışı"),
                  const SizedBox(height: 12),
                  _buildStepsList(widget.recipe.steps), // This was causing the error
                  const Divider(height: 40, thickness: 1),
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator()),
                  if (_transformedRecipeText != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(context, "Yapay Zekâ Versiyonu", icon: Icons.auto_awesome),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: SelectableText(_transformedRecipeText!),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- THESE HELPER METHODS WERE MISSING ---

  // Helper method for section titles
  Widget _buildSectionTitle(BuildContext context, String title, {IconData? icon}) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
        ],
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  // Helper method for the ingredient list
  Widget _buildIngredientList(List<String> ingredients) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: ingredients.map((item) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            Icon(Icons.check_circle_outline, size: 20, color: Colors.grey[600]),
            const SizedBox(width: 12),
            Expanded(child: Text(item, style: const TextStyle(fontSize: 16))),
          ],
        ),
      )).toList(),
    );
  }

  // Helper method for the steps list
  Widget _buildStepsList(List<String> steps) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(steps.length, (index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${index + 1}.",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(steps[index], style: const TextStyle(fontSize: 16, height: 1.5))),
            ],
          ),
        );
      }),
    );
  }
}