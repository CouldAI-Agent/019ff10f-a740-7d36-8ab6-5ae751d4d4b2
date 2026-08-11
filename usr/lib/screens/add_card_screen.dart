import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/wallet_card.dart';

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  CardType _selectedType = CardType.other;

  Future<void> _saveCard() async {
    if (!_formKey.currentState!.validate()) return;

    final newCard = WalletCard(
      id: const Uuid().v4(),
      name: _nameController.text,
      type: _selectedType,
      cardNumber: _numberController.text.isNotEmpty ? _numberController.text : null,
    );

    final prefs = await SharedPreferences.getInstance();
    final cardsJson = prefs.getStringList('wallet_cards') ?? [];
    cardsJson.add(newCard.toJson());
    await prefs.setStringList('wallet_cards', cardsJson);

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Добави карта'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Име на картата',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.isEmpty ? 'Въведете име' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<CardType>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Вид карта',
                  border: OutlineInputBorder(),
                ),
                items: CardType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.name),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedType = val);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _numberController,
                decoration: const InputDecoration(
                  labelText: 'Номер на картата / Баркод (Опционално)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      // TODO: Implement Barcode Scanner
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Сканирането на баркод ще бъде добавено скоро')),
                      );
                    },
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Баркод'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      // TODO: Implement NFC
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('NFC сканирането ще бъде добавено скоро')),
                      );
                    },
                    icon: const Icon(Icons.nfc),
                    label: const Text('NFC'),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveCard,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Запази'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
