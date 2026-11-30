
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'w12/providers.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Week 12 Drift Database',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todos = ref.watch(todosProvider);
    final posts = ref.watch(savedPostsProvider);
    final sync = ref.watch(syncProvider);
    final offline = ref.watch(offlineSwitchProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Week 12 - Drift Database'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'My To-Do List',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    labelText: 'Enter a task',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () async {
                  final title = controller.text.trim();
                  if (title.isNotEmpty) {
                    await ref.read(databaseProvider).addTodo(title);
                    controller.clear();
                  }
                },
                child: const Text('Add'),
              ),
            ],
          ),

          const SizedBox(height: 12),

          todos.when(
            data: (items) => Column(
              children: items.map((todo) {
                return Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: todo.done,
                      onChanged: (value) {
                        ref.read(databaseProvider).setDone(
                          todo.id,
                          value ?? false,
                        );
                      },
                    ),
                    title: Text(
                      todo.title,
                      style: TextStyle(
                        decoration: todo.done
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        ref.read(databaseProvider)
                            .removeTodo(todo.id);
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
            loading: () => const CircularProgressIndicator(),
            error: (e, s) => Text('Error: $e'),
          ),

          const Divider(height: 35),

          const Text(
            'Saved Posts',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            decoration: const InputDecoration(
              labelText: 'Search posts',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              ref.read(searchQueryProvider.notifier).set(value);
            },
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: sync.syncing
                ? null
                : () => ref.read(syncProvider.notifier).sync(),
            icon: const Icon(Icons.sync),
            label: Text(
              sync.syncing ? 'Syncing...' : 'Sync Posts',
            ),
          ),

          if (sync.error != null)
            Text(
              'Sync error: ${sync.error}',
              style: const TextStyle(color: Colors.red),
            ),

          SwitchListTile(
            title: const Text('Offline Mode'),
            value: offline,
            onChanged: (value) {
              ref.read(offlineSwitchProvider.notifier).set(value);
            },
          ),

          if (sync.lastSync != null)
            Text('Last sync: ${sync.lastSync}'),

          const Divider(),

          posts.when(
            data: (items) => Column(
              children: items.map((post) {
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text('${post.id}'),
                    ),
                    title: Text(post.title),
                    subtitle: Text(post.body),
                  ),
                );
              }).toList(),
            ),
            loading: () => const CircularProgressIndicator(),
            error: (e, s) => Text('Error: $e'),
          ),
        ],
      ),
    );
  }
}
