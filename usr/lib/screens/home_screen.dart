import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/wallet_card.dart';
import 'add_card_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<WalletCard> _cards = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    final prefs = await SharedPreferences.getInstance();
    final cardsJson = prefs.getStringList('wallet_cards') ?? [];
    setState(() {
      _cards = cardsJson.map((json) => WalletCard.fromJson(json)).toList();
      _isLoading = false;
    });
  }

  IconData _getIconForType(CardType type) {
    switch (type) {
      case CardType.bank:
        return Icons.credit_card;
      case CardType.discount:
        return Icons.loyalty;
      case CardType.transport:
        return Icons.directions_bus;
      case CardType.other:
        return Icons.wallet;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Моите карти'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cards.isEmpty
              ? const Center(child: Text('Нямате добавени карти.'))
              : ListView.builder(
                  itemCount: _cards.length,
                  padding: const EdgeInsets.all(16),
                  itemBuilder: (context, index) {
                    final card = _cards[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Icon(_getIconForType(card.type)),
                        ),
                        title: Text(card.name),
                        subtitle: Text(card.type.name),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          // TODO: View card details
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddCardScreen()),
          );
          if (result == true) {
            _loadCards();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
