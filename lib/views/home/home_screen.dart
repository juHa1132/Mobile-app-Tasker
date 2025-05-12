import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tasker_ai/views/components/progress_circle.dart';

import '../../services/auth_service.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  // Przykładowy cytat motywacyjny
  final String _quote = "Życie jest jak szklanka, czasem pełna, czasem pusta, ale zawsze warto ją napełniać pozytywnymi myślami.";
  final String _boringQuote = "Good to see you again!";
  final String _boringQuote2 = "What will we accomplish today?";

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncUser = ref.watch(currentUserProvider);

    return asyncUser.when(
      data: (user) {
        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(  // Dodanie SingleChildScrollView tutaj
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nagłówek z powitaniem, zdjęciem i ustawieniami
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundImage: user?.profileImageUrl != null
                              ? NetworkImage(user!.profileImageUrl!)
                              : null,
                          child: user?.profileImageUrl == null
                              ? const Icon(Icons.person)
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                textAlign: TextAlign.center,
                                'Hello, ${user?.name ?? "Użytkowniku"}',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                              Text(
                                textAlign: TextAlign.center,
                                "Let's make things happen!",
                                style: TextStyle(
                                  color: Color.fromRGBO(158, 158, 158, 1.0),
                                  fontSize: 11,
                                ),
                              )
                            ],
                          ),
                        ),

                        IconButton(
                          icon: const Icon(Icons.logout),
                          onPressed: () async {
                            // Wylogowanie
                            await ref.read(authServiceProvider).logout();
                            ref.invalidate(currentUserProvider);
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Cytat motywacyjny
                    Stack(
                      alignment: AlignmentDirectional.center,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.yellowAccent,
                            borderRadius: BorderRadius.circular(48),
                          ),
                        ),
                        Container(
                        padding: const EdgeInsets.all(16),
                        height: 103,
                        width: 380,
                        decoration: BoxDecoration(
                          color: Colors.blueGrey,
                          borderRadius: BorderRadius.circular(44),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Column(
                                children: [
                                  Text(
                                    _boringQuote,
                                    style: const TextStyle(
                                      fontStyle: FontStyle.normal,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 28,
                                    ),
                                  ),
                                  Text(
                                    _boringQuote2,
                                    style: const TextStyle(
                                      fontStyle: FontStyle.normal,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                                                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),]
                    ),

                    const SizedBox(height: 24),

                    // Nagłówek zadań na dziś
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Dzisiejsze zadania',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const Text(
                          '2/5 ukończone', // W rzeczywistości dane z bazy
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Lista zadań na dziś - zastąpienie Expanded z ListView na ListView o stałej wysokości
                    SizedBox(
                      height: 250, // Określenie stałej wysokości dla listy zadań
                      child: ListView.builder(
                        shrinkWrap: true, // Dopasowanie wysokości do zawartości
                        itemCount: 5, // Przykładowa liczba
                        itemBuilder: (context, index) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Checkbox(
                                value: index < 2, // Przykładowo 2 ukończone
                                onChanged: (value) {
                                  // Aktualizacja statusu zadania
                                },
                              ),
                              title: Text(
                                'Przykładowe zadanie ${index + 1}',
                                style: TextStyle(
                                  decoration: index < 2
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: const Text('10:00 - 11:00'),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ProgressCircle(
                          percent: 60,
                          size: 96,
                          progressColor: Colors.grey,
                          backgroundColor: Colors.white60,
                          strokeWidth: 12,
                          percentTextStyle: const TextStyle(
                            fontSize: 20,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(
                          width: 200,
                          child: Text(
                            softWrap: true,
                            'You are 60% done with "John Party"!\nKeep going!',
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.black,
                            ),
                          ),
                        )
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Przypięty projekt
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Przypięty projekt',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            const LinearProgressIndicator(
                              value: 0.6, // 60% ukończenia
                              minHeight: 10,
                              backgroundColor: Colors.grey,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Projekt TaskerAI - 60% ukończone',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Dodatkowa przestrzeń na dole
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stackTrace) => Scaffold(
        body: Center(
          child: Text('Błąd: $error'),
        ),
      ),
    );
  }
}