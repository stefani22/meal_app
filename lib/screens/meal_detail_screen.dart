import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import 'package:url_launcher/url_launcher.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  const MealDetailScreen({super.key, required this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  Meal? _meal;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    fetchMealDetail();
  }

  Future<void> fetchMealDetail() async {
    final meal = await ApiService.fetchMealDetail(widget.mealId);
    setState(() {
      _meal = meal;
      _loading = false;
    });
  }

  void _launchYoutube(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_meal?.name ?? 'Loading...')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(_meal!.thumbnail),
            const SizedBox(height: 8),
            Text(_meal!.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Ingredients:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ..._meal!.ingredients.entries.map((e) => Text('${e.key} - ${e.value}')),
            const SizedBox(height: 8),
            const Text('Instructions:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(_meal!.instructions),
            if (_meal!.youtube != null && _meal!.youtube!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: ElevatedButton(
                  onPressed: () => _launchYoutube(_meal!.youtube!),
                  child: const Text('Watch on YouTube'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
